// import 'package:flutter/material.dart';
// import '../models/trip_model.dart';

// class TripController extends ChangeNotifier {
//   final List<Trip> _trips = const [
//     Trip(bus: 'Bus #A-102', line: 'Line 22', driver: 'Mohamed Ali', from: 'Nasr City', to: 'Downtown', time: '08:15 AM', price: 7.50, date: 'Today', isToday: true),
//     Trip(bus: 'Bus #B-207', line: 'Line 8', driver: 'Khaled Omar', from: 'Downtown', to: 'Maadi', time: '12:30 PM', price: 6.00, date: 'Today', isToday: true),
//     Trip(bus: 'Bus #C-315', line: 'Line 5', driver: 'Samir Hassan', from: 'Maadi', to: 'Heliopolis', time: '03:45 PM', price: 9.00, date: 'Yesterday'),
//     Trip(bus: 'Bus #A-102', line: 'Line 22', driver: 'Mohamed Ali', from: 'Nasr City', to: 'Downtown', time: '07:55 AM', price: 7.50, date: 'Yesterday'),
//     Trip(bus: 'Bus #D-412', line: 'Line 14', driver: 'Youssef Nabil', from: 'Downtown', to: '6th of October', time: '06:20 PM', price: 12.00, date: '20 Feb'),
//   ];

//   List<Trip> get allTrips => List.unmodifiable(_trips);
//   List<Trip> get todayTrips => _trips.where((t) => t.isToday).toList();
//   int get todayCount => todayTrips.length;

//   Map<String, List<Trip>> get grouped {
//     final map = <String, List<Trip>>{};
//     for (final t in _trips) {
//       map.putIfAbsent(t.date, () => []).add(t);
//     }
//     return map;
//   }

//   double get totalSpentToday =>
//       todayTrips.fold(0.0, (sum, t) => sum + t.price);
// }
