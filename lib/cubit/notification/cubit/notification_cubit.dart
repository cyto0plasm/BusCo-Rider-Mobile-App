// notification_cubit.dart
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit() : super(const NotificationState());

  // Wire this up later when Supabase notifications are ready
  void setUnreadCount(int count) => emit(NotificationState(unreadCount: count));
}