import 'package:flutter/material.dart';

/// Colored circle avatar generated from a user's name and color seed.
/// Used for friend contacts throughout the app.
class FriendAvatar extends StatelessWidget {
  final String name;
  final int colorValue;
  final double radius;

  const FriendAvatar({
    super.key,
    required this.name,
    required this.colorValue,
    this.radius = 24,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return CircleAvatar(
      radius: radius,
      backgroundColor: Color(colorValue),
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.75,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
