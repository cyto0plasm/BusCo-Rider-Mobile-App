import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

enum LocationError {
  serviceDisabled,
  permissionDenied,
  permissionPermanentlyDenied,
  timeout,
}

class LocationServiceException implements Exception {
  final LocationError type;
  const LocationServiceException(this.type);
}

class LocationService {
 Future<Position> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceException(LocationError.serviceDisabled);
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationServiceException(LocationError.permissionDenied);
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationServiceException(LocationError.permissionPermanentlyDenied);
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
    } on TimeoutException {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) return last;
      throw const LocationServiceException(LocationError.timeout);
    }
}

Stream<Position> getPositionStream() {
  return Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 50, // only emits after 50m movement — stops hammering the server
    ),
  );
}


  Future<String?> getAddressFromLatLng(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) return null;
      final place = placemarks.first;
      return [place.locality, place.street]
          .where((e) => e != null && e.isNotEmpty)
          .join(', ')
          .nullIfEmpty();
    } catch (_) {
      return null;
    }
  }
}

extension on String {
  String? nullIfEmpty() => isEmpty ? null : this;
}