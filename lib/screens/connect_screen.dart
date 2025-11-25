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
    allTutors.shuffle();
    return allTutors.take(4).toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                children: [
                  Text(
                    "Messages",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  Spacer(),
                  Icon(Icons.chat_bubble_outline, size: 26),
                ],
              ),
            ),

            Divider(height: 1),

            // CHAT LIST
            Expanded(
              child: ListView.separated(
                itemCount: _tutors.length,
                separatorBuilder: (_, __) => Divider(height: 1),
                itemBuilder: (context, index) {
                  final t = _tutors[index];
                  final subject =
                  t.subjects.isNotEmpty ? t.subjects[0] : "the subject";

                  // Student-initiated message preview
                  final previewMsg =
                      "Hi ${t.name.split(' ').first}, are you available to teach $subject?";

                  final subtitle =
                      "$subject • ${t.rating.toStringAsFixed(1)} ★ • ${t.volunteer ? "Volunteer" : "Paid"}";

                  final unreadCount = Random().nextInt(3);

                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatConversationScreen(tutor: t),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          // Profile Photo
                          CircleAvatar(
                            radius: 26,
                            backgroundImage: AssetImage(t.profilePictureUrl),
                            backgroundColor: Colors.grey[300],
                            child: t.profilePictureUrl.isEmpty
                                ? Text(
                              t.name[0].toUpperCase(),
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold),
                            )
                                : null,
                          ),

                          SizedBox(width: 14),

                          // Name + Subject + Message
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.name,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),

                                SizedBox(height: 4),

                                Text(
                                  subtitle,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[600],
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),

                                SizedBox(height: 6),

                                Text(
                                  previewMsg,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[800],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),

                          SizedBox(width: 10),

                          // Time + Unread badge
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "2:41 PM",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),

                              SizedBox(height: 8),

                              if (unreadCount > 0)
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.deepPurple,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    unreadCount.toString(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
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
