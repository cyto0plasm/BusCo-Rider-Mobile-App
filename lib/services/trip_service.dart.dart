import 'package:flutter/material.dart';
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

  Future<List<TripHistoryModel>> getTripHistory(
    int legacyUserId, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final data = await _db
          .from('trips_history')
          .select('''
            *,
            trips!inner(
              bus_id,
              buses!trips_bus_id_fkey(
                number_bus,
                number_line
              )
            )
          ''')
          .eq('user_id', legacyUserId)
          .order('boarded_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (data as List).map((e) {
        final bus = e['trips']?['buses'];
        return TripHistoryModel.fromJson({
          ...e as Map<String, dynamic>,
          'number_bus':  bus?['number_bus'],
          'number_line': bus?['number_line'],
        });
      }).toList();
    } on PostgrestException catch (e) {
      throw TripException(e.message);
    }
  }
}