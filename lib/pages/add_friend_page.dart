import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/app_user.dart';
import '../models/friend.dart';
import '../providers/friends_provider.dart';
import '../services/user_service.dart';
import '../theme/app_theme.dart';
import '../widgets/friend_avatar.dart';
import 'user_chat_page.dart';

class AddFriendPage extends StatefulWidget {
  const AddFriendPage({super.key});

  @override
  State<AddFriendPage> createState() => _AddFriendPageState();
}

class _AddFriendPageState extends State<AddFriendPage> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  bool _isSearching = false;
  Friend? _result;      // found but not yet added
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // ── Search ─────────────────────────────────────────────────────────────────

  Future<void> _search() async {
    final id = _controller.text.trim();
    if (id.isEmpty) return;

    final provider = context.read<FriendsProvider>();
    final currentId = provider.currentUser?.id;

    setState(() {
      _isSearching = true;
      _result = null;
      _errorMessage = null;
    });

    // Simulate a network lookup delay
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    if (id == currentId) {
      setState(() {
        _isSearching = false;
        _errorMessage = '不能添加自己为好友';
      });
      return;
    }

    if (provider.isFriend(id)) {
      setState(() {
        _isSearching = false;
        _errorMessage = '「$id」已经是你的好友了';
      });
      return;
    }

    // Validate ID format (wx_xxxxxxxx)
    if (!id.startsWith('wx_') || id.length < 6) {
      setState(() {
        _isSearching = false;
        _errorMessage = '未找到该用户，请确认 ID 正确（格式：wx_xxxxxxxx）';
      });
      return;
    }

    // Build an AppUser from the ID (in a real app this would come from backend)
    final suffix = id.length >= 7 ? id.substring(id.length - 4) : id;
    final foundUser = AppUser(
      id: id,
      name: '用户$suffix',
      avatarColorValue: UserService.colorForUserId(id),
    );

    setState(() {
      _isSearching = false;
      _result = Friend(user: foundUser);
    });
  }

  // ── Add friend ─────────────────────────────────────────────────────────────

  Future<void> _addFriend() async {
    if (_result == null) return;
    final provider = context.read<FriendsProvider>();
    final added = await provider.addFriendById(_result!.user.id);
    if (!mounted) return;

    if (added != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('已添加好友「${added.user.name}」'),
          backgroundColor: AppTheme.primary,
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => UserChatPage(friend: added)),
      );
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      appBar: AppBar(title: const Text('添加好友')),
      body: ListView(
        children: [
          // ── My ID card ─────────────────────────────────────────────────────
          _MyIdCard(),

          const SizedBox(height: 12),

          // ── Search input ───────────────────────────────────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    decoration: InputDecoration(
                      hintText: '输入对方的微信号（wx_xxxxxxxx）',
                      hintStyle: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppTheme.dividerColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppTheme.dividerColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                            const BorderSide(color: AppTheme.primary, width: 1.5),
                      ),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      isDense: true,
                    ),
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _search(),
                    onChanged: (_) {
                      if (_errorMessage != null || _result != null) {
                        setState(() {
                          _errorMessage = null;
                          _result = null;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _isSearching ? null : _search,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: _isSearching
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('搜索'),
                ),
              ],
            ),
          ),

          // ── Error ──────────────────────────────────────────────────────────
          if (_errorMessage != null)
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 13),
              ),
            ),

          // ── Result card ────────────────────────────────────────────────────
          if (_result != null) ...[
            const SizedBox(height: 12),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  FriendAvatar(
                    name: _result!.user.name,
                    colorValue: _result!.user.avatarColorValue,
                    radius: 30,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _result!.user.name,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '微信号: ${_result!.user.id}',
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _addFriend,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6)),
                    ),
                    child: const Text('添加'),
                  ),
                ],
              ),
            ),
          ],

          // ── Tips ───────────────────────────────────────────────────────────
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              '将你的微信号分享给朋友，让对方输入你的 ID 即可搜索添加。\n'
              '好友添加后可在「通讯录」查看，点击即可发起聊天。',
              style: TextStyle(
                  fontSize: 12, color: Colors.grey[500], height: 1.6),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

// ── My ID card widget ─────────────────────────────────────────────────────────

class _MyIdCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<FriendsProvider>(
      builder: (context, provider, _) {
        final myId = provider.currentUser?.id ?? '加载中…';
        return Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              const Icon(Icons.badge_outlined,
                  color: AppTheme.primary, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('我的微信号',
                        style: TextStyle(
                            fontSize: 12, color: AppTheme.textSecondary)),
                    const SizedBox(height: 2),
                    Text(
                      myId,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: myId));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('已复制微信号'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                child: const Row(
                  children: [
                    Icon(Icons.copy, size: 16, color: AppTheme.textSecondary),
                    SizedBox(width: 4),
                    Text('复制',
                        style: TextStyle(
                            fontSize: 13, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
