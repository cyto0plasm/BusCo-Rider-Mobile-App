class TripHistoryModel {
  final int historyId;
  final int tripId;
  final int? cardId;
  final double fareCharged;
  final double? distanceKm;
  final DateTime boardedAt;
  final DateTime? alightedAt;
  final String? numberBus;
  final String? numberLine;
  final String? routeName;


  const TripHistoryModel({
    required this.historyId,
    required this.tripId,
    this.cardId,
    required this.fareCharged,
    this.distanceKm,
    required this.boardedAt,
    this.alightedAt,
    this.numberBus,
    this.numberLine,
    this.routeName,

  });

  factory TripHistoryModel.fromJson(Map<String, dynamic> j) {
    return TripHistoryModel(
      // safe num → int casts (Supabase can return bigint as different num subtypes)
      historyId: (j['history_id'] as num).toInt(),
      tripId: (j['trip_id'] as num).toInt(),
      cardId: j['card_id'] == null ? null : (j['card_id'] as num).toInt(),

      fareCharged: (j['fare_charged'] as num).toDouble(),

      distanceKm: j['distance_km'] != null
          ? (j['distance_km'] as num).toDouble()
          : null,

      boardedAt: DateTime.parse(j['boarded_at'] as String),

      alightedAt: j['alighted_at'] != null
          ? DateTime.parse(j['alighted_at'] as String)
          : null,

      numberBus: j['number_bus']?.toString(),
      numberLine: j['number_line']?.toString(),
      routeName: j['route_name']?.toString(),

    );
  }

String get displayTitle =>
    routeName != null ? '$routeName · $numberBus' : 
    numberLine != null ? '$numberLine · $numberBus' : 
    'Trip #$tripId';

  bool get isCompleted => alightedAt != null;

  Duration? get duration => alightedAt?.difference(boardedAt);
}