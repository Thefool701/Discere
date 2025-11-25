// lib/screens/book_session_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/tutor_model.dart';
import '../models/booking_model.dart';
import '../services/local_storage_service.dart';

class BookSessionScreen extends StatefulWidget {
  final TutorModel tutor;
  const BookSessionScreen({required this.tutor});

  @override
  State<BookSessionScreen> createState() => _BookSessionScreenState();
}

class _BookSessionScreenState extends State<BookSessionScreen> {
  String? _selectedSubject;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _paymentSelected = false;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(context: context, initialDate: now, firstDate: now, lastDate: DateTime(now.year + 1));
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _confirmAndPay() async {
    if (_selectedSubject == null || _selectedDate == null || _selectedTime == null || !_paymentSelected) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please complete all fields and choose payment')));
      return;
    }

    final booking = BookingModel(
      bookingId: 'b_${Random().nextInt(999999)}',
      tutorId: widget.tutor.id,
      tutorName: widget.tutor.name,
      studentName: 'Demo Student',
      subject: _selectedSubject!,
      date: '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2,'0')}-${_selectedDate!.day.toString().padLeft(2,'0')}',
      time: '${_selectedTime!.hour.toString().padLeft(2,'0')}:${_selectedTime!.minute.toString().padLeft(2,'0')}',
      price: widget.tutor.pricePerHour,
      status: 'pending',
    );

    // Save booking (demo)
    await LocalStorageService.saveBooking(booking);

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Booking created (demo)')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final subjects = widget.tutor.subjects.isNotEmpty ? widget.tutor.subjects : ['General'];

    return Scaffold(
      appBar: AppBar(title: Text('Book Session'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Tutor header
            Row(
              children: [
                CircleAvatar(radius: 36, backgroundImage: AssetImage(widget.tutor.profilePictureUrl), backgroundColor: Colors.grey[200]),
                SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(widget.tutor.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Subjects: ${subjects.join(', ')}'),
                    SizedBox(height: 6),
                    Text('Price: ₱${widget.tutor.pricePerHour.toStringAsFixed(0)}/hr', style: TextStyle(fontWeight: FontWeight.w600)),
                  ]),
                ),
              ],
            ),

            SizedBox(height: 18),

            // Session details: subject (dropdown), date, time
            Align(alignment: Alignment.centerLeft, child: Text('Session Details', style: TextStyle(fontWeight: FontWeight.bold))),

            SizedBox(height: 8),

            // Subject dropdown (student can pick which subject to book)
            DropdownButtonFormField<String>(
              initialValue: _selectedSubject,
              items: subjects.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() => _selectedSubject = v),
              decoration: InputDecoration(labelText: 'Subject', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
            ),

            SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(onPressed: _pickDate, child: Text(_selectedDate == null ? 'Select Date' : '${_selectedDate!.month}/${_selectedDate!.day}/${_selectedDate!.year}')),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(onPressed: _pickTime, child: Text(_selectedTime == null ? 'Select Time' : '${_selectedTime!.format(context)}')),
                ),
              ],
            ),

            SizedBox(height: 16),

            // Payment selection (simple toggle)
            ListTile(
              title: Text('Payment'),
              subtitle: Text(_paymentSelected ? 'Card ending •••• 4242' : 'Select payment method'),
              trailing: ElevatedButton(
                onPressed: () => setState(() => _paymentSelected = !_paymentSelected),
                child: Text(_paymentSelected ? 'Change' : 'Choose'),
              ),
            ),

            Spacer(),

            ElevatedButton(
              onPressed: _confirmAndPay,
              style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: Text('Confirm & Pay', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
