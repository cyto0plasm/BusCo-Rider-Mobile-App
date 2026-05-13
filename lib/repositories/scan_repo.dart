import 'package:rider_app/models/scan_result_model.dart';
import 'package:rider_app/services/scan_service.dart';

class ScanRepository {
  final ScanService _service;
  ScanRepository(this._service);

  Future<ScanResult> processQrScan({
    required int tripId,
    double? lat,
    double? lng,
  }) async {
    return await _service.processQrScan(
      tripId: tripId,
      lat: lat,
      lng: lng,
    );
  }

  Future<ScanResult> previewQrScan({required int tripId}) async {
    return await _service.previewQrScan(tripId: tripId);
  }
}