import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/app_user.dart';

/// Manages the current user's profile.
/// Generates and persists a unique user ID on first launch.
class UserService {
  static const _keyUserId = 'user_id';
  static const _keyUserName = 'user_name';
  static const _keyAvatarColor = 'user_avatar_color';

  static const _uuid = Uuid();

  // Default avatar colors for new users
  static const _avatarColors = [
    0xFF4CAF50, // green
    0xFF2196F3, // blue
    0xFF9C27B0, // purple
    0xFFFF5722, // deep orange
    0xFF009688, // teal
    0xFFE91E63, // pink
    0xFF3F51B5, // indigo
    0xFFFF9800, // orange
  ];

  /// Load or create the current user profile from local storage.
  Future<AppUser> getOrCreateCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();

    var userId = prefs.getString(_keyUserId);
    if (userId == null) {
      // Generate a unique WeChat-style ID
      final raw = _uuid.v4().replaceAll('-', '').substring(0, 8);
      userId = 'wx_$raw';
      await prefs.setString(_keyUserId, userId);
    }

    final name = prefs.getString(_keyUserName) ?? '用户${userId.substring(3, 7)}';
    final colorIndex = prefs.getInt(_keyAvatarColor) ?? 0;
    final color = _avatarColors[colorIndex % _avatarColors.length];

    return AppUser(id: userId, name: name, avatarColorValue: color);
  }

  /// Update the current user's display name.
  Future<void> updateName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserName, name);
  }

  /// Update the current user's avatar color index.
  Future<void> updateAvatarColor(int colorIndex) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyAvatarColor, colorIndex);
  }

  /// Returns a deterministic avatar color for a given user ID (for friends).
  static int colorForUserId(String userId) {
    final hash = userId.codeUnits.fold(0, (a, b) => a + b);
    return _avatarColors[hash % _avatarColors.length];
  }
}
