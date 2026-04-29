class LocationState {
  final double? lat;
  final double? lng;
  final String? address;
  final bool loading;
  final String? error;

  const LocationState({
    this.lat,
    this.lng,
    this.address,
    this.loading = false,
    this.error,
  });

  LocationState copyWith({
    double? lat,
    double? lng,
    String? address,
    bool? loading,
    String? error,
  }) {
    return LocationState(
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      address: address ?? this.address,
      loading: loading ?? this.loading,
      error: error,
    );
  }
}