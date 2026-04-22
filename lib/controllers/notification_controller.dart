// import 'package:flutter/material.dart';
// import '../models/notification_model.dart';

// class NotificationController extends ChangeNotifier {
//   final List<AppNotification> _notifications = [
//     AppNotification(type: NotifType.debit, title: 'Balance Deducted', body: 'EGP 7.50 deducted for Bus #A-102 (Line 22) at 08:15 AM', time: 'Just now', isRead: false),
//     AppNotification(type: NotifType.debit, title: 'Balance Deducted', body: 'EGP 6.00 deducted for Bus #B-207 (Line 8) at 12:30 PM', time: '2 hrs ago', isRead: false),
//     AppNotification(type: NotifType.credit, title: 'Balance Added', body: 'EGP 50.00 received from Omar K. via transfer', time: 'Yesterday', isRead: true),
//     AppNotification(type: NotifType.credit, title: 'Top Up Successful', body: 'EGP 100.00 added to your wallet via Fawry', time: 'Yesterday', isRead: true),
//     AppNotification(type: NotifType.info, title: 'Trip Reminder', body: 'Your usual bus Line 22 departs in 10 minutes from Nasr City', time: '20 Feb', isRead: true),
//     AppNotification(type: NotifType.debit, title: 'Transfer Sent', body: 'EGP 30.00 sent to Sarah M. successfully', time: '20 Feb', isRead: true),
//   ];

//   List<AppNotification> get notifications => List.unmodifiable(_notifications);
//   int get unreadCount => _notifications.where((n) => !n.isRead).length;

//   void markAllRead() {
//     for (final n in _notifications) {
//       n.isRead = true;
//     }
//     notifyListeners();
//   }

//   void markRead(int index) {
//     _notifications[index].isRead = true;
//     notifyListeners();
//   }

//   void addNotification(AppNotification notif) {
//     _notifications.insert(0, notif);
//     notifyListeners();
//   }
// }
