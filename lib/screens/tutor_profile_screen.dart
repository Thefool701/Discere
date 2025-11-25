// lib/screens/tutor_profile_screen.dart
import 'package:flutter/material.dart';
import '../models/tutor_model.dart';
import 'rate_tutor_screen.dart';

class TutorProfileScreen extends StatelessWidget {
  final TutorModel tutor;
  const TutorProfileScreen({required this.tutor});

  // sample reviews (static for demo)
  List<Map<String, String>> _sampleReviews() {
    return [
      {'name': 'Alice', 'comment': 'Very patient and clear explanations.'},
      {'name': 'Ben', 'comment': 'Helped me pass my exams!'},
      {'name': 'Cara', 'comment': 'Good examples and friendly.'},
    ];
  }

  @override
  Widget build(BuildContext context) {
    final reviews = _sampleReviews();
    return Scaffold(
      appBar: AppBar(
        title: Text("Tutor's profile"),
        actions: [
          TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RateTutorScreen(tutor: tutor))), child: Text('Rate', style: TextStyle(color: Colors.black))),
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Connect', style: TextStyle(color: Colors.black))),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Row(children: [
            CircleAvatar(radius: 44, backgroundImage: AssetImage(tutor.profilePictureUrl), backgroundColor: Colors.grey[200]),
            SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tutor.name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text('Teaching: ${tutor.subjects.join(', ')}', style: TextStyle(fontSize: 14)),
                SizedBox(height: 4),
                Text('School: Community Academy', style: TextStyle(fontSize: 14)),
                SizedBox(height: 6),
                Row(children: [
                  Icon(Icons.star, color: Colors.amber),
                  SizedBox(width: 6),
                  Text(tutor.rating.toStringAsFixed(1)),
                ])
              ]),
            )
          ]),

          SizedBox(height: 18),
          Text('Bio', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('This tutor is experienced in delivering clear and practical lessons. (Demo bio)'),
          SizedBox(height: 18),

          Text('Student Reviews', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          ...reviews.map((r) => Card(
            margin: EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              leading: CircleAvatar(child: Text(r['name']![0])),
              title: Text(r['name']!),
              subtitle: Text(r['comment']!),
            ),
          )).toList()
        ],
      ),
    );
  }
}
