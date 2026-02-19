import 'dart:convert';

/// Delivery state of a single message.
enum MessageStatus { sending, sent, failed }

/// Which side of the conversation sent the message.
enum MessageSender { user, bot }

/// Immutable data model for a single chat message.
class Message {
  final String id;
  final String content;
  final MessageSender sender;
  final DateTime timestamp;
  final MessageStatus status;

  /// Optional emotion tag returned by the AI backend (e.g. "happy", "neutral").
  final String? emotionTag;

  const Message({
    required this.id,
    required this.content,
    required this.sender,
    required this.timestamp,
    this.status = MessageStatus.sent,
    this.emotionTag,
  });

  bool get isUser => sender == MessageSender.user;
  bool get isBot => sender == MessageSender.bot;
  bool get isFailed => status == MessageStatus.failed;
  bool get isSending => status == MessageStatus.sending;

  Message copyWith({
    String? id,
    String? content,
    MessageSender? sender,
    DateTime? timestamp,
    MessageStatus? status,
    String? emotionTag,
  }) =>
      Message(
        id: id ?? this.id,
        content: content ?? this.content,
        sender: sender ?? this.sender,
        timestamp: timestamp ?? this.timestamp,
        status: status ?? this.status,
        emotionTag: emotionTag ?? this.emotionTag,
      );

  // ── JSON serialisation ────────────────────────────────────────────────────────

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'sender': sender.name,
        'timestamp': timestamp.toIso8601String(),
        'status': status.name,
        if (emotionTag != null) 'emotionTag': emotionTag,
      };

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: json['id'] as String,
        content: json['content'] as String,
        sender: MessageSender.values.byName(json['sender'] as String),
        timestamp: DateTime.parse(json['timestamp'] as String),
        status: MessageStatus.values.byName(
          json['status'] as String? ?? 'sent',
        ),
        emotionTag: json['emotionTag'] as String?,
      );

  static String encodeList(List<Message> messages) =>
      jsonEncode(messages.map((m) => m.toJson()).toList());

  static List<Message> decodeList(String source) {
    final list = jsonDecode(source) as List<dynamic>;
    return list
        .map((e) => Message.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
