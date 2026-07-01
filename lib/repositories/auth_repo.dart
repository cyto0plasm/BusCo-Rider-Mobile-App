import 'package:rider_app/core/helpers/user_storage.dart';
import 'package:rider_app/services/auth_service.dart';
import 'package:rider_app/models/passenger_model.dart';

class AuthRepository {
  AuthRepository(this._service);

  final AuthService _service;

  // ─── Current User ─────────────────────────────────────────────────────────

  PassengerModel? get currentUser => _service.currentUser;
  Future<void> restoreSession() => _service.restoreSession();
Future<void> ensureSessionReady() => _service.ensureSessionReady();

  // ─── Login ────────────────────────────────────────────────────────────────

Future<PassengerModel> login({
  required String email,
  required String password,
}) async {
  _validateEmail(email);
  _validatePassword(password);
  return _service.login(email: email, password: password); // ← no save here
}

  // ─── Register ─────────────────────────────────────────────────────────────
Future<PassengerModel?> register({
  required String name,
  required String email,
  required String phone,
  required String password,
}) async {
  _validateName(name);
  _validateEmail(email);
  _validatePhone(phone);
  _validatePassword(password);
  return _service.register(name: name, email: email, phone: phone, password: password); // ← no save here
}

 // ─── Logout ───────────────────────────────────────────────────────────────

  Future<void> logout() => _service.logout();

  // ─── Reset Password ───────────────────────────────────────────────────────

  Future<void> sendResetEmail({required String email}) async {
    _validateEmail(email);
    return _service.sendResetEmail(email: email);
  }
  Future<void> updatePassword({required String newPassword}) =>
    _service.updatePassword(newPassword: newPassword);

  // ─── Validators ───────────────────────────────────────────────────────────

  void _validateEmail(String email) {
    if (email.trim().isEmpty) {
      throw const AuthServiceException('Please enter your email.');
    }
    if (!email.contains('@') || !email.contains('.')) {
      throw const AuthServiceException('Enter a valid email address.');
    }
  }

  void _validatePassword(String password) {
    if (password.isEmpty) {
      throw const AuthServiceException('Please enter your password.');
    }
    if (password.length < 8) {
      throw const AuthServiceException('Password must be at least 8 characters.');
    }
  }

  void _validateName(String name) {
    if (name.trim().isEmpty) {
      throw const AuthServiceException('Please enter your full name.');
    }
    if (name.trim().length < 3) {
      throw const AuthServiceException('Name must be at least 3 characters.');
    }
  }

  void _validatePhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) {
      throw const AuthServiceException('Enter a valid phone number.');
    }
  }
}