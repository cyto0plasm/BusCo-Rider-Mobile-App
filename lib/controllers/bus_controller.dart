// import 'package:flutter/material.dart';
// import '../models/bus_model.dart';

// class BusController extends ChangeNotifier {
//   final List<Bus> _allBuses = const [
//     Bus(id: 'A-102', line: 'Line 22', route: 'Nasr City ↔ Downtown', driver: 'Mohamed Ali', price: 7.50, isFavorite: true, lastUsed: 'Today, 08:15 AM', departures: ['07:55 AM', '09:00 AM', '11:15 AM'], busCount: 8),
//     Bus(id: 'B-207', line: 'Line 8', route: 'Downtown ↔ Maadi', driver: 'Khaled Omar', price: 6.00, lastUsed: 'Today, 12:30 PM', busCount: 6),
//     Bus(id: 'C-315', line: 'Line 5', route: 'Maadi ↔ Heliopolis', driver: 'Samir Hassan', price: 9.00, lastUsed: 'Yesterday', busCount: 5),
//     Bus(id: 'D-412', line: 'Line 14', route: 'Downtown ↔ 6th of October', driver: 'Youssef Nabil', price: 12.00, lastUsed: '20 Feb', busCount: 4),
//   ];

//   List<Bus> get allBuses => List.unmodifiable(_allBuses);
//   Bus? get favoriteBus => _allBuses.where((b) => b.isFavorite).isNotEmpty
//       ? _allBuses.firstWhere((b) => b.isFavorite)
//       : null;
//   List<Bus> get recentBuses => _allBuses.where((b) => !b.isFavorite).toList();
// }
