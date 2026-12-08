import 'package:flutter/material.dart';

import '../../features/catalogue/discover_screen.dart';
import '../../features/collection/collection_screen.dart';
import '../../features/roulette/roulette_screen.dart';
import '../../features/diary/diary_screen.dart';
import '../../features/settings/profile_screen.dart';

import '../theme/app_colors.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const _screens = [
    DiscoverScreen(),
    CollectionScreen(),
    RouletteScreen(),
    DiaryScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _screens[_selectedIndex]),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,

        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: 'Discover',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.library_music_outlined),
            activeIcon: Icon(Icons.library_music),
            label: 'Collection',
          ),

          BottomNavigationBarItem(
            icon: CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.burgundy,
              child: Icon(Icons.album, color: AppColors.ivory, size: 30),
            ),
            label: 'Roulette',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            activeIcon: Icon(Icons.menu_book),
            label: 'Diary',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
