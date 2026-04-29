import 'package:rider_app/models/bus_model.dart';
import 'package:rider_app/services/bus_service.dart';

class BusRepository {
  const BusRepository(this._service);
  final BusService _service;

  Future<List<BusModel>> getAllBuses() => _service.getAllBuses();
  Future<BusModel?> getBusById(int busId) => _service.getBusById(busId);
  Future<void> updatePreferredBus(String profileId, int busId) =>
      _service.updatePreferredBus(profileId, busId);
}