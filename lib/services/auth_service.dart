import 'package:flutter/material.dart';
import 'package:rider_app/core/helpers/user_storage.dart';
import 'package:rider_app/models/passenger_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthServiceException implements Exception {
  const AuthServiceException(this.message);
  final String message;
}

class AuthService {
  final _db = Supabase.instance.client;

  PassengerModel? _cachedUser;
  PassengerModel? get currentUser => _cachedUser;

  // ─── Restore session from disk ────────────────────────────────────────────
Future<void> ensureSessionReady() async {
  final session = _db.auth.currentSession;
  if (session == null) return;

  try {
    await _db.auth.refreshSession();
  } catch (e) {
    debugPrint('⚠️ Session refresh failed: $e');
  }
}

Future<void> restoreSession() async {
  final session = _db.auth.currentSession;
  if (session == null) return;

  try {
    await _db.auth.refreshSession();
  } catch (e) {
    debugPrint('⚠️ restoreSession refresh failed: $e');
    // continue with existing session if any
  }

  final passenger = await UserStorage.get();
  if (passenger == null) return;

  _cachedUser = passenger;
}
  // ─── Login ────────────────────────────────────────────────────────────────
  Future<PassengerModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _db.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return _buildAndPersist(res.user);
    } on AuthApiException catch (e) {
      throw AuthServiceException(e.message);
    } on PostgrestException catch (e) {
      throw AuthServiceException(_mapError(e.message));
    } catch (e) {
      throw AuthServiceException(e.toString());
    }
  }

  // ─── Register ─────────────────────────────────────────────────────────────
  Future<PassengerModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      debugPrint("📝 register start — email: $email, name: $name, phone: $phone");

      final res = await _db.auth.signUp(
        email: email,
        password: password,
        data: {'name': name, 'phone': phone},
      );

      debugPrint("✅ signUp done — user: ${res.user?.id}");
      return _buildAndPersist(res.user);
    } on AuthApiException catch (e) {
      debugPrint("❌ AuthApiException: ${e.message}");
      throw AuthServiceException(e.message);
    } on PostgrestException catch (e) {
      debugPrint("❌ PostgrestException: ${e.message}");
      throw AuthServiceException(_mapError(e.message));
    } catch (e, st) {
      debugPrint("❌ Unknown error: $e\n$st");
      throw AuthServiceException(e.toString());
    }
  }

  // ─── Logout ───────────────────────────────────────────────────────────────
  Future<void> logout() async {
    await _db.auth.signOut();
    await UserStorage.clear();
    _cachedUser = null;
  }

  // ─── Reset Password ───────────────────────────────────────────────────────
  Future<void> sendResetEmail({required String email}) async {
    try {
      await _db.auth.resetPasswordForEmail(email);
    } on AuthApiException catch (e) {
      throw AuthServiceException(e.message);
    }
  }

  Future<void> updatePassword({required String newPassword}) async {
    try {
      await _db.auth.updateUser(UserAttributes(password: newPassword));
    } on AuthApiException catch (e) {
      throw AuthServiceException(e.message);
    }
  }

  // ─── Private ──────────────────────────────────────────────────────────────
 Future<PassengerModel> _buildAndPersist(User? authUser) async {
  if (authUser == null) throw const AuthServiceException('Auth user is null');

  Map<String, dynamic>? data;

  // Retry up to 3 times — trigger may not have fired yet
  for (int i = 0; i < 3; i++) {
    data = await _db
        .from('profiles')
        .select('*, wallets(wallet_id, balance, currency, last_updated)')
        .eq('id', authUser.id)
        .maybeSingle();

    if (data != null) break;
    await Future.delayed(const Duration(milliseconds: 800));
  }

  if (data == null) throw const AuthServiceException('Profile not found');

  final user = PassengerModel.fromJson({
    ...data,
    'email': authUser.email ?? data['email'],
  });

  await _persistUser(user);
  return user;
}

  Future<void> _persistUser(PassengerModel user) async {
    await UserStorage.save(user);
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