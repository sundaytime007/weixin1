import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../config/app_config.dart';
import '../providers/chat_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_widget.dart';
import '../pages/chat_body.dart';
import '../pages/profile_page.dart';

/// Desktop / web layout — mirrors WeChat desktop / WeChat Web (wx.qq.com).
///
/// ┌─────────────────────────────────────────────────────────────┐
/// │  [Icon strip] │  [Contact list panel]  │  [Chat window]     │
/// │   (52 px)     │      (260 px)          │   (flex: 1)        │
/// └─────────────────────────────────────────────────────────────┘
///
/// Displayed when screen width > [AppConfig.desktopBreakpoint].
class DesktopLayout extends StatefulWidget {
  const DesktopLayout({super.key});

  @override
  State<DesktopLayout> createState() => _DesktopLayoutState();
}

class _DesktopLayoutState extends State<DesktopLayout> {
  /// 0 = 微信 (chats), 1 = 我 (profile)
  int _selectedNav = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // ── Icon strip ─────────────────────────────────────────────────
          _IconStrip(
            selectedNav: _selectedNav,
            onNavChanged: (i) => setState(() => _selectedNav = i),
          ),

          // ── Left panel ─────────────────────────────────────────────────
          SizedBox(
            width: 260,
            child: _selectedNav == 0
                ? const _DesktopChatList()
                : const _DesktopProfilePanel(),
          ),

          // ── Divider ────────────────────────────────────────────────────
          Container(
            width: 1,
            color: const Color(0xFFD0D0D0),
          ),

          // ── Right: chat window ─────────────────────────────────────────
          Expanded(
            child: _DesktopChatPanel(),
          ),
        ],
      ),
    );
  }
}

// ── Icon strip ────────────────────────────────────────────────────────────────

class _IconStrip extends StatelessWidget {
  final int selectedNav;
  final ValueChanged<int> onNavChanged;

  const _IconStrip({
    required this.selectedNav,
    required this.onNavChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      color: AppTheme.sidebarBg,
      child: Column(
        children: [
          const SizedBox(height: 8),
          // Self avatar at top
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: UserAvatar(radius: 16),
          ),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 8),
          _NavItem(
            icon: Icons.chat_bubble_outline,
            activeIcon: Icons.chat_bubble,
            label: '微信',
            isActive: selectedNav == 0,
            onTap: () => onNavChanged(0),
          ),
          const Spacer(),
          _NavItem(
            icon: Icons.person_outline,
            activeIcon: Icons.person,
            label: '我',
            isActive: selectedNav == 1,
            onTap: () => onNavChanged(1),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10),
        color: Colors.transparent,
        child: Column(
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color: isActive ? AppTheme.primary : Colors.white60,
              size: 22,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                color: isActive ? AppTheme.primary : Colors.white60,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Desktop chat list (left panel when 微信 tab is active) ────────────────────

class _DesktopChatList extends StatelessWidget {
  const _DesktopChatList();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.sidebarListBg,
      child: Column(
        children: [
          // Header
          Container(
            height: 52,
            color: AppTheme.sidebarListBg,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.centerLeft,
            child: const Text(
              '微信',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          // Search box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Container(
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFDDDDDD), width: 0.5),
              ),
              child: const Row(
                children: [
                  SizedBox(width: 8),
                  Icon(Icons.search, size: 14, color: AppTheme.textSecondary),
                  SizedBox(width: 4),
                  Text(
                    '搜索',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Single AI contact tile
          Consumer<ChatProvider>(
            builder: (context, provider, _) {
              final lastMsg = provider.messages.isNotEmpty
                  ? provider.messages.last
                  : null;
              return _DesktopConversationTile(
                lastMessage: lastMsg?.content,
                timestamp: lastMsg?.timestamp,
                isTyping: provider.isTyping,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DesktopConversationTile extends StatelessWidget {
  final String? lastMessage;
  final DateTime? timestamp;
  final bool isTyping;

  const _DesktopConversationTile({
    this.lastMessage,
    this.timestamp,
    this.isTyping = false,
  });

  String _formatTime(DateTime? dt) {
    if (dt == null) return '';
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return DateFormat.Hm().format(dt);
    }
    return DateFormat('MM/dd').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    // Desktop: tile is always "selected" since there's only one contact.
    return Container(
      color: const Color(0xFFDDEED4), // WeChat selected-item green tint
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          const BotAvatar(radius: 20),
          const SizedBox(width: 10),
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
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      _formatTime(timestamp),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  isTyping
                      ? '对方正在输入…'
                      : (lastMessage ?? '开始对话吧…'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: isTyping ? AppTheme.primary : AppTheme.textSecondary,
                    fontStyle:
                        isTyping ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Desktop profile panel ─────────────────────────────────────────────────────

class _DesktopProfilePanel extends StatelessWidget {
  const _DesktopProfilePanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.sidebarListBg,
      child: Column(
        children: [
          Container(
            height: 52,
            color: AppTheme.sidebarListBg,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.centerLeft,
            child: const Text(
              '我',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          // Mini user card
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const UserAvatar(radius: 24),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConfig.userName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      AppConfig.userId,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Desktop chat panel (right side) ──────────────────────────────────────────

class _DesktopChatPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Desktop chat title bar
        Container(
          height: 52,
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: AppTheme.dividerColor, width: 0.5),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const BotAvatar(radius: 14),
              const SizedBox(width: 10),
              Text(
                AppConfig.botName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
        // Chat body (message list + input)
        const Expanded(child: ChatBody()),
      ],
    );
  }
}
