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
    }
  }
}