import 'package:flutter/material.dart';
import 'connect_screen.dart';
import 'profile_screen.dart';
import 'session_screen.dart';
import 'setting_screen.dart';
import 'home_screen.dart'; // keep home for quick access

class MainNavigation extends StatefulWidget {
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    HomeScreen(),      // Dashboard or summary
    ConnectScreen(),   // Matching UI
    ProfileScreen(),   // Editable profile
    SessionsScreen(),   // Booking history
    SettingsScreen(),  // Settings
  ];

  final List<String> _titles = ['Home', 'Connect', 'Profile', 'Session', 'Settings'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_currentIndex])),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (i) => setState(()=> _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: 'Connect'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          BottomNavigationBarItem(icon: Icon(Icons.schedule), label: 'Session'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
