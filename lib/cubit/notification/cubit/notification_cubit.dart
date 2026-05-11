import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/repositories/notifiction_repo.dart';
import 'package:rider_app/services/auth_service.dart';

part 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  final AuthService _authService;
  final NotificationRepository _repo;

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
}