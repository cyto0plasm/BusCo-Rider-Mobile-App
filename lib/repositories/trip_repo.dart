import 'package:rider_app/models/passenger_model.dart';
import 'package:rider_app/models/trip_history_model.dart';
import 'package:rider_app/services/trip_service.dart.dart';

class TripRepository {
  const TripRepository(this._service);
  final TripService _service;

  Future<List<TripHistoryModel>> getTripHistory(
    PassengerModel passenger, {
    int limit = 20,
    int offset = 0,
  }) async {
    if (!passenger.hasLegacyLink) {
      throw const TripException('Account not linked — contact support');
    }
    return _service.getTripHistory(
      passenger.legacyUserId!,
      limit: limit,
      offset: offset,
    );
  }
}