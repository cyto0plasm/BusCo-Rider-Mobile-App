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
  });

  factory ActiveTripModel.fromMap(Map<String, dynamic> j) {
  return ActiveTripModel(
    historyId: (j['history_id'] as num).toInt(),
    tripId: (j['trip_id'] as num).toInt(),

    routeName: j['route_name'],
    busNumber: j['bus_number'],        // ✅ was 'number_bus'
    lineNumber: j['line_number'],      // ✅ was 'number_line'

    driverName: j['driver_name'],
    startPoint: j['start_point'],
    currentStop: j['current_stop'],
    nextStop: j['next_stop'],
    endPoint: j['end_point'],

    boardedAt: j['boarded_at'] != null
        ? DateTime.tryParse(j['boarded_at'].toString())
        : null,

    fare: ((j['fare_charged'] ?? 0) as num).toDouble(),
    balanceAfter: ((j['balance_after'] ?? 0) as num).toDouble(),

    distanceKm: (j['distance_km'] as num?)?.toDouble(),
    progress: (j['progress'] as num?)?.toDouble(),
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
  };
}
}