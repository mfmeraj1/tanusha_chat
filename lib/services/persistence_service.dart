import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tanusha_chat/models/message.dart';

class PersistenceService {
  static const String _messagesKey = 'chat_messages';

  static Future<void> saveMessages(List<Message> messages) async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> jsonList = messages.map((m) => m.toMap()).toList();
    String encoded = json.encode(jsonList);
    await prefs.setString(_messagesKey, encoded);
  }

  static Future<List<Message>> loadMessages() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_messagesKey)) return [];

    String? encoded = prefs.getString(_messagesKey);
    if (encoded == null) return [];

    try {
      List<dynamic> jsonList = json.decode(encoded);
      return jsonList.map((item) {
        // Handle DateTime reconstruction manually since we stored it as Iso8601 string
        return Message(
          id: item['id'] ?? DateTime.now().toString(),
          text: item['text'] ?? '',
          senderId: item['senderId'] ?? '',
          timestamp: DateTime.tryParse(item['timestamp']) ?? DateTime.now(),
        );
      }).toList();
    } catch (e) {
      print("Error loading messages: $e");
      return [];
    }
  }

  static Future<void> clearMessages() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_messagesKey);
  }
}
