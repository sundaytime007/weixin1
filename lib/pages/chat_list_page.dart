import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../config/app_config.dart';
import '../providers/chat_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_widget.dart';
import 'chat_page.dart';

/// Mobile "微信" tab — shows the single AI conversation tile.
class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      appBar: AppBar(
        title: const Text('微信'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Search hint bar (decorative, mirrors WeChat)
          Container(
            color: AppTheme.scaffoldBg,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Container(
              height: 32,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search, size: 16, color: AppTheme.textSecondary),
                  SizedBox(width: 4),
                  Text(
                    '搜索',
                    style: TextStyle(
                        fontSize: 13, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          // Conversation list
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, provider, _) {
                final lastMsg = provider.messages.isNotEmpty
                    ? provider.messages.last
                    : null;
                return ListView(
                  children: [
                    _ConversationTile(
                      lastMessage: lastMsg?.content,
                      timestamp: lastMsg?.timestamp,
                      isTyping: provider.isTyping,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ChatPage()),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Conversation tile (used by both mobile ChatListPage and desktop sidebar) ──

class ConversationTile extends StatelessWidget {
  final String? lastMessage;
  final DateTime? timestamp;
  final bool isTyping;
  final VoidCallback onTap;

  const ConversationTile({
    super.key,
    this.lastMessage,
    this.timestamp,
    this.isTyping = false,
    required this.onTap,
  });

  String _formatTime(DateTime? dt) {
    if (dt == null) return '';
    final now = DateTime.now();
    if (dt.year == now.year &&
        dt.month == now.month &&
        dt.day == now.day) {
      return DateFormat.Hm().format(dt);
    }
    if (dt.year == now.year) {
      return DateFormat('MM/dd').format(dt);
    }
    return DateFormat('yyyy/MM/dd').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppTheme.dividerColor, width: 0.5),
            ),
          ),
          child: Row(
            children: [
              const BotAvatar(radius: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name + time row
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppConfig.botName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          _formatTime(timestamp),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // Last message / typing
                    Text(
                      isTyping
                          ? '对方正在输入…'
                          : (lastMessage ?? '开始对话吧…'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: isTyping
                            ? AppTheme.primary
                            : AppTheme.textSecondary,
                        fontStyle: isTyping
                            ? FontStyle.italic
                            : FontStyle.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Private alias so the tile can also be used internally without export noise.
class _ConversationTile extends ConversationTile {
  const _ConversationTile({
    super.lastMessage,
    super.timestamp,
    super.isTyping,
    required super.onTap,
  });
}
