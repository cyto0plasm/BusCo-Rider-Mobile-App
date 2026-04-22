// import 'package:flutter/material.dart';
// import '../models/user_model.dart';

// class ProfileController extends ChangeNotifier {
//   User _user;
//   bool _isEditing = false;
//   bool _isSaving = false;

//   ProfileController(this._user);

//   User get user => _user;
//   bool get isEditing => _isEditing;
//   bool get isSaving => _isSaving;

//   void toggleEditing() {
//     _isEditing = !_isEditing;
//     notifyListeners();
//   }

//   void cancelEditing() {
//     _isEditing = false;
//     notifyListeners();
//   }

//   Future<void> saveProfile({required String name, required String email, required String phone}) async {
//     _isSaving = true;
//     notifyListeners();

//     await Future.delayed(const Duration(milliseconds: 600));

//     _user = _user.copyWith(name: name, email: email, phone: phone);
//     _isEditing = false;
//     _isSaving = false;
//     notifyListeners();
//   }
// }
