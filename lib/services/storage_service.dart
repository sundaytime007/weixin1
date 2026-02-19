import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/message.dart';

/// Persists chat messages using [SharedPreferences].
///
/// On **web** this maps to the browser's localStorage.
/// On **Android/iOS** it uses the platform's native key-value store.
/// No platform-specific plugins are required — shared_preferences handles both.
class StorageService {
  static const String _messagesKey = 'ai_chat_messages_v1';

  Future<List<Message>> loadMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_messagesKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      return Message.decodeList(raw);
    } catch (_) {
      // If the stored data is corrupt, start fresh.
      return [];
    }
  }

  Future<void> saveMessages(List<Message> messages) async {
    final prefs = await SharedPreferences.getInstance();
    // Trim to maxLocalMessages to prevent unbounded growth.
    final toStore = messages.length > AppConfig.maxLocalMessages
        ? messages.sublist(messages.length - AppConfig.maxLocalMessages)
        : messages;
    await prefs.setString(_messagesKey, Message.encodeList(toStore));
  }

  Future<void> clearMessages() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_messagesKey);
  }
}
