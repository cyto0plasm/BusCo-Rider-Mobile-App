import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/core/di.dart';
import 'package:rider_app/cubit/main/loader_cubit.dart';
import 'package:rider_app/models/passenger_model.dart';
import 'package:rider_app/repositories/auth_repo.dart';
import 'package:rider_app/services/auth_service.dart';


part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(AuthRestoring());
  

  final AuthRepository _repository;

  // ─── Convenience getter ───────────────────────────────────────────────────

  /// Returns the logged-in user if state is [AuthSuccess], else null.
  PassengerModel? get currentUser {
    final s = state;
    return s is AuthSuccess ? s.user : null;
  }

  // ─── Login ────────────────────────────────────────────────────────────────

  Future<void> login({
  required String email,
  required String password,
}) async {
  final loader = getIt<LoaderCubit>();
  loader.show();

  try {
    final user = await _repository.login(
  email: email,
  password: password,
).timeout(
  const Duration(seconds: 10),
  onTimeout: () {
    throw Exception("Login timeout. Check internet connection.");
  },
);

    emit(AuthSuccess(user: user));
  } on AuthServiceException catch (e) {
    emit(AuthError(e.message));
  } 
//   catch (e, stack) {
//     debugPrint('❌ LOGIN ERROR: $e');
//   debugPrint('📍 STACK TRACE: $stack');

//   emit(AuthError(e.toString()));
// }

  catch (e, stack) {
  debugPrint('❌ LOGIN ERROR: $e');
  debugPrint('📍 STACK TRACE: $stack');
  emit(AuthError(e.toString()));
}
  finally {
    loader.hide(); // ALWAYS runs
  }
}
  // ─── Register ─────────────────────────────────────────────────────────────

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final loader = getIt<LoaderCubit>();
    loader.show(); 
    try {
      final user = await _repository.register(
        name:     name,
        email:    email,
        phone:    phone,
        password: password,
      );
      if (user == null) {
  emit(AuthError('Something went wrong'));
  return;
}
      emit(AuthSuccess(user: user));
    } on AuthServiceException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      // emit(AuthError('Registration failed. Please try again.'));
       debugPrint('REGISTER ERROR: $e');
  emit(AuthError(e.toString()));
    }finally {
  loader.hide();
}
  }
  // ─── Logout ──────────────────────────────────────────────────────────────
Future<void> logout() async {
  final loader = getIt<LoaderCubit>();
  loader.show();
  await _repository.logout();
  loader.hide();
  emit(AuthUnauthenticated()); // was AuthInitial
}

// ─── Restore session on app launch ───────────────────────────────────────
Future<void> restoreSession() async {
  emit(AuthRestoring());

  await _repository.ensureSessionReady();

  await Future.delayed(const Duration(milliseconds: 100)); // small sync buffer

  await _repository.restoreSession();

  final user = _repository.currentUser;

  emit(user != null
      ? AuthSuccess(user: user)
      : AuthUnauthenticated());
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

Future<void> updatePassword({required String newPassword}) async {
  final loader = getIt<LoaderCubit>();
  loader.show();
  try {
    await _repository.updatePassword(newPassword: newPassword);
    emit(AuthUnauthenticated());
  } on AuthServiceException catch (e) {
    emit(AuthError(e.message));
  } catch (e) {
    emit(AuthError('Could not update password. Please try again.'));
  } finally {
    loader.hide();
  }
}
  // ─── Helpers ──────────────────────────────────────────────────────────────

  void resetState() => emit(AuthUnauthenticated()); // was AuthInitial

}