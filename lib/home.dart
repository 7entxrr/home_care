import 'package:flutter/material.dart';

import 'models/truecaller_profile.dart';
import 'pages/chat_page.dart';
import 'pages/notes_page.dart';
import 'pages/profile_page.dart';

class Home extends StatefulWidget {
  const Home({super.key, required this.profile});

  final TruecallerProfile profile;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _currentIndex = 0;

  late final List<Widget> _pages = [
    NotesPage(profile: widget.profile),
    ChatPage(profile: widget.profile),
  ];

  static const _titles = ['Home', 'Chat'];

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfilePage(profile: widget.profile),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: _openProfile,
          icon: const Icon(Icons.home),
          tooltip: 'Profile',
        ),
        title: Text(_titles[_currentIndex]),
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) =>
            setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Chat',
          ),
        ],
      ),
    );
  }
}
