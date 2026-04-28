import 'package:flutter/material.dart';
import 'package:rider_app/core/helpers/user_storage.dart';
import 'package:rider_app/models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthServiceException implements Exception {
  const AuthServiceException(this.message);
  final String message;
}

class AuthService {
  final _db = Supabase.instance.client;

  UserModel? _cachedUser;
  UserModel? get currentUser => _cachedUser;

  // ─── Restore session from disk ────────────────────────────────────────────
  Future<void> restoreSession() async {
    final user = await UserStorage.get();
    if (user == null) return;
    _cachedUser = user;
    _db.headers['x-passenger-id'] = user.userId;
  }

  // ─── Login ────────────────────────────────────────────────────────────────
  Future<UserModel> login({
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
Future<UserModel> register({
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

    debugPrint("✅ signUp done — user: ${res.user?.id}, session: ${res.session}");
    debugPrint("✅ userMetadata: ${res.user?.userMetadata}");

    return _buildAndPersist(res.user);
  } on AuthApiException catch (e) {
    debugPrint("❌ AuthApiException: ${e.message} | statusCode: ${e.statusCode}");
    throw AuthServiceException(e.message);
  } on PostgrestException catch (e) {
    debugPrint("❌ PostgrestException: ${e.message} | code: ${e.code} | details: ${e.details}");
    throw AuthServiceException(_mapError(e.message));
  } catch (e, st) {
    debugPrint("❌ Unknown error: $e");
    debugPrint("$st");
    throw AuthServiceException(e.toString());
  }
}

  // ─── Logout ───────────────────────────────────────────────────────────────
  Future<void> logout() async {
    await _db.auth.signOut();
    await UserStorage.clear();
    _db.headers.remove('x-passenger-id');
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
    await _db.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  } on AuthApiException catch (e) {
    throw AuthServiceException(e.message);
  }
}

  // ─── Private ──────────────────────────────────────────────────────────────

  /// Fetches the profile row, merges auth email, builds UserModel, persists.
  Future<UserModel> _buildAndPersist(User? authUser) async {
    if (authUser == null) throw const AuthServiceException('Auth user is null');


    final profile = await _db
        .from('profiles')
        .select()
        .eq('id', authUser.id)
        .maybeSingle();

    if (profile == null) {
      throw const AuthServiceException('Profile not found. Check trigger/RLS.');
    }

    final user = UserModel.fromJson({
      ...profile,
      'email': authUser.email,
    });

    await _persistUser(user);
    return user;
  }

  Future<void> _persistUser(UserModel user) async {
    await UserStorage.save(user);
    _db.headers['x-passenger-id'] = user.userId;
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