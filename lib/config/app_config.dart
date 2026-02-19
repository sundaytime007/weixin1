/// Central configuration for the AI Chat app.
/// Edit these values to customise the bot's identity, backend URL, and avatars.
class AppConfig {
  // ─── Backend API ─────────────────────────────────────────────────────────────
  /// Base URL of your FastAPI backend. No trailing slash.
  static const String apiBaseUrl = 'http://localhost:8000';

  /// Endpoint for sending chat messages.
  static const String chatEndpoint = '/chat';

  /// How long to wait for the backend before marking a request as failed.
  static const Duration requestTimeout = Duration(seconds: 30);

  // ─── User Identity ───────────────────────────────────────────────────────────
  static const String userId = 'user_001';
  static const String userName = '我';

  /// Asset path for the user's own avatar.
  /// Place the image in assets/images/ and uncomment the assets section in
  /// pubspec.yaml. Set to null to use the default placeholder.
  static const String? userAvatarAsset = null;
  // Example: static const String? userAvatarAsset = 'assets/images/user.png';

  // ─── Bot Identity ────────────────────────────────────────────────────────────
  static const String botName = 'AI 助手';
  static const String botId = 'ai_assistant';

  /// Asset path for the bot's avatar.
  /// Same instructions as userAvatarAsset above.
  static const String? botAvatarAsset = null;
  // Example: static const String? botAvatarAsset = 'assets/images/bot.png';

  // ─── UI Behaviour ────────────────────────────────────────────────────────────
  /// Duration (ms) of the "对方正在输入…" delay before the bot reply appears.
  static const int typingDelayMs = 1500;

  /// Maximum messages kept in local storage.
  static const int maxLocalMessages = 500;

  // ─── Responsive layout ───────────────────────────────────────────────────────
  /// Screen width threshold above which the desktop split-screen layout is used.
  static const double desktopBreakpoint = 768.0;
}
