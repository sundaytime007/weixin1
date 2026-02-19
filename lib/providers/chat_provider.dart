import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../config/app_config.dart';
import '../models/message.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

enum ChatState { idle, typing }

/// Central state for the AI chat conversation.
///
/// Exposes [messages] and [state] to the UI via [ChangeNotifier].
/// All persistence and API calls are handled internally.
class ChatProvider extends ChangeNotifier {
  final ApiService _apiService;
  final StorageService _storageService;
  final _uuid = const Uuid();

  List<Message> _messages = [];
  ChatState _state = ChatState.idle;
  bool _isLoaded = false;

  ChatProvider({ApiService? apiService, StorageService? storageService})
      : _apiService = apiService ?? ApiService(),
        _storageService = storageService ?? StorageService();

  // ── Public getters ────────────────────────────────────────────────────────────

  List<Message> get messages => List.unmodifiable(_messages);
  ChatState get state => _state;
  bool get isTyping => _state == ChatState.typing;
  bool get isLoaded => _isLoaded;

  // ── Initialisation ────────────────────────────────────────────────────────────

  /// Load persisted messages from local storage (call once at app start).
  Future<void> loadMessages() async {
    if (_isLoaded) return;
    _messages = await _storageService.loadMessages();
    _isLoaded = true;
    notifyListeners();
  }

  // ── Sending ───────────────────────────────────────────────────────────────────

  /// Send [content] as a user message.
  ///
  /// Flow:
  ///  1. Add user message with [MessageStatus.sending] (optimistic).
  ///  2. Show typing indicator for [AppConfig.typingDelayMs] ms.
  ///  3. POST to backend API.
  ///  4. On success: mark user message as [sent], add bot reply.
  ///  5. On failure: mark user message as [failed] (shows retry button in UI).
  Future<void> sendMessage(String content) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;

    // Step 1 — optimistic user message
    final userMsg = Message(
      id: _uuid.v4(),
      content: trimmed,
      sender: MessageSender.user,
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
    );
    _messages.add(userMsg);
    _state = ChatState.typing;
    notifyListeners();
    await _persist();

    // Step 2-4 — call backend
    await _callApi(userMsg);
  }

  /// Retry a previously failed message.
  Future<void> retryMessage(String messageId) async {
    final idx = _messages.indexWhere((m) => m.id == messageId);
    if (idx == -1) return;
    final original = _messages[idx];
    if (!original.isFailed) return;

    _messages[idx] = original.copyWith(status: MessageStatus.sending);
    _state = ChatState.typing;
    notifyListeners();

    await _callApi(_messages[idx]);
  }

  /// Clear all messages from memory and storage.
  Future<void> clearChat() async {
    _messages.clear();
    _state = ChatState.idle;
    notifyListeners();
    await _storageService.clearMessages();
  }

  // ── Private helpers ───────────────────────────────────────────────────────────

  Future<void> _callApi(Message userMsg) async {
    try {
      await Future.delayed(Duration(milliseconds: AppConfig.typingDelayMs));

      final botReply = await _apiService.sendMessage(
        userId: AppConfig.userId,
        messageContent: userMsg.content,
        timestamp: userMsg.timestamp,
      );

      _updateStatus(userMsg.id, MessageStatus.sent);

      final botMsg = Message(
        id: _uuid.v4(),
        content: botReply.botResponse,
        sender: MessageSender.bot,
        timestamp: DateTime.now(),
        status: MessageStatus.sent,
        emotionTag: botReply.emotionTag,
      );
      _messages.add(botMsg);
    } catch (_) {
      _updateStatus(userMsg.id, MessageStatus.failed);
    }

    _state = ChatState.idle;
    notifyListeners();
    await _persist();
  }

  void _updateStatus(String id, MessageStatus status) {
    final idx = _messages.indexWhere((m) => m.id == id);
    if (idx != -1) {
      _messages[idx] = _messages[idx].copyWith(status: status);
    }
  }

  Future<void> _persist() => _storageService.saveMessages(_messages);
}
