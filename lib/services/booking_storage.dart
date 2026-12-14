import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/booking.dart';
import '../data/dummy_bookings.dart';

class BookingStorage {
  static const _key = 'studynook_bookings_v1';
  static final _prefs = SharedPreferencesAsync();

  static Future<List<Booking>> load() async {
    final raw = await _prefs.getString(_key);

    if (raw == null) {
      return [...dummyBookings];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;

    return decoded
        .map((item) => Booking.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> save(List<Booking> bookings) async {
    await _prefs.setString(
      _key,
      jsonEncode(bookings.map((b) => b.toJson()).toList()),
    );
  }
}
