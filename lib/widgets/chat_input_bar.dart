import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// WeChat-style message input bar.
///
/// Shows voice / emoji / attachment icons when the text field is empty.
/// When text is typed, those icons are replaced with a "发送" button.
class ChatInputBar extends StatefulWidget {
  final ValueChanged<String> onSend;

  const ChatInputBar({super.key, required this.onSend});

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final hasText = _controller.text.trim().isNotEmpty;
    if (hasText != _hasText) setState(() => _hasText = hasText);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    _controller.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.inputBarBg,
        border: Border(
          top: BorderSide(color: AppTheme.dividerColor, width: 0.5),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Voice button placeholder
            _IconBtn(
              icon: Icons.mic_none_outlined,
              onPressed: () {},
              tooltip: '语音',
            ),

            // Text field
            Expanded(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(minHeight: 36, maxHeight: 120),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: const Color(0xFFDDDDDD),
                      width: 0.5,
                    ),
                  ),
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    decoration: const InputDecoration(
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      border: InputBorder.none,
                      hintText: '发送消息',
                      hintStyle: TextStyle(
                        color: Color(0xFFBBBBBB),
                        fontSize: 14,
                      ),
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppTheme.textPrimary,
                      height: 1.4,
                    ),
                    // Ctrl+Enter / Cmd+Enter sends on web/desktop
                    onSubmitted: (_) => _send(),
                  ),
                ),
              ),
            ),

            // Right-side buttons
            if (!_hasText) ...[
              _IconBtn(
                icon: Icons.insert_emoticon_outlined,
                onPressed: () {},
                tooltip: '表情',
              ),
              _IconBtn(
                icon: Icons.add_circle_outline,
                onPressed: () {},
                tooltip: '更多',
              ),
            ] else ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: _send,
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '发送',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;

  const _IconBtn({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        icon: Icon(icon),
        color: AppTheme.textSecondary,
        iconSize: 24,
        onPressed: onPressed,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      ),
    );
  }
}
