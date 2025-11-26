import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/booking_model.dart';

class BookingStorageService {
  static const String key = "saved_bookings";

  static Future<List<BookingModel>> loadBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.map((map) => BookingModel.fromMap(Map<String, dynamic>.from(map))).toList();
    } catch (e) {
      await prefs.remove(key);
      return [];
    }
  }

  static Future<void> addBooking(BookingModel booking) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await loadBookings();
    list.add(booking);
    final encoded = jsonEncode(list.map((b) => b.toMap()).toList());
    await prefs.setString(key, encoded);
  }

  static Future<void> removeBooking(String bookingId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await loadBookings();
    list.removeWhere((b) => b.bookingId == bookingId);
    await prefs.setString(key, jsonEncode(list.map((b) => b.toMap()).toList()));
  }
}
