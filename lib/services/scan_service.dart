import 'package:flutter/material.dart';
import 'package:rider_app/models/scan_result_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ScanService {
  final SupabaseClient _db = Supabase.instance.client;

  Future<ScanResult> processQrScan({
    required int tripId,
    double? lat,
    double? lng,
  }) async {

    final res = await _db.rpc(
      'sp_process_passenger_qr_scan',
      params: {
        'p_trip_id': tripId,
        'p_board_lat': lat,
        'p_board_lng': lng,
      },
    );
debugPrint('🧾🧾🧾🧾🧾🧾🧾v processQrScan raw response: $res');

    return ScanResult.fromMap(_normalize(res));
  }

  Future<ScanResult> previewQrScan({required int tripId}) async {
    final res = await _db.rpc(
      'sp_preview_passenger_qr_scan',
      params: {'p_trip_id': tripId},
    );

    return ScanResult.fromMap(_normalize(res));
  }

  Map<String, dynamic> _normalize(dynamic res) {
    if (res == null) throw Exception('RPC returned null');

    if (res is List) {
      if (res.isEmpty) throw Exception('Empty RPC response');
      return Map<String, dynamic>.from(res.first as Map);
    }

    if (res is Map) return Map<String, dynamic>.from(res);

    throw Exception('Unexpected RPC type: ${res.runtimeType}');
  }
}