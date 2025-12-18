import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class DeepSeekService {
  // static const String _apiKey = "YOUR_DEEPSEEK_API_KEY_HERE";
  // Use a CORS proxy for web compatibility
  static const String _baseUrl = "https://corsproxy.io/?https://api.deepseek.com/chat/completions";

  static Future<String?> getResponse(String prompt) async {
    final prefs = await SharedPreferences.getInstance();
    String? apiKey = prefs.getString('deepseek_api_key');
    
    // Auto-Use provided key if none is saved
    if (apiKey == null || apiKey.isEmpty) {
       apiKey = "sk-2e0de086d4954b0cb853427a0658c5e2";
    }

    if (apiKey == "YOUR_DEEPSEEK_API_KEY_HERE") {
      print("DeepSeek Error: No API Key found.");
      return "I need a DeepSeek API Key to access the internet! 🔑";
    }

    try {
      print("Tanusha: Sending request to DeepSeek... ($prompt)");
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $apiKey",
        },
        body: jsonEncode({
          "model": "deepseek-chat",
          "messages": [
            {"role": "system", "content": "You are Tanusha, a helpful AI assistant."},
            {"role": "user", "content": prompt}
          ],
          "temperature": 0.7,
        }),
      );

      print("Tanusha: DeepSeek Response Status: ${response.statusCode}");
      print("Tanusha: DeepSeek Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        return "Error from DeepSeek: ${response.statusCode} - ${response.body}";
      }
    } catch (e) {
      print("Tanusha: DeepSeek Connection Error: $e");
      return "I could not connect to DeepSeek. Error: $e";
    }
  }
}
