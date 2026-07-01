import 'package:flutter/material.dart';
import 'package:rider_app/models/nearby_bus_model.dart';
import 'package:rider_app/repositories/bus_repo.dart';
import 'package:rider_app/services/location_service.dart';

class LocationRepository {
  const LocationRepository(this._locationService, this._busRepository);

  final LocationService _locationService;
  final BusRepository _busRepository;

  Future<LocationData> getCurrentLocation() async {
    final pos = await _locationService.getCurrentPosition();
    return LocationData(lat: pos.latitude, lng: pos.longitude);
  }

  Stream<LocationData> getLocationStream() {
  return _locationService
      .getPositionStream()
      .map((pos) => LocationData(lat: pos.latitude, lng: pos.longitude));
}

Future<List<NearbyBus>> refreshNearbyBuses(double lat, double lng) async {
  return _busRepository.getNearbyBuses(lat, lng).catchError((e) {
    debugPrint('refreshNearbyBuses failed: $e');
    return <NearbyBus>[];
  });
}

 Future<(String?, List<NearbyBus>)> getLocationDetails(double lat, double lng) async {
  final results = await Future.wait([
    _locationService.getAddressFromLatLng(lat, lng).catchError((_) => null),
    _busRepository.getNearbyBuses(lat, lng).catchError((e, st) {
      debugPrint('getNearbyBuses failed: $e');
      return <NearbyBus>[];
    }),
  ]);
  return (results[0] as String?, results[1] as List<NearbyBus>);
}
}

class LocationData {
  final double lat;
  final double lng;

  const LocationData({required this.lat, required this.lng});
}