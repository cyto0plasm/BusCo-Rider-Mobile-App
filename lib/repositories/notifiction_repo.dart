import 'package:rider_app/cubit/notification/cubit/notification_cubit.dart';
import 'package:rider_app/services/notification_service.dart';

class NotificationRepository {
  final NotificationService _service;

  NotificationRepository(this._service);

  Future<List<AppNotification>> getNotifications(String profileId) async {
    final rows = await _service.fetchNotifications(profileId);
    return rows.map(_fromRow).toList();
  }

  Future<void> markAllRead(String profileId) =>
      _service.markAllRead(profileId);

  Future<void> clearAll(String profileId) =>
      _service.clearAll(profileId);

  AppNotification _fromRow(Map<String, dynamic> r) => AppNotification(
        id: r['id'] as String,
        title: r['title'] as String,
        body: r['body'] as String,
        type: _parseType(r['type'] as String),
        createdAt: DateTime.parse(r['created_at'] as String),
        isRead: r['is_read'] as bool,
      );

  NotificationType _parseType(String raw) {
    switch (raw) {
      case 'trip':   return NotificationType.trip;
      case 'wallet': return NotificationType.wallet;
      case 'promo':  return NotificationType.promo;
      default:       return NotificationType.system;
    }
  }

  // NEW — exposes the private parser so the Cubit can reuse it
  NotificationType parseType(String raw) => _parseType(raw);

  void subscribeToNew(String profileId, void Function(Map<String, dynamic>) onInsert) =>
      _service.subscribeToNew(profileId, onInsert);

  void unsubscribe() => _service.unsubscribe();
}