import 'dart:convert';

/// A message sent between two users (not to/from the AI bot).
class UserMessage {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime timestamp;
  final bool isRead;

  const UserMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.timestamp,
    this.isRead = false,
  });

  bool isSentBy(String userId) => senderId == userId;

  UserMessage copyWith({bool? isRead}) => UserMessage(
        id: id,
        senderId: senderId,
        receiverId: receiverId,
        content: content,
        timestamp: timestamp,
        isRead: isRead ?? this.isRead,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderId': senderId,
        'receiverId': receiverId,
        'content': content,
        'timestamp': timestamp.toIso8601String(),
        'isRead': isRead,
      };

  factory UserMessage.fromJson(Map<String, dynamic> json) => UserMessage(
        id: json['id'] as String,
        senderId: json['senderId'] as String,
        receiverId: json['receiverId'] as String,
        content: json['content'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        isRead: json['isRead'] as bool? ?? false,
      );

  static String encodeList(List<UserMessage> messages) =>
      jsonEncode(messages.map((m) => m.toJson()).toList());

  static List<UserMessage> decodeList(String source) {
    final list = jsonDecode(source) as List<dynamic>;
    return list
        .map((e) => UserMessage.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
