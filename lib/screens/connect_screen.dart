import 'dart:math';

import 'package:flutter/material.dart';
import '../services/local_data_service.dart';
import '../models/tutor_model.dart';
import 'chat_conversation_screen.dart';

class ConnectScreen extends StatefulWidget {
  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  List<TutorModel> _tutors = [];

  @override
  void initState() {
    super.initState();
    _tutors = _getActiveTutors();
  }

  List<TutorModel> _getActiveTutors() {
    final allTutors = LocalDataService.sampleTutors();
    // Shuffle the list to get a random selection
    allTutors.shuffle();
    // Return the first 3 tutors, or fewer if the list is smaller
    return allTutors.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar is managed by MainNavigation; keep body only
      body: SafeArea(
        child: Column(
          children: [
            // Header for Messages
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
              child: Row(
                children: [
                  Text('Messages', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  Spacer(),
                  Icon(Icons.chat_bubble_outline),
                ],
              ),
            ),

            Divider(height: 1),

            // Chat list
            Expanded(
              child: ListView.builder(
                itemCount: _tutors.length,
                itemBuilder: (context, index) {
                  final t = _tutors[index];
                  final lastMsg = "Hi ${t.name.split(' ').first}, are you available for ${t.subjects.isNotEmpty ? t.subjects[0] : 'a session'}?";
                  final subtitle = "${t.subjects.join(', ')} • ${t.rating.toStringAsFixed(1)} ★";
                  final unreadCount = Random().nextInt(3) + 1;

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: AssetImage(t.profilePictureUrl),
                      backgroundColor: Colors.grey[200],
                      child: t.profilePictureUrl.isEmpty ? Text(t.name[0]) : null,
                    ),
                    title: Text(t.name, style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('2:41 PM', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                        SizedBox(height: 6),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.blueAccent, borderRadius: BorderRadius.circular(12)),
                          child: Text(unreadCount.toString(), style: TextStyle(color: Colors.white, fontSize: 12)),
                        )
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ChatConversationScreen(tutor: t)),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}