import 'package:rider_app/models/bus_model.dart';
import 'package:rider_app/models/nearby_bus_model.dart';
import 'package:rider_app/models/route_preview_model.dart';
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
        .select('bus_id, number_bus, status, routes(number_line)')
        .order('bus_id');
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

 Future<BusModel?> getPreferredBus() async {
  try {
    final data = await _db
        .from('profiles')
        .select('id_bus_preferred, buses!fk_profiles_preferred_bus(bus_id, number_bus, routes(number_line))')
        .eq('id', _db.auth.currentUser!.id)
        .maybeSingle();
    if (data == null || data['id_bus_preferred'] == null) return null;
    final busData = data['buses'];
    if (busData == null) return null;
    return BusModel.fromJson(busData as Map<String, dynamic>);
  } on PostgrestException catch (e) {
    throw BusException(e.message);
  }
}
  Future<List<BusModel>> getRiddenBuses() async {
    try {
      final data = await _db.rpc('get_ridden_buses');
      return (data as List)
          .map((e) => BusModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw BusException(e.message);
    }
  }

  Future<void> setPreferredBus(int busId) async {
    try {
      final res = await _db.rpc('set_preferred_bus', params: {'p_bus_id': busId});
      if (res['success'] == false) {
        throw BusException(res['message'] as String);
      }
    } on PostgrestException catch (e) {
      throw BusException(e.message);
    }
  }

  Future<List<Map<String, dynamic>>> getNearbyStations(double lat, double lng) async {
    try {
      final List<dynamic> response = await _db.rpc(
        'get_nearby_stations',
        params: {'user_lat': lat, 'user_lng': lng},
      );
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Supabase RPC Error: $e');
    }
  }

 Future<List<NearbyBus>> getNearbyBuses(
  double lat,
  double lng, {
  double radiusMeters = 2000,
  int maxAgeSeconds = 300,
}) async {
  try {
    final List<dynamic> response = await _db.rpc(
      'get_nearby_buses',
      params: {
        'user_lat': lat,
        'user_lng': lng,
        'radius_meters': radiusMeters,
        'max_age_seconds': maxAgeSeconds,
      },
    );
    return response.map((e) => NearbyBus.fromRpc(e as Map<String, dynamic>)).toList();
  } on PostgrestException catch (e) {
    throw BusException(e.message);
  }
}
Future<List<RoutePreviewStop>> getRouteStops(int routeId) async {
  try {
    final res = await _db.rpc('get_route_stops', params: {'p_route_id': routeId});
    if (res == null || res['success'] == false) return [];
    final stops = res['stops'] as List? ?? [];
    return stops
        .map((e) => RoutePreviewStop.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  } on PostgrestException catch (e) {
    throw BusException(e.message);
  }
}
}