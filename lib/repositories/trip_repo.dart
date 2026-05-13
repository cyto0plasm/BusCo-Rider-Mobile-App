import 'package:rider_app/models/trip_history_model.dart';
import 'package:rider_app/models/active_trip_model.dart';
import 'package:rider_app/services/trip_service.dart';

export 'package:rider_app/services/trip_service.dart';

class TripRepository {
  const TripRepository(this._service);

  final TripService _service;

  Future<List<TripHistoryModel>> getTripHistory({
    int limit = 20,
    int offset = 0,
  }) async {
    final data = await _service.getTripHistory(
      limit: limit,
      offset: offset,
    );

    return data
        .map((e) => TripHistoryModel.fromJson(e))
        .toList();
  }

  Future<TripHistoryModel?> getTripById(int tripId) {
    return _service.getTripById(tripId);
  }

  Future<ActiveTripModel?> getActiveTrip() async {
    final data = await _service.getActiveTrip();
    if (data == null) return null;
    return ActiveTripModel.fromMap(data);
  }

  Future<ActiveTripModel?> getCachedActiveTrip() async {
    final data = await _service.getCachedActiveTrip();
    if (data == null) return null;
    return ActiveTripModel.fromMap(data);
  }

  Future<void> cacheActiveTrip(ActiveTripModel trip) {
    return _service.cacheActiveTrip(trip.toMap());
  }

  Future<void> clearCachedActiveTrip() {
    return _service.clearCachedActiveTrip();
  }

  Future<AlightResponse> alightPassenger({
  required int historyId,
  required double distanceKm,
  double? exitLat,
  double? exitLng,
}) {
  return _service.alightPassenger(
    historyId: historyId,
    distanceKm: distanceKm,
    exitLat: exitLat,
    exitLng: exitLng,
  );
}
}