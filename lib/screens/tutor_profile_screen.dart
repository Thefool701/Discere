import 'package:flutter/material.dart';
import 'package:discere_tutoring_app/models/tutor_model.dart';
import 'package:discere_tutoring_app/screens/rate_tutor_screen.dart';
import 'booking_screen.dart';
import 'package:discere_tutoring_app/services/chat_storage_service.dart';
import 'package:discere_tutoring_app/screens/chat_conversation_screen.dart';

class TutorProfileScreen extends StatelessWidget {
  final TutorModel tutor;
  const TutorProfileScreen({required this.tutor});

  List<Map<String, String>> _reviews() => [
    {'name': 'Anna', 'comment': 'Very patient and clear explanations!'},
    {'name': 'Brian', 'comment': 'Helped me improve!'},
    {'name': 'Chloe', 'comment': 'Friendly and professional.'},
  ];

  @override
  Widget build(BuildContext context) {
    final reviews = _reviews();

    return Scaffold(
      appBar: AppBar(
        title: Text("Tutor Profile"),
        actions: [
          TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RateTutorScreen(tutor: tutor))),
            child: Text("Rate", style: TextStyle(color: Colors.black)),
          ),
          TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookSessionScreen(tutor: tutor))),
            child: Text("Book Session", style: TextStyle(color: Colors.black)),
          ),
          TextButton(
            onPressed: () async {
              await ChatStorageService.addChat(
                tutorId: tutor.id,
                tutorName: tutor.name,
                image: tutor.profilePictureUrl,
              );

              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ChatConversationScreen(tutorId: tutor.id, tutorName: tutor.name, tutorImage: tutor.profilePictureUrl)),
              );
            },
            child: Text("Chat", style: TextStyle(color: Colors.black)),
          ),
        ],
      ),

      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Row(
            children: [
              CircleAvatar(radius: 42, backgroundImage: AssetImage(tutor.profilePictureUrl)),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tutor.name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text("Teaching: ${tutor.subjects.join(', ')}"),
                    Text("School: ${tutor.university}"),
                    Text("Location: ${tutor.location ?? 'Not specified'}"),
                    Row(children: [Icon(Icons.star, color: Colors.amber), Text(tutor.rating.toStringAsFixed(1))]),
                  ],
                ),
              )
            ],
          ),
          SizedBox(height: 20),
          Text("Bio", style: TextStyle(fontWeight: FontWeight.bold)),
          Text(tutor.bio ?? "This tutor provides clear and effective lessons."),
          SizedBox(height: 20),
          Text("Student Reviews", style: TextStyle(fontWeight: FontWeight.bold)),
          ...reviews.map((r) => Card(child: ListTile(
            leading: CircleAvatar(child: Text(r['name']![0])),
            title: Text(r['name']!),
            subtitle: Text(r['comment']!),
          ))),
        ],
      ),
    );
  }
}
