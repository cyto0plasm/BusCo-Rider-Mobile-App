class RoutePreviewStop {
  final int stopOrder;
  final int stationId;
  final String name;
  final double? lat;
  final double? lng;
  final int? estimatedMinutes;

  const RoutePreviewStop({
    required this.stopOrder,
    required this.stationId,
    required this.name,
    this.lat,
    this.lng,
    this.estimatedMinutes,
  });

  bool get hasLocation => lat != null && lng != null;

  factory RoutePreviewStop.fromMap(Map<String, dynamic> j) {
    return RoutePreviewStop(
      stopOrder: (j['stop_order'] as num).toInt(),
      stationId: (j['station_id'] as num).toInt(),
      name: j['name'] as String,
      lat: j['lat'] != null ? double.tryParse(j['lat'].toString()) : null,
      lng: j['lng'] != null ? double.tryParse(j['lng'].toString()) : null,
      estimatedMinutes: (j['estimated_minutes'] as num?)?.toInt(),
    );
  }
}