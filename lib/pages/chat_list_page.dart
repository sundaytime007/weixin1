import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../config/app_config.dart';
import '../providers/chat_provider.dart';
import '../providers/friends_provider.dart';
import '../models/friend.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/friend_avatar.dart';
import 'chat_page.dart';
import 'user_chat_page.dart';
import 'add_friend_page.dart';

/// Mobile "微信" tab — shows AI conversation + user friend conversations.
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
            icon: const Icon(Icons.person_add_outlined),
            tooltip: '添加好友',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddFriendPage()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search hint bar (decorative)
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
          Expanded(child: _ConversationList()),
        ],
      ),
    );
  }
}

class _ConversationList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer2<ChatProvider, FriendsProvider>(
      builder: (context, chatProvider, friendsProvider, _) {
        final aiLastMsg = chatProvider.messages.isNotEmpty
            ? chatProvider.messages.last
            : null;

        // Friends that have at least one message
        final activeFriends = friendsProvider.friends
            .where((f) => f.lastMessageTime != null)
            .toList();

        // Build unified sorted list
        final items = <_ChatItem>[];

        items.add(_ChatItem.ai(
          lastMessage: aiLastMsg?.content,
          timestamp: aiLastMsg?.timestamp,
          isTyping: chatProvider.isTyping,
        ));

        for (final f in activeFriends) {
          items.add(_ChatItem.friend(f));
        }

        // Sort by timestamp descending (AI always present regardless)
        items.sort((a, b) {
          final ta = a.timestamp;
          final tb = b.timestamp;
          if (ta == null && tb == null) return 0;
          if (ta == null) return 1;
          if (tb == null) return -1;
          return tb.compareTo(ta);
        });

        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            if (item.isAi) {
              return ConversationTile(
                lastMessage: item.lastMessage,
                timestamp: item.timestamp,
                isTyping: item.isTyping,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ChatPage()),
                ),
              );
            } else {
              return _FriendConversationTile(
                friend: item.friend!,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UserChatPage(friend: item.friend!),
                  ),
                ),
              );
            }
          },
        );
      },
    );
  }
}

// Unified data class for AI + friend conversation entries
class _ChatItem {
  final bool isAi;
  final Friend? friend;
  final String? lastMessage;
  final DateTime? timestamp;
  final bool isTyping;

  const _ChatItem._({
    required this.isAi,
    this.friend,
    this.lastMessage,
    this.timestamp,
    this.isTyping = false,
  });

  factory _ChatItem.ai({
    String? lastMessage,
    DateTime? timestamp,
    bool isTyping = false,
  }) =>
      _ChatItem._(
        isAi: true,
        lastMessage: lastMessage,
        timestamp: timestamp,
        isTyping: isTyping,
      );

  factory _ChatItem.friend(Friend f) => _ChatItem._(
        isAi: false,
        friend: f,
        lastMessage: f.lastMessageContent,
        timestamp: f.lastMessageTime,
      );
}

// ── Friend conversation tile ──────────────────────────────────────────────────

class _FriendConversationTile extends StatelessWidget {
  final Friend friend;
  final VoidCallback onTap;

  const _FriendConversationTile({
    required this.friend,
    required this.onTap,
  });

  String _formatTime(DateTime? dt) {
    if (dt == null) return '';
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return DateFormat.Hm().format(dt);
    }
    if (dt.year == now.year) return DateFormat('MM/dd').format(dt);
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
              // Avatar with unread badge
              Stack(
                clipBehavior: Clip.none,
                children: [
                  FriendAvatar(
                    name: friend.user.name,
                    colorValue: friend.user.avatarColorValue,
                    radius: 24,
                  ),
                  if (friend.unreadCount > 0)
                    Positioned(
                      top: -4,
                      right: -4,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          friend.unreadCount > 99
                              ? '99+'
                              : '${friend.unreadCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            friend.user.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          _formatTime(friend.lastMessageTime),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      friend.lastMessageContent ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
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

// ── AI Conversation tile (also used by desktop sidebar) ───────────────────────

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
