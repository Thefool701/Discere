import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/booking_model.dart';
import '../models/user_model.dart';

class LocalStorageService {
  static const _bookingsKey = 'discere_bookings';
  static const _profileKey = 'discere_profile';

  // Bookings
  static Future<void> saveBooking(BookingModel b) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_bookingsKey) ?? [];
    raw.add(jsonEncode(_bookingToMap(b)));
    await prefs.setStringList(_bookingsKey, raw);
  }

  static Future<List<BookingModel>> loadBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_bookingsKey) ?? [];
    return raw.map((s) => BookingModel.fromMap(jsonDecode(s))).toList();
  }

  static Map<String, dynamic> _bookingToMap(BookingModel b) => {
    'bookingId': b.bookingId,
    'tutorId': b.tutorId,
    'tutorName': b.tutorName,
    'studentName': b.studentName,
    'subject': b.subject,
    'date': b.date,
    'time': b.time,
    'price': b.price,
    'status': b.status,
  };

  // Profile
  static Future<void> saveProfile(UserModel u) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode({
      'uid': u.uid,
      'name': u.name,
      'email': u.email,
      'role': u.role,
      'bio': u.bio,
      'photoUrl': u.photoUrl,
      'subject': u.subject,
    }));
  }

  static Future<UserModel?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_profileKey);
    if (s == null) return null;
    final m = jsonDecode(s) as Map<String, dynamic>;
    return UserModel.fromMap(m);
  }
}
