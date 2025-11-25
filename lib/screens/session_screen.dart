// lib/screens/session_screen.dart
import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../services/local_storage_service.dart';
import 'chat_screen.dart';

class SessionScreen extends StatefulWidget {
  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  List<BookingModel> _bookings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final b = await LocalStorageService.loadBookings();
    setState(() {
      _bookings = b;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return Center(child: CircularProgressIndicator());
    if (_bookings.isEmpty) return Center(child: Text('No bookings yet'));

    return ListView.builder(
      itemCount: _bookings.length,
      itemBuilder: (_, i) {
        final bk = _bookings[i];
        return Card(
          margin: EdgeInsets.all(8),
          child: ListTile(
            title: Text('${bk.subject} with ${bk.tutorName}'),
            subtitle: Text('${bk.date} • ${bk.time}'),
            trailing: Text(bk.status),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(sessionId: bk.bookingId, tutorName: bk.tutorName)));
            },
          ),
        );
      },
    );
  }
}
