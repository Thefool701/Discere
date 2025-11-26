import 'dart:math';
import 'package:flutter/material.dart';
import 'package:discere_tutoring_app/models/tutor_model.dart';
import 'package:discere_tutoring_app/models/booking_model.dart';
import 'package:discere_tutoring_app/services/booking_storage_service.dart';
import 'main_navigation.dart';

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
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked =
        await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _confirmAndPay() async {
    if (_selectedSubject == null ||
        _selectedDate == null ||
        _selectedTime == null ||
        !_paymentSelected) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Please complete all fields and choose payment')));
      return;
    }

    final booking = BookingModel(
      bookingId: 'b_${Random().nextInt(999999)}',
      tutorId: widget.tutor.id,
      tutorName: widget.tutor.name,
      studentName: 'Demo Student',
      subject: _selectedSubject!,
      date:
          '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}',
      time:
          '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}',
      price: widget.tutor.pricePerHour,
      sessionCount: 1,
      status: 'confirmed',
    );

    await BookingStorageService.addBooking(booking);

    // Return to home navigation
    Navigator.pop(context); // close BookSessionScreen

    // Tell MainNavigation to switch to Sessions tab
    MainNavigation.instance?.goToSessionsTab();
  }

  @override
  Widget build(BuildContext context) {
    final subjects =
        widget.tutor.subjects.isNotEmpty ? widget.tutor.subjects : ['General'];

    return Scaffold(
      appBar: AppBar(title: Text('Book Session'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 140,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: DecorationImage(
                  image: AssetImage(widget.tutor.profilePictureUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(height: 18),
            Row(
              children: [
                CircleAvatar(
                    radius: 36,
                    backgroundImage:
                        AssetImage(widget.tutor.profilePictureUrl)),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.tutor.name,
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text('Subjects: ${subjects.join(', ')}'),
                      SizedBox(height: 6),
                      Text(
                        'Price: ₱${widget.tutor.pricePerHour.toStringAsFixed(0)}/hr',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                )
              ],
            ),
            SizedBox(height: 22),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Session Details',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _selectedSubject,
              items: subjects
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedSubject = v),
              decoration: InputDecoration(
                labelText: 'Subject',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _pickDate,
                    child: Text(
                      _selectedDate == null
                          ? 'Select Date'
                          : '${_selectedDate!.month}/${_selectedDate!.day}/${_selectedDate!.year}',
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _pickTime,
                    child: Text(
                      _selectedTime == null
                          ? 'Select Time'
                          : _selectedTime!.format(context),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            ListTile(
              title: Text('Payment'),
              subtitle: Text(_paymentSelected
                  ? 'Card ending •••• 4242'
                  : 'Select payment method'),
              trailing: ElevatedButton(
                onPressed: () =>
                    setState(() => _paymentSelected = !_paymentSelected),
                child: Text(_paymentSelected ? 'Change' : 'Choose'),
              ),
            ),
            Spacer(),
            ElevatedButton(
              onPressed: _confirmAndPay,
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('Confirm & Pay', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
