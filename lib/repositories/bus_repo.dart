import 'package:rider_app/models/bus_model.dart';
import 'package:rider_app/services/bus_service.dart';

class BusRepository {
  const BusRepository(this._service);
  final BusService _service;

  Future<List<BusModel>> getAllBuses() => _service.getAllBuses();
  Future<BusModel?> getBusById(int busId) => _service.getBusById(busId);
  Future<BusModel?> getPreferredBus() => _service.getPreferredBus();
  Future<List<BusModel>> getRiddenBuses() => _service.getRiddenBuses();
  Future<void> setPreferredBus(int busId) => _service.setPreferredBus(busId);
}