// lib/screens/rate_tutor_screen.dart
import 'package:flutter/material.dart';
import 'package:discere_tutoring_app/models/tutor_model.dart';

class RateTutorScreen extends StatefulWidget {
  final TutorModel tutor;
  const RateTutorScreen({required this.tutor});

  @override
  State<RateTutorScreen> createState() => _RateTutorScreenState();
}

class _RateTutorScreenState extends State<RateTutorScreen> {
  double _rating = 4.0;
  final _reviewController = TextEditingController();

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  void _submit() {
    // demo: show a SnackBar. Later persist to DB.
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Thank you for rating ${widget.tutor.name}!')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Rate ${widget.tutor.name}'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(children: [
          Text('How was your session?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 12),
          Slider(value: _rating, min: 1, max: 5, divisions: 8, label: _rating.toStringAsFixed(1), onChanged: (v) => setState(()=> _rating = v)),
          SizedBox(height: 12),
          TextField(controller: _reviewController, decoration: InputDecoration(labelText: 'Write a review (optional)', border: OutlineInputBorder()), maxLines: 4),
          Spacer(),
          ElevatedButton(onPressed: _submit, child: Text('Submit Review'), style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 48))),
        ]),
      ),
    );
  }
}