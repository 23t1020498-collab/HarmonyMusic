/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package data.untils;

import java.io.InputStream;
import java.util.Properties;

/**
 *
 * @author LENOVO
 */
public class Constants {

    public static final String DB_URL = "jdbc:mysql://gateway01.ap-southeast-1.prod.aws.tidbcloud.com:4000/music_shop?sslMode=REQUIRED&enabledTLSProtocols=TLSv1.2,TLSv1.3&useUnicode=true&characterEncoding=UTF-8";
    public static final String USER = "W2CtvuqQ3kNLw93.root";
    public static final String PASS = "uf7LT9GiRAY0tJbY";
    
    
//    public static final String DB_URL = "jdbc:mysql://localhost:3306/music_shop";
//    public static final String USER = "root";
//    public static final String PASS = "";

    
    public static final String OPENROUTER_API_KEY = loadApiKey();

    private static String loadApiKey() {
        // 1. Ưu tiên lấy từ biến môi trường nếu có
        String envKey = System.getenv("OPENROUTER_API_KEY");
        if (envKey != null && !envKey.trim().isEmpty()) {
            return envKey.trim();
        }
        // 2. Lấy từ file config.properties nội bộ (không push lên Git)
        try (InputStream is = Constants.class.getClassLoader().getResourceAsStream("config.properties")) {
            if (is != null) {
                Properties prop = new Properties();
                prop.load(is);
                String key = prop.getProperty("OPENROUTER_API_KEY");
                if (key != null && !key.trim().isEmpty()) {
                    return key.trim();
                }
            }
        } catch (Exception e) {
            System.err.println("Không tìm thấy file config.properties: " + e.getMessage());
        }
        return "";
    }
}
