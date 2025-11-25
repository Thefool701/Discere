// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/local_storage_service.dart';

class ProfileScreen extends StatefulWidget {
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  String _role = 'student';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await LocalStorageService.loadProfile();
    if (p != null) {
      _name.text = p.name;
      _email.text = p.email;
      _role = p.role;
    }
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    final user = UserModel(uid: 'local', name: _name.text.trim(), email: _email.text.trim(), role: _role);
    await LocalStorageService.saveProfile(user);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Profile saved')));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return Center(child: CircularProgressIndicator());
    return Padding(
      padding: EdgeInsets.all(12),
      child: Column(
        children: [
          TextField(controller: _name, decoration: InputDecoration(labelText: 'Full name')),
          SizedBox(height: 8),
          TextField(controller: _email, decoration: InputDecoration(labelText: 'Email')),
          SizedBox(height: 8),
          Row(children: [
            Text('Role: '),
            SizedBox(width: 12),
            DropdownButton<String>(
              value: _role,
              items: ['student', 'tutor'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(()=> _role = v ?? 'student'),
            )
          ]),
          SizedBox(height: 16),
          ElevatedButton(onPressed: _save, child: Text('Save Profile'))
        ],
      ),
    );
  }
}
