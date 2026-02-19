import 'package:flutter/material.dart';
import '../models/message.dart';
import '../theme/app_theme.dart';
import 'avatar_widget.dart';

/// Renders a single chat message bubble.
///
/// User messages are right-aligned (green bubble).
/// Bot messages are left-aligned (white bubble with avatar).
/// Failed messages display a red exclamation button; tapping it triggers [onRetry].
/// Messages in the [sending] state show a small circular progress indicator.
class MessageBubble extends StatelessWidget {
  final Message message;

  /// Called when the user taps the retry icon on a failed message.
  final VoidCallback? onRetry;

  const MessageBubble({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
      child: message.isUser
          ? _UserBubble(message: message, onRetry: onRetry)
          : _BotBubble(message: message),
    );
  }
}

// ── User bubble ───────────────────────────────────────────────────────────────

class _UserBubble extends StatelessWidget {
  final Message message;
  final VoidCallback? onRetry;

  const _UserBubble({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Error icon with tap-to-retry
        if (message.isFailed && onRetry != null)
          GestureDetector(
            onTap: onRetry,
            child: const Padding(
              padding: EdgeInsets.only(right: 6, bottom: 2),
              child: Icon(Icons.error, color: AppTheme.failColor, size: 22),
            ),
          ),
        // Spinner while sending
        if (message.isSending)
          const Padding(
            padding: EdgeInsets.only(right: 6, bottom: 4),
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        // Bubble
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: message.isFailed
                  ? AppTheme.userBubble.withOpacity(0.6)
                  : AppTheme.userBubble,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(4),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Text(
              message.content,
              style: const TextStyle(
                fontSize: 15,
                color: AppTheme.textPrimary,
                height: 1.4,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        const UserAvatar(radius: 18),
      ],
    );
  }
}

// ── Bot bubble ────────────────────────────────────────────────────────────────

class _BotBubble extends StatelessWidget {
  final Message message;

  const _BotBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const BotAvatar(radius: 18),
        const SizedBox(width: 8),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: AppTheme.botBubble,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.content,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppTheme.textPrimary,
                    height: 1.4,
                  ),
                ),
                // Optional emotion tag badge
                if (message.emotionTag != null) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.scaffoldBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      message.emotionTag!,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
