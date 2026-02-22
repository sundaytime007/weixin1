import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/app_config.dart';
import 'providers/chat_provider.dart';
import 'providers/friends_provider.dart';
import 'theme/app_theme.dart';
import 'pages/home_page.dart';
import 'layout/desktop_layout.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ChatProvider()..loadMessages(),
        ),
        ChangeNotifierProvider(
          create: (_) => FriendsProvider()..load(),
        ),
      ],
      child: const AiWeChatApp(),
    ),
  );
}

class AiWeChatApp extends StatelessWidget {
  const AiWeChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.botName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const _ResponsiveShell(),
    );
  }
}

/// Switches between mobile [HomePage] and [DesktopLayout] based on screen width.
class _ResponsiveShell extends StatelessWidget {
  const _ResponsiveShell();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= AppConfig.desktopBreakpoint) {
          return const DesktopLayout();
        }
        return const HomePage();
      },
    );
  }
}
