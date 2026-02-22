import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../providers/chat_provider.dart';
import '../providers/friends_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_widget.dart';
import 'add_friend_page.dart';

/// "我" (Me) profile page — shows real user ID and supports name editing.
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

          // ── Add friend shortcut ────────────────────────────────────────────
          _SectionCard(children: [
            _Tile(
              icon: Icons.person_add_outlined,
              iconColor: AppTheme.primary,
              label: '添加好友',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddFriendPage()),
              ),
            ),
          ]),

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
              label: '清空 AI 聊天记录',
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
        content: const Text('确定要清空所有 AI 聊天记录吗？此操作不可撤销。'),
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
          content: Text('AI 聊天记录已清空'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}

// ── User card ─────────────────────────────────────────────────────────────────

class _UserCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<FriendsProvider>(
      builder: (context, provider, _) {
        final user = provider.currentUser;
        final name = user?.name ?? AppConfig.userName;
        final userId = user?.id ?? '加载中…';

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
                      name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: userId));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('微信号已复制'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Text(
                            '微信号: $userId',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.copy,
                              size: 14, color: AppTheme.textSecondary),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Edit name button
              IconButton(
                icon: const Icon(Icons.edit_outlined,
                    color: AppTheme.textSecondary),
                onPressed: () => _editName(context, provider, name),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _editName(
    BuildContext context,
    FriendsProvider provider,
    String currentName,
  ) async {
    final controller = TextEditingController(text: currentName);
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('修改昵称'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 20,
          decoration: const InputDecoration(
            hintText: '输入新昵称',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (newName != null && newName.isNotEmpty && context.mounted) {
      await provider.updateUserName(newName);
    }
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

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
