import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rider_app/models/passenger_model.dart';

class UserStorage {
  static const String _key = 'cached_user';

  // Save full user object to disk
static Future<void> save(PassengerModel user) async {
  final prefs = await SharedPreferences.getInstance();
  final json = jsonEncode(user.toJson());
if (kDebugMode) debugPrint('💾 Saving user: $json');
  await prefs.setString(_key, json);
}

  // Load user back — returns null if never saved or after logout
static Future<PassengerModel?> get() async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(_key);
  if (raw == null) return null;
  try {
    return PassengerModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
    if (kDebugMode) debugPrint(' UserStorage.fromJson error: $e');
    await prefs.remove(_key);
    return null;
  }
}

  // Wipe on logout
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}