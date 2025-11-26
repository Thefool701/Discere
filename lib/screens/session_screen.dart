import 'package:flutter/material.dart';
import 'package:discere_tutoring_app/services/booking_storage_service.dart';
import 'package:discere_tutoring_app/models/booking_model.dart';
import 'package:discere_tutoring_app/services/local_data_service.dart';
import 'package:discere_tutoring_app/screens/chat_conversation_screen.dart';
import 'package:discere_tutoring_app/models/tutor_model.dart';

class SessionsScreen extends StatefulWidget {
  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  List<BookingModel> _bookings = [];

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    final loaded = await BookingStorageService.loadBookings();
    setState(() => _bookings = loaded);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Booked Sessions")),

      body: _bookings.isEmpty
          ? Center(child: Text("No booking has been made yet"))
          : ListView.builder(
        itemCount: _bookings.length,
        itemBuilder: (_, i) {
          final b = _bookings[i];
          final tutor = LocalDataService.getTutorById(b.tutorId);

          return GestureDetector(
            onTap: () => _openOverlay(b, tutor),
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF7B61FF), Color(0xFFEB6FA3)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.tutorName,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          "${b.sessionCount} Session • ${b.subject}",
                          style: TextStyle(color: Colors.white70),
                        ),
                        SizedBox(height: 6),
                        Text(
                          "${b.date} • ${b.time}",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  CircleAvatar(
                    radius: 26,
                    backgroundImage: AssetImage(tutor.profilePictureUrl),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openOverlay(BookingModel b, TutorModel tutor) async {
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(b.tutorName),
        content: Text(
          "${b.sessionCount} Session\n${b.subject}\n${b.date} • ${b.time}",
        ),
        actions: [
          TextButton(
            child: Text("Message"),
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatConversationScreen(
                    tutorId: tutor.id,
                    tutorName: tutor.name,
                    tutorImage: tutor.profilePictureUrl,
                  ),
                ),
              );
            },
          ),
          TextButton(
            child: Text("Terminate"),
            onPressed: () async {
              await BookingStorageService.removeBooking(b.bookingId);
              Navigator.pop(context);
              _loadBookings();
            },
          ),
        ],
      ),
    );
  }
}
