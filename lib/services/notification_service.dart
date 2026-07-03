import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationService {
  final _client = Supabase.instance.client;
  RealtimeChannel? _channel;

  Future<List<Map<String, dynamic>>> fetchNotifications(String profileId) =>
      _client
          .from('notifications')
          .select()
          .eq('profile_id', profileId)
          .order('created_at', ascending: false)
          .limit(50);

  Future<void> markAllRead(String profileId) => _client
      .from('notifications')
      .update({'is_read': true})
      .eq('profile_id', profileId)
      .eq('is_read', false);

  Future<void> clearAll(String profileId) =>
      _client.from('notifications').delete().eq('profile_id', profileId);

  void subscribeToNew(String profileId, void Function(Map<String, dynamic>) onInsert) {
    _channel = _client
        .channel('notifications:$profileId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'profile_id',
            value: profileId,
          ),
          callback: (payload) => onInsert(payload.newRecord),
        )
        .subscribe();
  }

  void unsubscribe() {
    if (_channel != null) _client.removeChannel(_channel!);
  }
  
}