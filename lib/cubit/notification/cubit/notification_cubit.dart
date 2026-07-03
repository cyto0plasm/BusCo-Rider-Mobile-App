import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/repositories/notifiction_repo.dart';
import 'package:rider_app/services/auth_service.dart';

part 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  final AuthService _authService;
  final NotificationRepository _repo;
  bool _isSubscribed = false;

  NotificationCubit(this._authService, this._repo) : super(const NotificationState());


  Future<void> loadNotifications() async {
    final profileId = _authService.currentUser?.profileId;
    if (profileId == null) return;

    emit(state.copyWith(isLoading: true));
    try {
      final notifications = await _repo.getNotifications(profileId);
      emit(state.copyWith(notifications: notifications, isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> markAllRead() async {
    final profileId = _authService.currentUser?.profileId;
    if (profileId == null) return;

    emit(state.copyWith(
      notifications: state.notifications
          .map((n) => n.copyWith(isRead: true))
          .toList(),
    ));
    await _repo.markAllRead(profileId);
  }

  Future<void> clearAll() async {
    final profileId = _authService.currentUser?.profileId;
    if (profileId == null) return;

    emit(state.copyWith(notifications: []));
    await _repo.clearAll(profileId);
  }

void subscribeToLive() {
   if (_isSubscribed) return;
  final profileId = _authService.currentUser?.profileId;
  if (profileId == null) {
    debugPrint('[NotificationCubit] subscribeToLive: no profileId, aborting');
    return;
  }
  debugPrint('[NotificationCubit] subscribeToLive: subscribing for $profileId');
  _isSubscribed = true;
 _repo.subscribeToNew(profileId, (row) {
  try {
    final n = AppNotification(
      id: row['id'] as String,
      title: row['title'] as String,
      body: row['body'] as String,
      type: _repo.parseType(row['type'] as String),
      createdAt: DateTime.parse(row['created_at'] as String),
      isRead: row['is_read'] as bool,
    );
    emit(state.copyWith(notifications: [n, ...state.notifications]));
  } catch (e, st) {
    debugPrint('[NotificationCubit] failed to parse live row: $e\n$st');
  }
});}

  @override
  Future<void> close() {
    _repo.unsubscribe();
    return super.close();
  }

}