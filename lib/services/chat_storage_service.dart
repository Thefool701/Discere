import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ChatStorageService {
  static const String _key = "active_chats";

  static Map<String, dynamic> _clean(dynamic item) {
    if (item is Map) {
      return Map<String, dynamic>.from(item);
    }
    return {};
  }

  static Future<List<Map<String, dynamic>>> loadChats() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.trim().isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.map((e) => _clean(e)).where((e) => e.containsKey('tutorId')).toList();
    } catch (e) {
      await prefs.remove(_key);
      return [];
    }
  }

  static Future<void> addChat({required String tutorId, required String tutorName, required String image}) async {
    final prefs = await SharedPreferences.getInstance();
    final chats = await loadChats();

    if (chats.any((c) => c['tutorId'] == tutorId)) return;

    chats.add({
      'tutorId': tutorId,
      'tutorName': tutorName,
      'image': image,
      'lastMessage': '',
      'timestamp': DateTime.now().toIso8601String(),
    });

    await prefs.setString(_key, jsonEncode(chats));
  }

  static Future<void> updateLastMessage(String tutorId, String message) async {
    final prefs = await SharedPreferences.getInstance();
    final chats = await loadChats();

    for (final c in chats) {
      if (c['tutorId'] == tutorId) {
        c['lastMessage'] = message;
        c['timestamp'] = DateTime.now().toIso8601String();
      }
    }

    await prefs.setString(_key, jsonEncode(chats));
  }
}
