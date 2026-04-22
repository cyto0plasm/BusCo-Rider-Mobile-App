// import 'package:flutter/material.dart';
// import '../models/user_model.dart';

// class AuthController extends ChangeNotifier {
//   User? _currentUser;
//   bool _isLoading = false;
//   String? _errorMessage;

//   User? get currentUser => _currentUser;
//   bool get isLoading => _isLoading;
//   String? get errorMessage => _errorMessage;
//   bool get isLoggedIn => _currentUser != null;

//   Future<bool> login(String identifier, String password) async {
//     _isLoading = true;
//     _errorMessage = null;
//     notifyListeners();

//     // Simulate API call
//     await Future.delayed(const Duration(milliseconds: 800));

//     if (identifier.isNotEmpty && password.isNotEmpty) {
//       _currentUser = User(
//         id: 'RW-2024-7812',
//         name: 'Ahmed Hassan',
//         email: 'ahmed.h@email.com',
//         phone: '+20 1012345678',
//         walletBalance: 248.50,
//       );
//       _isLoading = false;
//       notifyListeners();
//       return true;
//     }

//     _errorMessage = 'Invalid credentials. Please try again.';
//     _isLoading = false;
//     notifyListeners();
//     return false;
//   }

//   void logout() {
//     _currentUser = null;
//     notifyListeners();
//   }
// }
