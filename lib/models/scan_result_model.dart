class ScanResult {
  final String status;
  final String? message;

  final double? fare;
  final double? balance;

  final int? historyId;
  final int? tripId;
  final int? cardId;

  final String? numberBus;
  final String? numberLine;

  const ScanResult({
    required this.status,
    this.message,
    this.fare,
    this.balance,
    this.historyId,
    this.tripId,
    this.cardId,
    this.numberBus,
    this.numberLine,
  });

  factory ScanResult.fromMap(Map<String, dynamic> map) {
    return ScanResult(
      status: map['success'] == true ? 'SUCCESS' : 'ERROR',
      message: map['message']?.toString(),

      fare: (map['fare'] as num?)?.toDouble(),
      balance: (map['balance'] as num?)?.toDouble(),

      historyId: (map['history_id'] as num?)?.toInt(),
      tripId: (map['trip_id'] as num?)?.toInt(),
      cardId: (map['card_id'] as num?)?.toInt(),

      numberBus: map['number_bus']?.toString(),
      numberLine: map['number_line']?.toString(),
    );
  }

  bool get isSuccess => status == 'SUCCESS';
}