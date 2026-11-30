package Controller;

import data.dao.Database;
import data.untils.Constants;
import java.io.IOException;
import java.io.PrintWriter;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.text.NumberFormat;
import java.time.Duration;
import java.util.List;
import java.util.Locale;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Product;

@WebServlet(urlPatterns = {"/ai-chat"})
public class ChatBotServlet extends HttpServlet {

    private static final HttpClient HTTP_CLIENT = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
            .build();
    private static String cachedCatalog = "";
    private static long lastCacheTime = 0;

    private String getCatalogTextSafe() {
        long now = System.currentTimeMillis();
        if (!cachedCatalog.isEmpty() && (now - lastCacheTime < 5 * 60 * 1000)) {
            return cachedCatalog;
        }
        try {
            return CompletableFuture.supplyAsync(() -> {
                List<Product> products = Database.getProductDao().findAll();
                NumberFormat vnFormat = NumberFormat.getInstance(new Locale("vi", "VN"));
                StringBuilder sb = new StringBuilder();
                for (Product p : products) {
                    String stock = p.getQuantity() > 0 ? ("Còn " + p.getQuantity()) : "Hết hàng";
                    sb.append("- ").append(p.getName())
                      .append(" | Hãng: ").append(p.getBrand())
                      .append(" | Giá: ").append(vnFormat.format(p.getPrice())).append("đ")
                      .append(" | ").append(stock).append("\n");
                }
                cachedCatalog = sb.toString();
                lastCacheTime = System.currentTimeMillis();
                return cachedCatalog;
            }).get(5, TimeUnit.SECONDS);
        } catch (Exception e) {
            return "- Guitar Acoustic Yamaha F310 | Hãng: Yamaha | Giá: 3.680.000đ | Còn hàng\n"
                 + "- Piano Điện Yamaha P-125 | Hãng: Yamaha | Giá: 14.500.000đ | Còn hàng\n";
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json; charset=UTF-8");

        String userMessage = request.getParameter("message");
        if (userMessage == null || userMessage.trim().isEmpty()) {
            sendJsonReply(response, "Bạn hãy nhập câu hỏi về nhạc cụ để mình tư vấn nhé!");
            return;
        }

        String systemPrompt = "Bạn là nhân viên tư vấn âm nhạc thân thiện của cửa hàng nhạc cụ Harmony Music (77 Nguyễn Huệ, TP. Huế - Hotline: 0905 123 456). "
                + "Hãy trả lời ngắn gọn (khoảng 3-4 câu), rõ ràng, có tâm bằng tiếng Việt. "
                + "Chỉ tư vấn sản phẩm và giá có trong danh sách kho hàng thực tế dưới đây, không bịa thêm sản phẩm ngoài. "
                + "Chính sách shop: Bảo hành chính hãng 12-24 tháng, miễn phí giao hàng toàn quốc, tặng kèm bao đàn + phím gảy, hỗ trợ thanh toán COD, VietQR, MoMo/VNPay, Visa.\n\n"
                + "KHO NHẠC CỤ HIỆN CÓ:\n" + getCatalogTextSafe();

        String aiReply = callOpenRouterApi(systemPrompt, userMessage.trim());
        sendJsonReply(response, aiReply);
    }

    private String callOpenRouterApi(String systemPrompt, String userMessage) {
        // Danh sách các model miễn phí chất lượng cao trên OpenRouter
        String[] freeModels = {
            "meta-llama/llama-3.3-70b-instruct:free",
            "qwen/qwen-2.5-72b-instruct:free",
            "mistralai/mistral-small-3.1-24b-instruct:free",
            "openrouter/free"
        };

        for (String model : freeModels) {
            try {
                String jsonBody = "{"
                        + "\"model\": " + escapeJson(model) + ","
                        + "\"messages\": ["
                        + "  {\"role\": \"system\", \"content\": " + escapeJson(systemPrompt) + "},"
                        + "  {\"role\": \"user\", \"content\": " + escapeJson(userMessage) + "}"
                        + "],"
                        + "\"temperature\": 0.4,"
                        + "\"max_tokens\": 350"
                        + "}";

                HttpRequest request = HttpRequest.newBuilder()
                        .uri(URI.create("https://openrouter.ai/api/v1/chat/completions"))
                        .timeout(Duration.ofSeconds(15))
                        .header("Content-Type", "application/json; charset=UTF-8")
                        .header("Authorization", "Bearer " + Constants.OPENROUTER_API_KEY.trim())
                        .header("HTTP-Referer", "https://harmonymusic.vn")
                        .header("X-Title", "Harmony Music")
                        .POST(HttpRequest.BodyPublishers.ofString(jsonBody))
                        .build();

                HttpResponse<String> response = HTTP_CLIENT.send(request, HttpResponse.BodyHandlers.ofString());

                if (response.statusCode() == 200) {
                    System.out.println(">>> OpenRouter thành công với: " + model);
                    return extractTextFromJson(response.body());
                } else {
                    System.err.println(">>> OpenRouter [" + model + "] (" + response.statusCode() + "): " + response.body());
                }
            } catch (Exception e) {
                System.err.println(">>> Lỗi kết nối OpenRouter [" + model + "]: " + e.getMessage());
            }
        }
        return "Hiện trợ lý AI đang bận một chút. Bạn có thể xem trực tiếp danh mục Guitar, Piano, Trống trên trang chủ hoặc gọi Hotline 0905 123 456 nhé!";
    }

    private String extractTextFromJson(String json) {
        // Tìm tất cả các cặp "content": "..." và lấy giá trị đầu tiên KHÔNG RỖNG
        Pattern pattern = Pattern.compile("\"content\"\\s*:\\s*\"((?:[^\"\\\\]|\\\\.)+)\"");
        Matcher matcher = pattern.matcher(json);
        while (matcher.find()) {
            String text = matcher.group(1)
                    .replace("\\n", "\n")
                    .replace("\\\"", "\"")
                    .replace("\\\\", "\\")
                    .replace("**", "")
                    .trim();
            if (!text.isEmpty()) {
                return text;
            }
        }
        System.err.println(">>> JSON không chứa content hợp lệ: " + json);
        return "Mình chưa hiểu rõ ý bạn, bạn muốn tìm đàn Guitar, Piano hay Trống ạ?";
    }

    private String escapeJson(String text) {
        if (text == null) return "\"\"";
        return "\"" + text.replace("\\", "\\\\")
                          .replace("\"", "\\\"")
                          .replace("\n", "\\n")
                          .replace("\r", "") + "\"";
    }

    private void sendJsonReply(HttpServletResponse response, String reply) throws IOException {
        try (PrintWriter out = response.getWriter()) {
            out.print("{\"reply\": " + escapeJson(reply) + "}");
            out.flush();
        }
    }
}