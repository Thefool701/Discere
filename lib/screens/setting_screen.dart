// lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class SettingsScreen extends StatefulWidget {
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _darkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Use a Stack so we can put a bottom-centered rounded logout button overlay
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 120),
            children: [
              const ListTile(
                leading: Icon(Icons.person_outline),
                title: Text('Profile'),
                subtitle: Text('Edit your profile'),
              ),
              ListTile(
                leading: const Icon(Icons.account_box_outlined),
                title: const Text('Account'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => _PlaceholderPage(
                            title: 'Account',
                            content: 'Account settings will go here.'))),
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('About Us'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => _PlaceholderPage(
                            title: 'About Us',
                            content: 'About Discere prototype'))),
              ),
              ListTile(
                leading: const Icon(Icons.star_rate_outlined),
                title: const Text('Rate Us'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => _PlaceholderPage(
                            title: 'Rate Us',
                            content: 'Rate us dialog / redirect (demo)'))),
              ),
              ListTile(
                leading: const Icon(Icons.rule),
                title: const Text('Terms & Policies'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => _PlaceholderPage(
                            title: 'Terms & Policies',
                            content: 'Terms and policies content (demo)'))),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Notifications'),
                subtitle:
                    const Text('Receive notifications for session updates'),
                value: _notifications,
                onChanged: (v) => setState(() => _notifications = v),
              ),
              SwitchListTile(
                title: const Text('Dark Mode (demo)'),
                subtitle: const Text('Toggle app theme (demo only)'),
                value: _darkMode,
                onChanged: (v) => setState(() => _darkMode = v),
              ),
              const SizedBox(height: 12),
              ListTile(
                title: const Text('Version'),
                subtitle: const Text('v1.0.0 (prototype)'),
              ),
              const SizedBox(height: 80) // leave space for logout button
            ],
          ),

          // Bottom-centered rounded logout button (non-functional)
          Positioned(
            bottom: 18,
            left: 24,
            right: 24,
            child: Center(
              child: ElevatedButton(
                onPressed: () async {
                  // Sign out and return to the welcome (auth) screen
                  await AuthService.signOut();
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Signed out')));
                  Navigator.pushNamedAndRemoveUntil(
                      context, '/welcome', (route) => false);
                },
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 28),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28)),
                  elevation: 6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.logout),
                    SizedBox(width: 12),
                    Text('Logout', style: TextStyle(fontSize: 16)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Simple placeholder page used by many settings entries
class _PlaceholderPage extends StatelessWidget {
  final String title;
  final String content;
  const _PlaceholderPage({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
          child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(content, textAlign: TextAlign.center))),
    );
  }
}
