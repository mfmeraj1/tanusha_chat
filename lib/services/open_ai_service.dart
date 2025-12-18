import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class OpenAiService {
  static const String _baseUrl = 'https://api.openai.com/v1/chat/completions';

  static Future<String?> getResponse(String prompt) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? apiKey = prefs.getString('openai_api_key');
      
      if (apiKey == null || apiKey.isEmpty) {
         return null; // No key, skip
      }

      final url = Uri.parse(_baseUrl);
      
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          "model": "gpt-3.5-turbo",
          "messages": [
            {
              "role": "system", 
              "content": "You are Tanusha, a warm, wise, and friendly AI companion. Keep answers concise."
            },
            {"role": "user", "content": prompt}
          ],
          "max_tokens": 150,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        print("OpenAI Error: ${response.statusCode} - ${response.body}");
        return null; 
      }

    } catch (e) {
      print("OpenAI Exception: $e");
      return null;
    }
  }
}
