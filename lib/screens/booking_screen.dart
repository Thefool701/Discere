// lib/screens/booking_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/tutor_model.dart';
import '../models/booking_model.dart';
import '../services/local_storage_service.dart';
import 'chat_screen.dart';

class BookingScreen extends StatefulWidget {
  final TutorModel tutor;
  BookingScreen({required this.tutor});

  @override
  _BookingScreenState createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _subjectController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  String get _selectedDateStr =>
      _selectedDate == null ? "Select Date" : "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2,'0')}-${_selectedDate!.day.toString().padLeft(2,'0')}";

  String get _selectedTimeStr =>
      _selectedTime == null ? "Select Time" : "${_selectedTime!.hour.toString().padLeft(2,'0')}:${_selectedTime!.minute.toString().padLeft(2,'0')}";

  void _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  void _confirmBooking() async {
    if (_subjectController.text.trim().isEmpty ||
        _selectedDate == null ||
        _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please complete all fields")),
      );
      return;
    }

    final booking = BookingModel(
      bookingId: "b_${Random().nextInt(999999)}",
      tutorId: widget.tutor.id,
      tutorName: widget.tutor.name,
      studentName: "Demo Student",
      subject: _subjectController.text.trim(),
      date: _selectedDateStr,
      time: _selectedTimeStr,
      price: widget.tutor.pricePerHour,
    );

    // Save persistently
    await LocalStorageService.saveBooking(booking);

    // Navigate to Chat
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(sessionId: booking.bookingId, tutorName: widget.tutor.name),
      ),
    );
  }

  @override
  void dispose() {
    _subjectController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Book ${widget.tutor.name}")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _subjectController, decoration: InputDecoration(labelText: "Subject (e.g. Math)")),
            SizedBox(height: 20),
            Row(children: [
              ElevatedButton(onPressed: _pickDate, child: Text(_selectedDateStr)),
              SizedBox(width: 12),
              ElevatedButton(onPressed: _pickTime, child: Text(_selectedTimeStr)),
            ]),
            Spacer(),
            ElevatedButton(onPressed: _confirmBooking, child: Text("Confirm Booking"))
          ],
        ),
      ),
    );
  }
}
