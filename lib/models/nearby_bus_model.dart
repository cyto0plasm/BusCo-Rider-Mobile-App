class NearbyBus {
  final int busId;
  final String numberBus;
  final int? routeId;
  final String? numberLine;
  final String status;
  final double gpsLat;
  final double gpsLng;
  final DateTime? gpsUpdatedAt;
  final double distanceMeters;

  const NearbyBus({
    required this.busId,
    required this.numberBus,
    required this.routeId,
    required this.numberLine,
    required this.status,
    required this.gpsLat,
    required this.gpsLng,
    required this.distanceMeters,
    this.gpsUpdatedAt,
  });

  factory NearbyBus.fromRpc(Map<String, dynamic> j) => NearbyBus(
    busId:          j['bus_id'] as int,
    numberBus:      j['number_bus'].toString(),
    routeId:        j['route_id'] as int?,
    numberLine:     j['number_line']?.toString(),
    status:         j['status'].toString(),
    gpsLat:         (j['gps_lat'] as num).toDouble(),
    gpsLng:         (j['gps_lng'] as num).toDouble(),
    distanceMeters: (j['distance_meters'] as num).toDouble(),
    gpsUpdatedAt:   j['gps_updated_at'] != null
                      ? DateTime.parse(j['gps_updated_at'].toString())
                      : null,
  );

  String get lineLabel =>
      (numberLine != null && numberLine!.trim().isNotEmpty) ? numberLine! : 'No line';

  bool get isRideable => !isStale;

  String get distanceLabel => distanceMeters >= 1000
      ? '${(distanceMeters / 1000).toStringAsFixed(1)} km'
      : '${distanceMeters.toInt()} m';

  bool get isStale => gpsUpdatedAt == null ||
      DateTime.now().toUtc().difference(gpsUpdatedAt!).inMinutes > 5;
}