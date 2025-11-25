
import 'package:flutter/material.dart';
import '../models/tutor_model.dart';

class TutorDetailScreen extends StatelessWidget {
  final TutorModel tutor;

  const TutorDetailScreen({Key? key, required this.tutor}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tutor.name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Subjects: ${tutor.subjects.join(', ')}', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('Available: ${tutor.availability.isNotEmpty ? 'Yes' : 'No'}', style: TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
