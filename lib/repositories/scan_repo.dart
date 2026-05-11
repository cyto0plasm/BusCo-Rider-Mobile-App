import 'package:rider_app/services/scan_service.dart';

class ScanRepository {
  final ScanService _service;
  ScanRepository(this._service);

  Future<ScanResult> processQrScan({
    required int tripId,
    double? lat,
    double? lng,
  }) async {
    final res = await _service.processQrScan(
      tripId: tripId,
      lat: lat,
      lng: lng,
    );
    return ScanResult.fromMap(res);
  }

  Future<ScanResult> previewQrScan({required int tripId}) async {
    final res = await _service.previewQrScan(tripId: tripId);
    return ScanResult.fromMap(res);
  }
}

class ScanResult {
  final String status;
  final String? message;
  final double? fare;
  final double? balance;
  final int? historyId;

  const ScanResult({
    required this.status,
    this.message,
    this.fare,
    this.balance,
    this.historyId,
  });

  factory ScanResult.fromMap(Map<String, dynamic> map) {
    return ScanResult(
      status: map['success'] == true ? 'SUCCESS' : 'ERROR',
      message: map['message']?.toString(),
      fare: (map['fare'] as num?)?.toDouble(),
      balance: (map['balance'] as num?)?.toDouble(),
      historyId: (map['history_id'] as num?)?.toInt(),
    );
  }

  bool get isSuccess => status == 'SUCCESS';
}