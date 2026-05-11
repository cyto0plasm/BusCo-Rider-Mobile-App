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

      final list = data as List<dynamic>;

      return list.map((e) {
        final map = e as Map<String, dynamic>;
        final bus = map['trips']?['buses'];

        return TripHistoryModel.fromJson({
          ...map,
          'number_bus': bus?['number_bus'],
          'number_line': bus?['number_line'],
        });
      }).toList();
    } on PostgrestException catch (e) {
      throw TripException(e.message);
    }
  }

  Future<TripHistoryModel> getTripById(int tripId) async {
  try {
    final data = await _db
        .from('trips_history')
        .select()
        .eq('trip_id', tripId)
        .limit(1);

    if (data.isEmpty) {
      throw TripException('Trip not found');
    }

    return TripHistoryModel.fromJson(
      Map<String, dynamic>.from(data.first),
    );
  } on PostgrestException catch (e) {
    throw TripException(e.message);
  }
}
}