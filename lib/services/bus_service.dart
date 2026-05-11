import 'package:rider_app/models/bus_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BusException implements Exception {
  final String message;
  const BusException(this.message);
  @override
  String toString() => message;
}

class BusService {
  final SupabaseClient _db = Supabase.instance.client;

  Future<List<BusModel>> getAllBuses() async {
    try {
      final data = await _db
          .from('buses')
          .select('bus_id, number_bus, number_line, status')
          .order('number_line');
      return (data as List)
          .map((e) => BusModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw BusException(e.message);
    }
  }

  Future<BusModel?> getBusById(int busId) async {
    try {
      final data = await _db
          .from('buses')
          .select()
          .eq('bus_id', busId)
          .maybeSingle();
      if (data == null) return null;
      return BusModel.fromJson(data);
    } on PostgrestException catch (e) {
      throw BusException(e.message);
    }
  }

  Future<void> updatePreferredBus(String profileId, int busId) async {
    try {
      final legacyId = await _db
          .from('users')
          .select('user_id')
          .eq('profile_id', profileId)
          .single();
      await _db
          .from('users')
          .update({'id_bus_preferred': busId})
          .eq('user_id', legacyId['user_id'] as int);
    } on PostgrestException catch (e) {
      throw BusException(e.message);
    }
  }
  Future<List<Map<String, dynamic>>> getNearbyStations(double lat, double lng) async {
    try {
      final List<dynamic> response = await _db.rpc(
        'get_nearby_stations', // This must match the name in Supabase SQL editor
        params: {
          'user_lat': lat,
          'user_lng': lng,
        },
      );
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Supabase RPC Error: $e');
    }
  }
}