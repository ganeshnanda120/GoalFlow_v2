/// Main shell screen with bottom navigation.
/// Provides navigation between Home, Challenges, Progress, Daily Notes, and Profile sections.

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'home/home_screen.dart';
import 'daily_notes/daily_notes_screen.dart';
import 'challenges/challenges_screen.dart';
import 'profile/profile_screen.dart';
import 'home/progress_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({Key? key}) : super(key: key);

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = [
    HomeScreen(),
    ChallengesScreen(),
    ProgressScreen(),
    DailyNotesScreen(),
    ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: <BottomNavigationBarItem>[
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.flag_outlined),
            activeIcon: Icon(Icons.flag),
            label: 'Challenges',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.trending_up_outlined),
            activeIcon: Icon(Icons.trending_up),
            label: 'Progress',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.book_outlined),
            activeIcon: Icon(Icons.book),
            label: 'Daily Notes',
          ),
          BottomNavigationBarItem(
            icon: Consumer<AuthProvider>(
              builder: (context, auth, _) {
                final imagePath = auth.currentUser?.profileImagePath;
                if (imagePath != null && imagePath.isNotEmpty) {
                  return Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.grey.withOpacity(0.5),
                        width: 1,
                      ),
                      image: DecorationImage(
                        image: kIsWeb
                            ? NetworkImage(imagePath)
                            : FileImage(File(imagePath)) as ImageProvider,
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                }
                return const Icon(Icons.person_outlined);
              },
            ),
            activeIcon: Consumer<AuthProvider>(
              builder: (context, auth, _) {
                final imagePath = auth.currentUser?.profileImagePath;
                if (imagePath != null && imagePath.isNotEmpty) {
                  return Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary,
                        width: 2,
                      ),
                      image: DecorationImage(
                        image: kIsWeb
                            ? NetworkImage(imagePath)
                            : FileImage(File(imagePath)) as ImageProvider,
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                }
                return const Icon(Icons.person);
              },
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
