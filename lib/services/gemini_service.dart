import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class GeminiService {
  // Using REST API directly to bypass SDK version issues
  static const String _model = 'gemini-pro';
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1/models/$_model:generateContent';

  static Future<String?> getResponse(String prompt) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? apiKey = prefs.getString('gemini_api_key');
      
      // FALLBACK KEY (Programmed by Antigravity) 🗝️
      if (apiKey == null || apiKey.isEmpty) {
         apiKey = "AIzaSyAVoFlG8UymFNoZfCDaebnLSuTs0euDrok";
      }

      if (apiKey.isEmpty) {
        return "I need a Google Gemini API Key to think efficiently! 🧠";
      }

      final url = Uri.parse('$_baseUrl?key=$apiKey');
      
      // System Prompt Context
      String systemContext = "You are Tanusha, a warm, wise, and kind AI companion. "
          "You love science, history, and Quranic wisdom. "
          "Answer naturally like a good friend. Do not mention you are an AI unless asked. "
          "Keep answers concise and engaging.";

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {"text": "$systemContext\n\nUser: $prompt"}
              ]
            }
          ],
          "generationConfig": {
            "temperature": 0.7,
            "maxOutputTokens": 250
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
           final content = data['candidates'][0]['content'];
           if (content != null && content['parts'] != null && content['parts'].isNotEmpty) {
              return content['parts'][0]['text'];
           }
        }
        return null; // No content candidates
      } else {
        print("Gemini API Error: ${response.statusCode} - ${response.body}");
        return null; // Trigger Fallback
      }

    } catch (e) {
      print("Gemini Http Error: $e");
      return null; // Trigger Fallback
    }
  }
}
