import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_widget.dart';
import 'chat_body.dart';

/// Full-screen chat page used on mobile.
///
/// On desktop the same [ChatBody] is embedded in the right panel of
/// [DesktopLayout] without this wrapping Scaffold/AppBar.
class ChatPage extends StatelessWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BotAvatar(radius: 14),
            const SizedBox(width: 8),
            Text(
              AppConfig.botName,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz),
            onPressed: () => _showChatInfo(context),
          ),
        ],
      ),
      body: const ChatBody(),
    );
  }

  void _showChatInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppConfig.botName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('AI 驱动的聊天助手', style: TextStyle(fontSize: 14)),
            SizedBox(height: 8),
            Text(
              '后端地址：见 app_config.dart',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }
}
