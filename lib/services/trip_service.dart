import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rider_app/models/trip_history_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TripException implements Exception {
  final String message;
  const TripException(this.message);

  @override
  String toString() => message;
}

class TripService {
  final SupabaseClient _db = Supabase.instance.client;

  static const String _cachedActiveTripKey = 'cached_active_trip';

  Future<List<Map<String, dynamic>>> getTripHistory({
  int limit = 20,
  int offset = 0,
}) async {
  final res = await _db.rpc(
    'get_passenger_trip_history',
    params: {
      'p_limit': limit,
      'p_offset': offset,
    },
  );

  final map = Map<String, dynamic>.from(res as Map);

  if (map['success'] != true) {
    throw TripException(map['message'] ?? 'Unknown error');
  }

  final trips = map['trips'] as List? ?? [];

  return trips
      .map((e) => Map<String, dynamic>.from(e))
      .toList();
}

Future<Map<String, dynamic>?> getActiveTrip() async {
  try {
    final session = _db.auth.currentSession;
    if (session == null) {
      debugPrint('🔴 No session yet');
      return null;
    }

    await _db.auth.refreshSession();

    final res = await _db.rpc('get_my_active_trip');

    debugPrint('🧾 RAW ACTIVE TRIP => $res'); // ADD THIS

    if (res == null) return null;

    return Map<String, dynamic>.from(res as Map);
  } catch (e) {
    debugPrint('❌ ERROR => $e');
    rethrow;
  }
}
  Future<void> cacheActiveTrip(Map<String, dynamic> trip) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cachedActiveTripKey, jsonEncode(trip));
  }

  Future<Map<String, dynamic>?> getCachedActiveTrip() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cachedActiveTripKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic>
          ? decoded
          : Map<String, dynamic>.from(decoded as Map);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearCachedActiveTrip() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cachedActiveTripKey);
  }
Future<TripHistoryModel?> getTripById(int tripId) async {
  try {
    final userId = _db.auth.currentUser?.id;
    if (userId == null) return null;

    final data = await _db
        .from('vw_trip_history')
        .select()
        .eq('trip_id', tripId)
        .eq('profile_id', userId)
        .order('boarded_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (data == null) return null;
    return TripHistoryModel.fromJson(Map<String, dynamic>.from(data));
  } on PostgrestException catch (e) {
    throw TripException(e.message);
  }
}

Future<AlightResponse> alightPassenger({
  required int historyId,
  required double distanceKm,
  double? exitLat,
  double? exitLng,
}) async {
  try {
    final res = await _db.rpc(
      'confirm_passenger_exit',
      params: {
        'p_history_id': historyId,
        'p_distance_km': distanceKm,
        'p_exit_lat': exitLat,
        'p_exit_lng': exitLng,
      },
    );

    debugPrint('🛬 ALIGHT RAW => $res'); // ADD THIS

    final map = res is List
        ? Map<String, dynamic>.from(res.first as Map)
        : Map<String, dynamic>.from(res as Map);

    debugPrint('🛬 ALIGHT MAP => $map'); // ADD THIS

    return AlightResponse.fromJson(map);
  } on PostgrestException catch (e) {
    debugPrint('🛬 ALIGHT POSTGREST ERROR => ${e.message}'); // ADD THIS
    throw TripException(e.message);
  } catch (e) {
    debugPrint('🛬 ALIGHT UNKNOWN ERROR => $e'); // ADD THIS
    rethrow;
  }
}
}

class AlightResponse {
  final bool success;
  final String message;
  final double? fare;
  final double? balance;

  const AlightResponse({
    required this.success,
    required this.message,
    this.fare,
    this.balance,
  });

  factory AlightResponse.fromJson(Map<String, dynamic> json) {
    return AlightResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      fare: (json['fare'] as num?)?.toDouble(),
      balance: (json['balance'] as num?)?.toDouble(),
    );
  }
}