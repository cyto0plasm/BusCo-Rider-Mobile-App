part of 'notification_cubit.dart';

enum NotificationType { trip, wallet, promo, system }

class AppNotification extends Equatable {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        body: body,
        type: type,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
      );

  @override
  List<Object> get props => [id, isRead];
}

class NotificationState extends Equatable {
  final List<AppNotification> notifications;
  final bool isLoading;

  // ✅ keeps HomeHeader working unchanged
  int get unreadCount => notifications.where((n) => !n.isRead).length;

  const NotificationState({
    this.notifications = const [],
    this.isLoading = false,
  });

  NotificationState copyWith({
    List<AppNotification>? notifications,
    bool? isLoading,
  }) =>
      NotificationState(
        notifications: notifications ?? this.notifications,
        isLoading: isLoading ?? this.isLoading,
      );

  @override
  List<Object> get props => [notifications, isLoading];
}