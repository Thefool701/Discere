// lib/services/local_storage_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:discere_tutoring_app/models/booking_model.dart';
import 'package:discere_tutoring_app/models/user_model.dart';

class LocalStorageService {
  static const _bookingsKey = 'discere_bookings';
  static const _profileKey = 'discere_profile';

  // Bookings
  static Future<void> saveBooking(BookingModel b) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_bookingsKey) ?? [];
    raw.add(jsonEncode(b.toMap()));
    await prefs.setStringList(_bookingsKey, raw);
  }

  static Future<List<BookingModel>> loadBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_bookingsKey) ?? [];
    return raw.map((s) {
      final m = jsonDecode(s) as Map<String, dynamic>;
      return BookingModel.fromMap(m);
    }).toList();
  }

  static Future<void> clearBookings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_bookingsKey);
  }

  // Profile
  static Future<void> saveProfile(UserModel u) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(u.toMap()));
  }

  static Future<UserModel?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_profileKey);
    if (s == null) return null;
    final m = jsonDecode(s) as Map<String, dynamic>;
    return UserModel.fromMap(m);
  }
}