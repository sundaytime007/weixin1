import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'chat_list_page.dart';
import 'profile_page.dart';

/// Mobile navigation shell — four-tab WeChat-style bottom bar.
///
/// Only "微信" (chats) and "我" (profile) are active.
/// 通讯录 and 发现 show a placeholder screen; keeping them preserves
/// the authentic WeChat tab layout without distracting from the AI chat.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  static const _pages = <Widget>[
    ChatListPage(),
    _DisabledPage(title: '通讯录'),
    _DisabledPage(title: '发现'),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) {
          // Tabs 1 & 2 are disabled
          if (i == 1 || i == 2) return;
          setState(() => _currentIndex = i);
        },
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: '微信',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.contacts_outlined,
              color: Colors.grey[400],
            ),
            label: '通讯录',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.explore_outlined,
              color: Colors.grey[400],
            ),
            label: '发现',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: '我',
          ),
        ],
      ),
    );
  }
}

/// Placeholder for disabled tabs.
class _DisabledPage extends StatelessWidget {
  final String title;
  const _DisabledPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.construction, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              '此功能暂未开放',
              style: TextStyle(color: Colors.grey[600], fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
