import '../services/location_service.dart';

class LocationRepository {
  final LocationService service;

  LocationRepository(this.service);

  Future<LocationData> getCurrentLocation() async {
    final position = await service.getCurrentPosition();

    final address = await service.getAddressFromLatLng(
      position.latitude,
      position.longitude,
    );

    return LocationData(
      lat: position.latitude,
      lng: position.longitude,
      address: address,
    );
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