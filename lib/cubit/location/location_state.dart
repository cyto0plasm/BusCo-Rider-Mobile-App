import 'package:rider_app/models/nearby_bus_model.dart';
import 'package:rider_app/services/location_service.dart';

class LocationState {
  final double? lat;
  final double? lng;
  final String? address;
  final bool loading;
  final LocationError? error;
  final List<NearbyBus> nearbyBuses;

  const LocationState({
    this.lat,
    this.lng,
    this.address,
    this.loading = false,
    this.error,
    this.nearbyBuses = const [],
  });

  LocationState copyWith({
    double? lat,
    double? lng,
    String? address,
    bool? loading,
    LocationError? error,
    bool clearError = false,
    List<NearbyBus>? nearbyBuses,
  }) {
    return LocationState(
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      address: address ?? this.address,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
      nearbyBuses: nearbyBuses ?? this.nearbyBuses,
    );
  }
}