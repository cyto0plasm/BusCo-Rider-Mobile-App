import 'package:supabase_flutter/supabase_flutter.dart';

class WalletException implements Exception {
  final String message;
  const WalletException(this.message);

  @override
  String toString() => message;
}

class WalletService {
  final SupabaseClient _db = Supabase.instance.client;

  Future<void> topUp(String profileId, double amount) async {
    try {
      await _db.rpc('top_up_wallet', params: {
        'p_profile_id': profileId,
        'p_amount': amount,
      });
    } on PostgrestException catch (e) {
      throw WalletException(e.message);
    } catch (e) {
      throw WalletException('Unexpected error: $e');
    }
  }

  Future<Map<String, dynamic>> getWallet({
  int limit = 20,
  int offset = 0,
}) async {
  try {
    final res = await _db.rpc(
      'get_passenger_wallet',
      params: {
        'p_limit': limit,
        'p_offset': offset,
      },
    );

    return _normalize(res);
  } on PostgrestException catch (e) {
    throw WalletException(e.message);
  } catch (e) {
    throw WalletException('Unexpected error: $e');
  }
}
  Map<String, dynamic> _normalize(dynamic res) {
    if (res == null) throw const WalletException('No response from server');
    if (res is List) {
      if (res.isEmpty) throw const WalletException('Empty response');
      return Map<String, dynamic>.from(res.first as Map);
    }
    if (res is Map) return Map<String, dynamic>.from(res);
    throw WalletException('Unexpected type: ${res.runtimeType}');
  }
}