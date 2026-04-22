import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/models/user_model.dart';
import 'package:rider_app/repositories/auth_repo.dart';
import 'package:rider_app/services/auth_service.dart';


part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(AuthInitial());

  final AuthRepository _repository;

  // ─── Convenience getter ───────────────────────────────────────────────────

  /// Returns the logged-in user if state is [AuthSuccess], else null.
  UserModel? get currentUser {
    final s = state;
    return s is AuthSuccess ? s.user : null;
  }

  // ─── Login ────────────────────────────────────────────────────────────────

  Future<void> login({
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final user = await _repository.login(
        email:    email,
        password: password,
      );
      emit(AuthSuccess(user: user));
    } on AuthServiceException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('Something went wrong. Please try again.'));
    }
  }

  // ─── Register ─────────────────────────────────────────────────────────────

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final user = await _repository.register(
        name:     name,
        email:    email,
        phone:    phone,
        password: password,
      );
      emit(AuthSuccess(user: user));
    } on AuthServiceException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('Registration failed. Please try again.'));
    }
  }
  // ─── Logout ──────────────────────────────────────────────────────────────
Future<void> logout() async {
  // emit(AuthRestoring());
  await _repository.logout();
  emit(AuthInitial());
}

// ─── Restore session on app launch ───────────────────────────────────────
Future<void> restoreSession() async {
  emit(AuthRestoring()); // ← immediately block UI
  await _repository.restoreSession();
  final user = _repository.currentUser;
  if (user != null) {
    emit(AuthSuccess(user: user));
  } else {
    emit(AuthInitial());
  }
}

  // ─── Reset Password ───────────────────────────────────────────────────────

  Future<void> sendResetEmail({required String email}) async {
    emit(AuthLoading());
    try {
      await _repository.sendResetEmail(email: email);
      emit(AuthEmailSent());
    } on AuthServiceException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('Could not send reset email. Please try again.'));
    }
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  void resetState() => emit(AuthInitial());
}