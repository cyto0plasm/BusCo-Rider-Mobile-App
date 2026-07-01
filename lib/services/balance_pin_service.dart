import 'package:supabase_flutter/supabase_flutter.dart';

class BalancePinException implements Exception {
  final String message;
  const BalancePinException(this.message);

  @override
  String toString() => message;
}

class BalancePinService {
  final SupabaseClient _db = Supabase.instance.client;

  Future<bool> hasPin(String profileId) async {
    try {
      final res = await _db.rpc('sp_has_balance_pin', params: {
        'p_profile_id': profileId,
      });
      return res as bool? ?? false;
    } on PostgrestException catch (e) {
      throw BalancePinException(e.message);
    } catch (e) {
      throw BalancePinException('Unexpected error: $e');
    }
  }

  Future<void> setPin(String profileId, String pin) async {
    try {
      await _db.rpc('sp_set_balance_pin', params: {
        'p_profile_id': profileId,
        'p_pin': pin,
      });
    } on PostgrestException catch (e) {
      throw BalancePinException(e.message);
    } catch (e) {
      throw BalancePinException('Unexpected error: $e');
    }
  }

  Future<bool> verifyPin(String profileId, String pin) async {
    try {
      final res = await _db.rpc('sp_verify_balance_pin', params: {
        'p_profile_id': profileId,
        'p_pin': pin,
      });
      return res as bool? ?? false;
    } on PostgrestException catch (e) {
      throw BalancePinException(e.message);
    } catch (e) {
      throw BalancePinException('Unexpected error: $e');
    }
  }
}