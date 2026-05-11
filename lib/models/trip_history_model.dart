class TripHistoryModel {
  final int historyId;
  final int tripId;
  final int? cardId; //  FIXED (nullable)
  final double fareCharged;
  final double? distanceKm;
  final DateTime boardedAt;
  final DateTime? alightedAt;
  final String? numberBus;
  final String? numberLine;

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
  });

  factory TripHistoryModel.fromJson(Map<String, dynamic> j) {
    return TripHistoryModel(
      historyId: j['history_id'] as int,
      tripId: j['trip_id'] as int,

      // 🔥 FIX: safe cast
      cardId: j['card_id'] == null
          ? null
          : (j['card_id'] as num).toInt(),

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
    );
  }

  String get displayTitle =>
      numberLine != null ? '$numberLine · $numberBus' : 'Trip #$tripId';

  bool get isCompleted => alightedAt != null;

  Duration? get duration => alightedAt?.difference(boardedAt);
}