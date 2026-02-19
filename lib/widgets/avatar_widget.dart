import 'package:flutter/material.dart';
import '../config/app_config.dart';

/// Bot avatar.
///
/// Uses [AppConfig.botAvatarAsset] when set, otherwise shows a default
/// robot icon on a WeChat-green background.
///
/// To customise: place your PNG in assets/images/, enable the asset in
/// pubspec.yaml, then set AppConfig.botAvatarAsset = 'assets/images/bot.png'.
class BotAvatar extends StatelessWidget {
  final double radius;

  const BotAvatar({super.key, required this.radius});

  @override
  Widget build(BuildContext context) {
    if (AppConfig.botAvatarAsset != null) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: AssetImage(AppConfig.botAvatarAsset!),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFF1AAD19),
      child: Icon(Icons.smart_toy_outlined, color: Colors.white, size: radius),
    );
  }
}

/// User (self) avatar.
///
/// Uses [AppConfig.userAvatarAsset] when set, otherwise shows a default
/// person icon on a blue background.
class UserAvatar extends StatelessWidget {
  final double radius;

  const UserAvatar({super.key, required this.radius});

  @override
  Widget build(BuildContext context) {
    if (AppConfig.userAvatarAsset != null) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: AssetImage(AppConfig.userAvatarAsset!),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFF2D91F0),
      child: Icon(Icons.person, color: Colors.white, size: radius),
    );
  }
}
