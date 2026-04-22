import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rider_app/models/user_model.dart';

class UserStorage {
  static const String _key = 'cached_user';

  // Save full user object to disk
  static Future<void> save(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(user.toJson()));
  }

  // Load user back — returns null if never saved or after logout
  static Future<UserModel?> get() async {
    final prefs = await SharedPreferences.getInstance();
    final raw   = prefs.getString(_key);
    if (raw == null) return null;
    return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  // Wipe on logout
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}