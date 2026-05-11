
import 'package:rider_app/models/bus_stop_model.dart';

class LocationState {
  final double? lat;
  final double? lng;
  final String? address;
  final bool loading;
  final String? error;
  final List<BusStop> nearbyStops;

  const LocationState({
    this.lat,
    this.lng,
    this.address,
    this.loading = false,
    this.error,
    this.nearbyStops = const [],
  });

  LocationState copyWith({
    double? lat,
    double? lng,
    String? address,
    bool? loading,
    String? error,
      List<BusStop>? nearbyStops,
  }) {
    return LocationState(
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      address: address ?? this.address,
      loading: loading ?? this.loading,
      error: error,
      nearbyStops: nearbyStops ?? this.nearbyStops,
    );
  }
}