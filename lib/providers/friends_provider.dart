import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/app_user.dart';
import '../models/friend.dart';
import '../models/user_message.dart';
import '../services/user_service.dart';

class FriendsProvider extends ChangeNotifier {
  static const _keyFriends = 'friends_list';
  static const _keyMsgPrefix = 'user_msgs_';

  static const _uuid = Uuid();
  final _userService = UserService();

  AppUser? _currentUser;
  List<Friend> _friends = [];
  // Keyed by friend's user ID
  final Map<String, List<UserMessage>> _conversations = {};

  bool _isLoading = true;

  AppUser? get currentUser => _currentUser;
  List<Friend> get friends => List.unmodifiable(_friends);
  bool get isLoading => _isLoading;

  /// Messages in a conversation with a specific friend, sorted oldest→newest.
  List<UserMessage> messagesFor(String friendId) =>
      List.unmodifiable(_conversations[friendId] ?? []);

  /// Total unread messages across all friends.
  int get totalUnread =>
      _friends.fold(0, (sum, f) => sum + f.unreadCount);

  // ── Initialisation ─────────────────────────────────────────────────────────

  Future<void> load() async {
    _currentUser = await _userService.getOrCreateCurrentUser();
    final prefs = await SharedPreferences.getInstance();

    // Load friends list
    final friendsJson = prefs.getString(_keyFriends);
    if (friendsJson != null) {
      _friends = Friend.decodeList(friendsJson);
    }

    // Load all conversations
    for (final f in _friends) {
      final msgsJson = prefs.getString('$_keyMsgPrefix${f.user.id}');
      if (msgsJson != null) {
        _conversations[f.user.id] = UserMessage.decodeList(msgsJson);
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  // ── Friend management ──────────────────────────────────────────────────────

  /// Returns true if user with [friendId] is already a friend.
  bool isFriend(String friendId) =>
      _friends.any((f) => f.user.id == friendId);

  /// Add a new friend by their unique ID.
  /// Returns the newly added Friend, or null if already a friend or invalid ID.
  Future<Friend?> addFriendById(String friendId) async {
    final trimmed = friendId.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed == _currentUser?.id) return null; // Can't add yourself
    if (isFriend(trimmed)) return null; // Already a friend

    // Generate a deterministic name and avatar from the ID (no backend needed)
    final color = UserService.colorForUserId(trimmed);
    final name = '用户${trimmed.length > 6 ? trimmed.substring(trimmed.length - 4) : trimmed}';
    final user = AppUser(id: trimmed, name: name, avatarColorValue: color);
    final friend = Friend(user: user);

    _friends.add(friend);
    _conversations[trimmed] = [];
    await _persist();
    notifyListeners();
    return friend;
  }

  /// Remove a friend and their conversation history.
  Future<void> removeFriend(String friendId) async {
    _friends.removeWhere((f) => f.user.id == friendId);
    _conversations.remove(friendId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_keyMsgPrefix$friendId');
    await _persist();
    notifyListeners();
  }

  // ── Messaging ──────────────────────────────────────────────────────────────

  /// Send a message to a friend.
  Future<UserMessage> sendMessage(String friendId, String content) async {
    final msg = UserMessage(
      id: _uuid.v4(),
      senderId: _currentUser!.id,
      receiverId: friendId,
      content: content,
      timestamp: DateTime.now(),
      isRead: true,
    );

    _conversations.putIfAbsent(friendId, () => []).add(msg);
    _updateFriendLastMessage(friendId, msg, unreadDelta: 0);
    await _persistMessages(friendId);
    notifyListeners();
    return msg;
  }

  /// Simulate receiving a message from a friend (for demo/testing purposes).
  /// In a real app this would come from a WebSocket/push notification.
  Future<void> receiveMessage(String fromFriendId, String content) async {
    if (!isFriend(fromFriendId)) return;
    final msg = UserMessage(
      id: _uuid.v4(),
      senderId: fromFriendId,
      receiverId: _currentUser!.id,
      content: content,
      timestamp: DateTime.now(),
      isRead: false,
    );
    _conversations.putIfAbsent(fromFriendId, () => []).add(msg);
    _updateFriendLastMessage(fromFriendId, msg, unreadDelta: 1);
    await _persistMessages(fromFriendId);
    notifyListeners();
  }

  /// Mark all messages from a friend as read.
  Future<void> markAsRead(String friendId) async {
    final msgs = _conversations[friendId];
    if (msgs == null) return;

    bool changed = false;
    for (int i = 0; i < msgs.length; i++) {
      if (!msgs[i].isRead) {
        msgs[i] = msgs[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (!changed) return;

    final idx = _friends.indexWhere((f) => f.user.id == friendId);
    if (idx != -1) {
      _friends[idx] = _friends[idx].copyWith(unreadCount: 0);
    }
    await _persistMessages(friendId);
    await _persist();
    notifyListeners();
  }

  // ── Current user profile ───────────────────────────────────────────────────

  Future<void> updateUserName(String name) async {
    await _userService.updateName(name);
    _currentUser = _currentUser?.copyWith(name: name);
    notifyListeners();
  }

  // ── Persistence helpers ────────────────────────────────────────────────────

  void _updateFriendLastMessage(
    String friendId,
    UserMessage msg, {
    required int unreadDelta,
  }) {
    final idx = _friends.indexWhere((f) => f.user.id == friendId);
    if (idx == -1) return;
    final current = _friends[idx];
    _friends[idx] = current.copyWith(
      lastMessageContent: msg.content,
      lastMessageTime: msg.timestamp,
      unreadCount: current.unreadCount + unreadDelta,
    );
    // Sort by most recent message
    _friends.sort((a, b) {
      final ta = a.lastMessageTime;
      final tb = b.lastMessageTime;
      if (ta == null && tb == null) return 0;
      if (ta == null) return 1;
      if (tb == null) return -1;
      return tb.compareTo(ta);
    });
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFriends, Friend.encodeList(_friends));
  }

  Future<void> _persistMessages(String friendId) async {
    final prefs = await SharedPreferences.getInstance();
    final msgs = _conversations[friendId] ?? [];
    await prefs.setString(
        '$_keyMsgPrefix$friendId', UserMessage.encodeList(msgs));
  }
}
