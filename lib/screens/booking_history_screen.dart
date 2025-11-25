import 'package:flutter/material.dart';
import '../models/booking_model.dart';

class BookingHistoryScreen extends StatelessWidget {
  final List<BookingModel> bookings;

  BookingHistoryScreen({required this.bookings});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Booking History")),
      body: bookings.isEmpty
          ? Center(child: Text("No bookings yet"))
          : ListView.builder(
        itemCount: bookings.length,
        itemBuilder: (_, i) {
          final b = bookings[i];
          return Card(
            margin: EdgeInsets.all(10),
            child: ListTile(
              title: Text("${b.subject} with ${b.tutorName}"),
              subtitle: Text("${b.date} at ${b.time}"),
              trailing: Text(b.status),
            ),
          );
        },
      ),
    );
  }
}
