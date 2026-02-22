import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/friends_provider.dart';
import '../theme/app_theme.dart';
import 'chat_list_page.dart';
import 'contacts_page.dart';
import 'profile_page.dart';

/// Mobile navigation shell — four-tab WeChat-style bottom bar.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  static const _pages = <Widget>[
    ChatListPage(),
    ContactsPage(),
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
      bottomNavigationBar: Consumer<FriendsProvider>(
        builder: (context, friendsProvider, _) {
          final unread = friendsProvider.totalUnread;
          return BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (i) {
              if (i == 2) return; // 发现 still disabled
              setState(() => _currentIndex = i);
            },
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.chat_bubble_outline),
                activeIcon: Icon(Icons.chat_bubble),
                label: '微信',
              ),
              BottomNavigationBarItem(
                icon: _BadgedIcon(icon: Icons.contacts_outlined, badgeCount: unread),
                activeIcon: _BadgedIcon(icon: Icons.contacts, badgeCount: unread),
                label: '通讯录',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.explore_outlined, color: Colors.grey[400]),
                label: '发现',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: '我',
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Badge overlay for tab bar icons showing unread count.
class _BadgedIcon extends StatelessWidget {
  final IconData icon;
  final int badgeCount;

  const _BadgedIcon({required this.icon, required this.badgeCount});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        if (badgeCount > 0)
          Positioned(
            top: -4,
            right: -8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 14),
              child: Text(
                badgeCount > 99 ? '99+' : '$badgeCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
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
