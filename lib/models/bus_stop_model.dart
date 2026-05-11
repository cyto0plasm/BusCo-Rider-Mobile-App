class BusStop {
  final String name;
  final String distanceLabel;
  final List<IncomingBus> buses;

  const BusStop({
    required this.name,
    required this.distanceLabel,
    this.buses = const [],
  });

  // ADD THIS FACTORY CONSTRUCTOR:
  factory BusStop.fromRpc(Map<String, dynamic> json) {
    // Extract distance (handle as num then toDouble for safety)
    final double dist = (json['dist_meters'] as num? ?? 0).toDouble();
    
    // Extract the active lines (string array from our SQL)
    final List<dynamic> lines = json['active_lines'] ?? [];

    return BusStop(
      name: json['name'] ?? 'Unknown',
      distanceLabel: dist > 1000 
          ? '${(dist / 1000).toStringAsFixed(1)} km' 
          : '${dist.toInt()} m',
      buses: lines.map((line) => IncomingBus(
        lineNumber: line.toString(),
        etaMinutes: 0, // Placeholder
      )).toList(),
    );
  }
}
class IncomingBus {
  final String lineNumber;
  final int etaMinutes; // 0 = arriving now

  const IncomingBus({required this.lineNumber, required this.etaMinutes});
}
