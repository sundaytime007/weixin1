import 'dart:convert';
import 'app_user.dart';

/// Represents a friend relationship, bundling user info + last message preview.
class Friend {
  final AppUser user;
  final String? lastMessageContent;
  final DateTime? lastMessageTime;
  final int unreadCount;

  const Friend({
    required this.user,
    this.lastMessageContent,
    this.lastMessageTime,
    this.unreadCount = 0,
  });

  Friend copyWith({
    String? lastMessageContent,
    DateTime? lastMessageTime,
    int? unreadCount,
  }) =>
      Friend(
        user: user,
        lastMessageContent: lastMessageContent ?? this.lastMessageContent,
        lastMessageTime: lastMessageTime ?? this.lastMessageTime,
        unreadCount: unreadCount ?? this.unreadCount,
      );

  Map<String, dynamic> toJson() => {
        'user': user.toJson(),
        if (lastMessageContent != null)
          'lastMessageContent': lastMessageContent,
        if (lastMessageTime != null)
          'lastMessageTime': lastMessageTime!.toIso8601String(),
        'unreadCount': unreadCount,
      };

  factory Friend.fromJson(Map<String, dynamic> json) => Friend(
        user: AppUser.fromJson(json['user'] as Map<String, dynamic>),
        lastMessageContent: json['lastMessageContent'] as String?,
        lastMessageTime: json['lastMessageTime'] != null
            ? DateTime.parse(json['lastMessageTime'] as String)
            : null,
        unreadCount: json['unreadCount'] as int? ?? 0,
      );

  static String encodeList(List<Friend> friends) =>
      jsonEncode(friends.map((f) => f.toJson()).toList());

  static List<Friend> decodeList(String source) {
    final list = jsonDecode(source) as List<dynamic>;
    return list
        .map((e) => Friend.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
