class BusModel {
  final int busId;
  final String numberBus;
  final String numberLine;
  final String status;
  final double? gpsLat;
  final double? gpsLng;
  final int? currentTripId;
  final int countTodayTrips;

  const BusModel({
    required this.busId,
    required this.numberBus,
    required this.numberLine,
    required this.status,
    this.gpsLat,
    this.gpsLng,
    this.currentTripId,
    this.countTodayTrips = 0,
  });

  factory BusModel.fromJson(Map<String, dynamic> j) {
    String? numberLine;
    final routes = j['routes'];
    if (routes is Map<String, dynamic>) {
      numberLine = routes['number_line']?.toString();
    } else if (routes is List && routes.isNotEmpty) {
      numberLine = (routes.first as Map<String, dynamic>)['number_line']?.toString();
    } else {
      numberLine = j['number_line']?.toString();
    }

    return BusModel(
      busId:           j['bus_id'] as int,
      numberBus:       j['number_bus'].toString(),
      numberLine:      numberLine ?? '',
      status:          j['status']?.toString() ?? '',
      gpsLat:          j['gps_lat'] != null ? double.tryParse(j['gps_lat'].toString()) : null,
      gpsLng:          j['gps_lng'] != null ? double.tryParse(j['gps_lng'].toString()) : null,
      currentTripId:   j['current_trip_id'] as int?,
      countTodayTrips: (j['count_today_trips'] as int?) ?? 0,
    );
  }
  bool get isActive => status == 'ACTIVE';
}