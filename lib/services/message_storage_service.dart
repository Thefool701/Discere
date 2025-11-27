import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/message_model.dart';

class MessageStorageService {
  /// Add a new message to a session and save
  static Future<void> saveMessage({
    required String sessionId,
    required String tutorId,
    required String tutorName,
    required MessageModel message,
  }) async {
    final messages = await loadMessages(sessionId);
    messages.add(message);
    await saveMessages(sessionId, messages);
  }

  /// Save full message list for a specific session
  static Future<void> saveMessages(String sessionId, List<MessageModel> messages) async {
    final prefs = await SharedPreferences.getInstance();

    // Save message list
    final encoded = jsonEncode(messages.map((m) => m.toJson()).toList());
    await prefs.setString("chat_$sessionId", encoded);

    // Save chat summary for Connect screen
    if (messages.isNotEmpty) {
      final last = messages.last;
      await prefs.setString(
        "chat_summary_$sessionId",
        jsonEncode({
          "sessionId": sessionId,
          "lastMessage": last.text,
          "lastTimestamp": last.timestamp.toIso8601String(),
        }),
      );
    }
  }

  /// Load messages for a session
  static Future<List<MessageModel>> loadMessages(String sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString("chat_$sessionId");

    if (raw == null) return [];

    final decoded = jsonDecode(raw) as List;
    return decoded.map((e) => MessageModel.fromJson(e)).toList();
  }

  /// Load all chats for Connect screen
  static Future<List<Map<String, dynamic>>> loadAllChats() async {
    final prefs = await SharedPreferences.getInstance();

    List<Map<String, dynamic>> chats = [];

    for (final key in prefs.getKeys()) {
      if (key.startsWith("chat_summary_")) {
        final raw = prefs.getString(key);
        if (raw != null) {
          chats.add(jsonDecode(raw));
        }
      }
    }

    // Sort newest first
    chats.sort((a, b) {
      final ta = DateTime.parse(a["lastTimestamp"]);
      final tb = DateTime.parse(b["lastTimestamp"]);
      return tb.compareTo(ta);
    });

    return chats;
  }

  /// Delete one chat + summary
  static Future<void> deleteMessages(String sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("chat_$sessionId");
    await prefs.remove("chat_summary_$sessionId");
  }
}
