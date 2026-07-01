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
  debugPrint('🗂️ TRIP HISTORY MAP => $map');
debugPrint('🗂️ TRIPS LIST => ${map['trips']}');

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

    debugPrint(
  '👤 USER = ${_db.auth.currentUser?.id}',
);

    final res = await _db.rpc('get_my_active_trip');

    debugPrint('=================================');
debugPrint('👤 USER = ${_db.auth.currentUser?.id}');
debugPrint('🧾 TYPE = ${res.runtimeType}');
debugPrint('🧾 RAW = $res');
debugPrint('=================================');
    

   debugPrint('🧾 RAW = $res');

if (res == null) {
  debugPrint('❌ RPC returned NULL');
  return null;
}

debugPrint('🧾 KEYS = ${(res as Map).keys.toList()}');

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
  double? exitLat,
  double? exitLng,
}) async {
  try {
    final res = await _db.rpc(
      'confirm_passenger_exit',
      params: {
        'p_history_id': historyId,
        'p_exit_lat': exitLat,
        'p_exit_lng': exitLng,
      },
    );

    final map = res is List
        ? Map<String, dynamic>.from(res.first as Map)
        : Map<String, dynamic>.from(res as Map);

    return AlightResponse.fromJson(map);
  } on PostgrestException catch (e) {
    throw TripException(e.message);
  } catch (e) {
    rethrow;
  }
}
}

class AlightResponse {
  final bool success;
  final String? message;
  final double? farePaid;

  const AlightResponse({
    required this.success,
    this.message,
    this.farePaid,
  });

  factory AlightResponse.fromJson(Map<String, dynamic> json) {
    return AlightResponse(
      success: json['success'] ?? false,
      message: json['error'] ?? json['message'],
      farePaid: (json['fare_paid'] as num?)?.toDouble(),
    );
  }
}