// lib/screens/tutor_detail_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:discere_tutoring_app/models/tutor_model.dart';
import 'chat_screen.dart';
import 'booking_screen.dart';

class TutorDetailScreen extends StatelessWidget {
  final TutorModel tutor;
  TutorDetailScreen({required this.tutor});

  String _createSessionId() => 's_${Random().nextInt(100000)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tutor.name)),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Hero(
            tag: 'tutor_${tutor.id}',
            child: CircleAvatar(radius: 36, child: Text(tutor.name.substring(0,1)),),
          ),
          SizedBox(height: 12),
          Text(tutor.name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Subjects: ${tutor.subjects.join(', ')}'),
          SizedBox(height: 8),
          Text('Availability: ${tutor.availability.join(', ')}'),
          SizedBox(height: 8),
          Text('Rating: ${tutor.rating}'),
          SizedBox(height: 8),
          Text('Rate: ₱${tutor.pricePerHour}/hr ${tutor.volunteer ? "(Volunteer)" : ""}'),
          Spacer(),
          Row(children: [
            Expanded(
              child: ElevatedButton(
                child: Text('Book Session'),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => BookSessionScreen(tutor: tutor)));
                },
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                child: Text('Chat (Demo)'),
                onPressed: () {
                  final sessionId = _createSessionId();
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(sessionId: sessionId, tutorName: tutor.name)));
                },
              ),
            )
          ])
        ]),
      ),
    );
  }
}