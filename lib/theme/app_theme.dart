import 'package:flutter/material.dart';

/// WeChat-faithful colour palette and global theme.
class AppTheme {
  // ── Brand colours ────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF07C160); // WeChat green (buttons, FAB)
  static const Color appBarBg = Color(0xFF2C2C2C); // Dark navigation bar
  static const Color scaffoldBg = Color(0xFFEDEDED); // Chat background grey
  static const Color userBubble = Color(0xFF95EC69); // Outgoing message bubble
  static const Color botBubble = Color(0xFFFFFFFF); // Incoming message bubble
  static const Color inputBarBg = Color(0xFFF6F6F6); // Input area background
  static const Color bottomNavBg = Color(0xFFF7F7F7); // Bottom navigation bar
  static const Color dividerColor = Color(0xFFE0E0E0);
  static const Color badgeColor = Color(0xFFFA3434); // Unread badge / error red
  static const Color failColor = Color(0xFFE03030); // Failed-message icon red
  static const Color textPrimary = Color(0xFF191919);
  static const Color textSecondary = Color(0xFF888888);

  // ── Desktop sidebar ──────────────────────────────────────────────────────────
  static const Color sidebarBg = Color(0xFF2C2C2C); // Left icon strip
  static const Color sidebarListBg = Color(0xFFF5F5F5); // Contact list panel

  static ThemeData get theme => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          primary: primary,
        ),
        scaffoldBackgroundColor: scaffoldBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: appBarBg,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: bottomNavBg,
          selectedItemColor: primary,
          unselectedItemColor: Color(0xFF888888),
          showSelectedLabels: true,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: TextStyle(fontSize: 10),
          unselectedLabelStyle: TextStyle(fontSize: 10),
          elevation: 1,
        ),
        dividerTheme: const DividerThemeData(
          color: dividerColor,
          thickness: 0.5,
          space: 0,
        ),
        useMaterial3: false,
      );
}
