class ActiveTripModel {
  final int historyId;
  final int tripId;

  final String? routeName;
  final String? busNumber;
  final String? lineNumber;

  final String? driverName;

  final String? startPoint;
  final String? currentStop;
  final String? nextStop;
  final String? endPoint;

  final DateTime? boardedAt;

  final double fare;
  final double balanceAfter;

  final double? distanceKm;
  final double? progress;

  final double? busGpsLat;
  final double? busGpsLng;
  final DateTime? busGpsUpdatedAt;

  final List<RouteStopModel> stops;


  const ActiveTripModel({
    required this.historyId,
    required this.tripId,
    this.routeName,
    this.busNumber,
    this.lineNumber,
    this.driverName,
    this.startPoint,
    this.currentStop,
    this.nextStop,
    this.endPoint,
    this.boardedAt,
    required this.fare,
    required this.balanceAfter,
    this.distanceKm,
    this.progress,
    this.busGpsLat,
    this.busGpsLng,
    this.busGpsUpdatedAt,
      this.stops = const [],

  });

  bool get hasBusLocation => busGpsLat != null && busGpsLng != null;

 factory ActiveTripModel.fromMap(Map<String, dynamic> j) {
  return ActiveTripModel(
    historyId: (j['history_id'] as num).toInt(),
    tripId: (j['trip_id'] as num).toInt(),

    routeName: j['route_name'],
    busNumber: j['bus_number'],
    lineNumber: j['number_line'],   // ← was 'line_number'

    driverName: j['driver_name'],
    startPoint: j['start_point'],
    currentStop: j['current_stop'],
    nextStop: j['next_stop'],
    endPoint: j['end_point'],

    boardedAt: j['boarded_at'] != null
        ? DateTime.tryParse(j['boarded_at'].toString())
        : null,

    fare: ((j['fare_charged'] ?? j['fare'] ?? 0) as num).toDouble(), // ← fallback
    balanceAfter: ((j['balance_after'] ?? 0) as num).toDouble(),

    distanceKm: (j['distance_km'] as num?)?.toDouble(),
    progress: (j['progress'] as num?)?.toDouble(),

    busGpsLat: j['gps_lat'] != null
        ? double.tryParse(j['gps_lat'].toString())
        : null,
    busGpsLng: j['gps_lng'] != null
        ? double.tryParse(j['gps_lng'].toString())
        : null,
    busGpsUpdatedAt: j['gps_updated_at'] != null
        ? DateTime.tryParse(j['gps_updated_at'].toString())
        : null,

    stops: (j['stops'] as List? ?? [])
    .map((e) => RouteStopModel.fromMap(Map<String, dynamic>.from(e as Map)))
    .toList(),
  );
}
 Map<String, dynamic> toMap() {
  return {
    'history_id': historyId,
    'trip_id': tripId,
    'route_name': routeName,
    'number_bus': busNumber,
    'number_line': lineNumber,
    'driver_name': driverName,
    'start_point': startPoint,
    'current_stop': currentStop,
    'next_stop': nextStop,
    'end_point': endPoint,
    'boarded_at': boardedAt?.toIso8601String(),
    'fare_charged': fare,
    'balance_after': balanceAfter,
    'distance_km': distanceKm,
    'progress': progress,
    'gps_lat': busGpsLat,
    'gps_lng': busGpsLng,
    'gps_updated_at': busGpsUpdatedAt?.toIso8601String(),
    'stops': stops.map((e) => {
  'stop_order': e.stopOrder,
  'station_id': e.stationId,
  'name': e.name,
  'lat': e.lat,
  'lng': e.lng,
  'status': e.status,
  'passed_at': e.passedAt?.toIso8601String(),
}).toList(),
  };
}
}

class RouteStopModel {
  final int stopOrder;
  final int stationId;
  final String name;
  final double? lat;
  final double? lng;
  final String status; // PASSED | CURRENT | UPCOMING
  final DateTime? passedAt;

  const RouteStopModel({
    required this.stopOrder,
    required this.stationId,
    required this.name,
    this.lat,
    this.lng,
    required this.status,
    this.passedAt,
  });

  bool get hasLocation => lat != null && lng != null;

  factory RouteStopModel.fromMap(Map<String, dynamic> j) {
    return RouteStopModel(
      stopOrder: (j['stop_order'] as num).toInt(),
      stationId: (j['station_id'] as num).toInt(),
      name: j['name'] as String,
      lat: j['lat'] != null ? double.tryParse(j['lat'].toString()) : null,
      lng: j['lng'] != null ? double.tryParse(j['lng'].toString()) : null,
      status: j['status'] as String? ?? 'UPCOMING',
      passedAt: j['passed_at'] != null
          ? DateTime.tryParse(j['passed_at'].toString())
          : null,
    );
  }
}