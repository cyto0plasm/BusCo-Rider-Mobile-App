import 'package:rider_app/core/helpers/user_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rider_app/models/user_model.dart';

class AuthServiceException implements Exception {
  AuthServiceException(this.message);
  final String message;
}

class AuthService {
  final _db = Supabase.instance.client;

  UserModel? _cachedUser;
  UserModel? get currentUser => _cachedUser;

  // ─── Restore from disk ────────────────────────────────────────────────────
  Future<void> restoreSession() async {
    final user = await UserStorage.get();
    if (user == null) return;
    _cachedUser = user;
    _db.headers['x-passenger-id'] = user.userId.toString();
  }

  // ─── Login ────────────────────────────────────────────────────────────────
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final data = await _db.rpc('passenger_login', params: {
        'p_email':    email,
        'p_password': password,
      });
      final user = UserModel.fromJson(data as Map<String, dynamic>);
      await _persistUser(user);
      return user;
    } on PostgrestException catch (e) {
      throw AuthServiceException(_mapError(e.message));
    }
  }

  // ─── Register ─────────────────────────────────────────────────────────────
  Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final data = await _db.rpc('register_passenger', params: {
        'p_name':     name,
        'p_email':    email,
        'p_phone':    phone,
        'p_password': password,
      });
      final user = UserModel.fromJson(data as Map<String, dynamic>);
      await _persistUser(user);
      return user;
    } on PostgrestException catch (e) {
      throw AuthServiceException(_mapError(e.message));
    }
  }

  // ─── Logout ───────────────────────────────────────────────────────────────
  Future<void> logout() async {
    await UserStorage.clear();
    _db.headers.remove('x-passenger-id');
    _cachedUser = null;
  }

  // ─── Reset Password ───────────────────────────────────────────────────────
  Future<void> sendResetEmail({required String email}) async {
    throw AuthServiceException('Password reset is not available yet.');
  }

  // ─── Private ──────────────────────────────────────────────────────────────
  Future<void> _persistUser(UserModel user) async {
    await UserStorage.save(user);
    _db.headers['x-passenger-id'] = user.userId.toString();
    _cachedUser = user;
  }

  String _mapError(String message) {
    if (message.contains('Invalid email or password')) {
      return 'Incorrect email or password.';
    }
    if (message.contains('already exists')) {
      return 'An account with this email already exists.';
    }
    return 'Something went wrong. Please try again.';
  }
}