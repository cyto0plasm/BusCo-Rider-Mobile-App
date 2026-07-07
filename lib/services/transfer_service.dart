import 'package:supabase_flutter/supabase_flutter.dart';

class TransferException implements Exception {
  final String message;
  const TransferException(this.message);

  @override
  String toString() => message;
}

class TransferService {
  final SupabaseClient _db = Supabase.instance.client;

  /// Calls transfer_balance_v2(p_to_phone, p_amount).
  Future<Map<String, dynamic>> sendTransfer({
    required String toPhone,
    required double amount,
  }) async {
    try {
      final res = await _db.rpc('transfer_balance_v2', params: {
        'p_to_phone': toPhone,
        'p_amount': amount,
      });
      return _normalize(res);
    } on PostgrestException catch (e) {
      throw TransferException(e.message);
    } catch (e) {
      throw TransferException('Unexpected error: $e');
    }
  }

  /// Reads the passenger's own sent/received transfers via transfers_own_read RLS.
  Future<List<Map<String, dynamic>>> getMyTransfers({int limit = 50}) async {
  try {
    final res = await _db.rpc('get_my_transfers', params: {'p_limit': limit});
    return List<Map<String, dynamic>>.from(res as List);
  } on PostgrestException catch (e) {
    throw TransferException(e.message);
  } catch (e) {
    throw TransferException('Unexpected error: $e');
  }
}

Future<Map<String, dynamic>> getTransferDetail(int transferId) async {
  try {
    final res = await _db.rpc('get_transfer_detail', params: {'p_transfer_id': transferId});
    return _normalize(res);
  } on PostgrestException catch (e) {
    throw TransferException(e.message);
  } catch (e) {
    throw TransferException('Unexpected error: $e');
  }
}

  Map<String, dynamic> _normalize(dynamic res) {
    if (res == null) throw const TransferException('No response from server');
    if (res is List) {
      if (res.isEmpty) throw const TransferException('Empty response');
      return Map<String, dynamic>.from(res.first as Map);
    }
    if (res is Map) return Map<String, dynamic>.from(res);
    throw TransferException('Unexpected type: ${res.runtimeType}');
  }
}