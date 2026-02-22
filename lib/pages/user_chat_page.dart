import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/friend.dart';
import '../models/user_message.dart';
import '../providers/friends_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/friend_avatar.dart';

class UserChatPage extends StatefulWidget {
  final Friend friend;

  const UserChatPage({super.key, required this.friend});

  @override
  State<UserChatPage> createState() => _UserChatPageState();
}

class _UserChatPageState extends State<UserChatPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Mark messages as read when opening
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FriendsProvider>().markAsRead(widget.friend.user.id);
      _scrollToBottom(animate: false);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      if (animate) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      } else {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _controller.clear();
    final provider = context.read<FriendsProvider>();
    await provider.sendMessage(widget.friend.user.id, text);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final friend = widget.friend;

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              friend.user.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            Text(
              friend.user.id,
              style: const TextStyle(
                  fontSize: 11, color: AppTheme.textSecondary),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz),
            onPressed: () => _showFriendInfo(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Message list ─────────────────────────────────────────────────
          Expanded(
            child: Consumer<FriendsProvider>(
              builder: (context, provider, _) {
                final myId = provider.currentUser?.id ?? '';
                final messages = provider.messagesFor(friend.user.id);

                if (messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.chat_bubble_outline,
                            size: 48, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text(
                          '和 ${friend.user.name} 打个招呼吧！',
                          style: TextStyle(
                              color: Colors.grey[500], fontSize: 14),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg.isSentBy(myId);
                    final showTime = _shouldShowTime(messages, index);
                    return _MessageItem(
                      message: msg,
                      isMe: isMe,
                      showTime: showTime,
                      friendName: friend.user.name,
                      friendColorValue: friend.user.avatarColorValue,
                      myColorValue: provider.currentUser?.avatarColorValue ??
                          0xFF4CAF50,
                      myName: provider.currentUser?.name ?? '我',
                    );
                  },
                );
              },
            ),
          ),

          // ── Input bar ────────────────────────────────────────────────────
          _InputBar(
            controller: _controller,
            focusNode: _focusNode,
            onSend: _send,
          ),
        ],
      ),
    );
  }

  bool _shouldShowTime(List<UserMessage> messages, int index) {
    if (index == 0) return true;
    final prev = messages[index - 1];
    final curr = messages[index];
    return curr.timestamp.difference(prev.timestamp).inMinutes >= 5;
  }

  void _showFriendInfo(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => _FriendInfoSheet(friend: widget.friend),
    );
  }
}

// ── Message item ──────────────────────────────────────────────────────────────

class _MessageItem extends StatelessWidget {
  final UserMessage message;
  final bool isMe;
  final bool showTime;
  final String friendName;
  final int friendColorValue;
  final int myColorValue;
  final String myName;

  const _MessageItem({
    required this.message,
    required this.isMe,
    required this.showTime,
    required this.friendName,
    required this.friendColorValue,
    required this.myColorValue,
    required this.myName,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (showTime)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              _formatTime(message.timestamp),
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment:
                isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: isMe
                ? [_bubble(context), const SizedBox(width: 8), _avatar()]
                : [_avatar(), const SizedBox(width: 8), _bubble(context)],
          ),
        ),
      ],
    );
  }

  Widget _avatar() {
    return FriendAvatar(
      name: isMe ? myName : friendName,
      colorValue: isMe ? myColorValue : friendColorValue,
      radius: 18,
    );
  }

  Widget _bubble(BuildContext context) {
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isMe ? AppTheme.primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft:
                isMe ? const Radius.circular(12) : const Radius.circular(2),
            bottomRight:
                isMe ? const Radius.circular(2) : const Radius.circular(12),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          message.content,
          style: TextStyle(
            fontSize: 15,
            color: isMe ? Colors.white : AppTheme.textPrimary,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return DateFormat.Hm().format(dt);
    }
    if (dt.year == now.year) {
      return DateFormat('MM/dd HH:mm').format(dt);
    }
    return DateFormat('yyyy/MM/dd HH:mm').format(dt);
  }
}

// ── Input bar ─────────────────────────────────────────────────────────────────

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;

  const _InputBar({
    required this.controller,
    required this.focusNode,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.only(
        left: 8,
        right: 8,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 8,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                maxLines: 4,
                minLines: 1,
                decoration: InputDecoration(
                  hintText: '发送消息…',
                  hintStyle: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 14),
                  filled: true,
                  fillColor: AppTheme.scaffoldBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
              ),
            ),
            const SizedBox(width: 8),
            // Send button
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) {
                final hasText = value.text.trim().isNotEmpty;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  child: GestureDetector(
                    onTap: hasText ? onSend : null,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: hasText ? AppTheme.primary : Colors.grey[300],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.send,
                        color: hasText ? Colors.white : Colors.grey[500],
                        size: 20,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Friend info bottom sheet ──────────────────────────────────────────────────

class _FriendInfoSheet extends StatelessWidget {
  final Friend friend;
  const _FriendInfoSheet({required this.friend});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FriendAvatar(
              name: friend.user.name,
              colorValue: friend.user.avatarColorValue,
              radius: 36,
            ),
            const SizedBox(height: 12),
            Text(
              friend.user.name,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '微信号: ${friend.user.id}',
              style: const TextStyle(
                  fontSize: 13, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 20),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('删除好友',
                  style: TextStyle(color: Colors.red)),
              onTap: () async {
                Navigator.pop(context);
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('删除好友'),
                    content: Text(
                        '确定要删除好友「${friend.user.name}」吗？\n相关聊天记录也会被清空。'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('取消'),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                            foregroundColor: Colors.red),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('删除'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true && context.mounted) {
                  await context
                      .read<FriendsProvider>()
                      .removeFriend(friend.user.id);
                  if (context.mounted) Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
