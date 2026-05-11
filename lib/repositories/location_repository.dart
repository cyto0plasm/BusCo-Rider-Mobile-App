import 'package:rider_app/models/bus_stop_model.dart';
import 'package:rider_app/services/bus_service.dart';

import '../services/location_service.dart';

class LocationRepository {
  final LocationService service;
  final BusService busService;

  LocationRepository(this.service, this.busService);

  Future<LocationData> getCurrentLocation() async {
    final pos = await service.getCurrentPosition();

    final address = await service.getAddressFromLatLng(
      pos.latitude,
      pos.longitude,
    );

    return LocationData(
      lat: pos.latitude,
      lng: pos.longitude,
      address: address,
    );
  }

    Future<List<BusStop>> getNearbyStops(double lat, double lng) async {

    final data = await busService.getNearbyStations(lat, lng);

    return data.map((json) => BusStop.fromRpc(json)).toList();

  }


}

class LocationData {
  final double lat;
  final double lng;
  final String address;

  LocationData({
    required this.lat,
    required this.lng,
    required this.address,
  });
}