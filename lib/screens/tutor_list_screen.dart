// lib/screens/tutor_list_screen.dart
import 'package:flutter/material.dart';
import '../models/student_request.dart';
import '../services/local_data_service.dart';
//import '../models/tutor_model.dart';
import 'tutor_detail_screen.dart';
import '../widgets/tutor_item.dart';

class TutorListScreen extends StatelessWidget {
  final StudentRequest request;

  const TutorListScreen({Key? key, required this.request}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final tutors = LocalDataService.sampleTutors().where((tutor) {
      final subjectMatch = tutor.subjects.any((s) => s.toLowerCase().contains(request.subject.toLowerCase()));
      final slotMatch = tutor.availability.any((s) => s.toLowerCase().contains(request.desiredSlot.toLowerCase()));
      final priceMatch = request.needsFree ? tutor.pricePerHour == 0 : tutor.pricePerHour <= request.maxBudget;
      return subjectMatch && slotMatch && priceMatch;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Available Tutors')),
      body: tutors.isEmpty
          ? Center(child: Text('No tutors found matching your criteria.'))
          : ListView.builder(
              itemCount: tutors.length,
              itemBuilder: (_, i) {
                final t = tutors[i];
                return TutorItem(
                  tutor: t,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TutorDetailScreen(tutor: t))),
                );
              },
            ),
    );
  }
}
