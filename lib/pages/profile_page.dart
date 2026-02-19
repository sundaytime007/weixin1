import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../providers/chat_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_widget.dart';

/// "我" (Me) profile page — mirrors WeChat's personal settings screen.
/// Only features relevant to this AI chat app are kept; others are placeholders.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      appBar: AppBar(title: const Text('我')),
      body: ListView(
        children: [
          // ── User card ──────────────────────────────────────────────────────
          _UserCard(),

          const SizedBox(height: 10),

          // ── Functional rows ────────────────────────────────────────────────
          _SectionCard(children: [
            _Tile(
              icon: Icons.collections_bookmark_outlined,
              iconColor: const Color(0xFFFF9800),
              label: '收藏',
              onTap: () {},
            ),
            const Divider(indent: 56),
            _Tile(
              icon: Icons.history_outlined,
              iconColor: const Color(0xFF2196F3),
              label: '聊天记录',
              onTap: () {},
            ),
          ]),

          const SizedBox(height: 10),

          // ── API info ───────────────────────────────────────────────────────
          _SectionCard(children: [
            _Tile(
              icon: Icons.info_outline,
              iconColor: AppTheme.primary,
              label: '后端配置',
              trailing: Text(
                AppConfig.apiBaseUrl,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => _showApiInfo(context),
            ),
          ]),

          const SizedBox(height: 10),

          // ── Danger zone ────────────────────────────────────────────────────
          _SectionCard(children: [
            _Tile(
              icon: Icons.delete_outline,
              iconColor: Colors.red,
              label: '清空聊天记录',
              labelColor: Colors.red,
              onTap: () => _confirmClear(context),
            ),
          ]),

          const SizedBox(height: 10),

          // ── Settings ───────────────────────────────────────────────────────
          _SectionCard(children: [
            _Tile(
              icon: Icons.settings_outlined,
              iconColor: AppTheme.textSecondary,
              label: '设置',
              onTap: () {},
            ),
          ]),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  void _showApiInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('后端配置'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoRow('接口地址', AppConfig.apiBaseUrl),
            _InfoRow('聊天端点', AppConfig.chatEndpoint),
            _InfoRow('用户 ID', AppConfig.userId),
            _InfoRow('Bot 名称', AppConfig.botName),
            const SizedBox(height: 12),
            const Text(
              '如需修改，请编辑 lib/config/app_config.dart',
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

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('清空聊天记录'),
        content: const Text('确定要清空所有聊天记录吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('清空'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<ChatProvider>().clearChat();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('聊天记录已清空'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _UserCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Row(
        children: [
          const UserAvatar(radius: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConfig.userName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '微信号: ${AppConfig.userId}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final List<Widget> children;
  const _SectionCard({required this.children});

  @override
  Widget build(BuildContext context) =>
      Container(color: Colors.white, child: Column(children: children));
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final Color? labelColor;
  final Widget? trailing;
  final VoidCallback onTap;

  const _Tile({
    required this.icon,
    required this.iconColor,
    required this.label,
    this.labelColor,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          color: labelColor ?? AppTheme.textPrimary,
        ),
      ),
      trailing: trailing ??
          const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
      onTap: onTap,
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                  fontSize: 13, color: AppTheme.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
