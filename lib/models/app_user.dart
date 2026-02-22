import 'dart:convert';

/// Represents a user of the app (self or a friend).
class AppUser {
  final String id;       // Unique user ID, e.g. "wx_a1b2c3d4"
  final String name;
  final int avatarColorValue; // Color int for generated avatar

  const AppUser({
    required this.id,
    required this.name,
    this.avatarColorValue = 0xFF4CAF50,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatarColorValue': avatarColorValue,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        name: json['name'] as String,
        avatarColorValue: json['avatarColorValue'] as int? ?? 0xFF4CAF50,
      );

  static String encode(AppUser user) => jsonEncode(user.toJson());

  static AppUser decode(String source) =>
      AppUser.fromJson(jsonDecode(source) as Map<String, dynamic>);

  AppUser copyWith({String? name, int? avatarColorValue}) => AppUser(
        id: id,
        name: name ?? this.name,
        avatarColorValue: avatarColorValue ?? this.avatarColorValue,
      );
}
