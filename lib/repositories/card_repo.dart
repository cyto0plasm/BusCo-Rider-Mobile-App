import 'package:rider_app/models/card_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CardException implements Exception {
  const CardException(this.message);
  final String message;
}

class CardRepository {
  final _db = Supabase.instance.client;

  Future<CardModel?> fetchUserCard(String userId) =>
      _run(() async {
        final data = await _db
            .from('cards')
            .select()
            .eq('profile_id', userId)

            .eq('blocked', false)
            .maybeSingle();
        return data == null ? null : CardModel.fromJson(data);
      });

  Future<T> _run<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PostgrestException catch (e) {
      throw CardException(e.message);
    } catch (_) {
      throw const CardException('Failed to load card.');
    }
  }
}