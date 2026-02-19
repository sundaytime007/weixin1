import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../widgets/message_bubble.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/chat_input_bar.dart';
import '../theme/app_theme.dart';

/// The reusable chat content widget — message list + typing indicator + input bar.
///
/// Used by:
/// - [ChatPage] on mobile (wrapped in a Scaffold)
/// - [DesktopLayout] on web/desktop (embedded directly in the right panel)
class ChatBody extends StatefulWidget {
  const ChatBody({super.key});

  @override
  State<ChatBody> createState() => _ChatBodyState();
}

class _ChatBodyState extends State<ChatBody> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Smoothly scroll to the newest message.
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_scrollController.hasClients &&
          _scrollController.position.maxScrollExtent > 0) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, provider, _) {
        // Trigger scroll whenever the message list changes.
        _scrollToBottom();

        final itemCount =
            provider.messages.length + (provider.isTyping ? 1 : 0);

        return Column(
          children: [
            // ── Message list ───────────────────────────────────────────────
            Expanded(
              child: ColoredBox(
                color: AppTheme.scaffoldBg,
                child: provider.isLoaded
                    ? ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 0,
                        ),
                        itemCount: itemCount,
                        itemBuilder: (context, index) {
                          // Last item is the typing indicator
                          if (provider.isTyping &&
                              index == provider.messages.length) {
                            return const TypingIndicator();
                          }
                          final msg = provider.messages[index];
                          return MessageBubble(
                            key: ValueKey(msg.id),
                            message: msg,
                            onRetry: msg.isFailed
                                ? () => provider.retryMessage(msg.id)
                                : null,
                          );
                        },
                      )
                    : const Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primary,
                        ),
                      ),
              ),
            ),

            // ── Input bar ──────────────────────────────────────────────────
            ChatInputBar(
              onSend: provider.sendMessage,
            ),
          ],
        );
      },
    );
  }
}
