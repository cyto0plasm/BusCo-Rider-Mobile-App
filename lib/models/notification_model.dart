enum NotifType { credit, debit, info }

class AppNotification {
  final NotifType type;
  final String title;
  final String body;
  final String time;
  bool isRead;

  AppNotification({
    required this.type,
    required this.title,
    required this.body,
    required this.time,
    this.isRead = false,
  });
}
