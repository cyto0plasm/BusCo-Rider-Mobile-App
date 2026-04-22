part of 'auth_cubit.dart';

abstract class AuthState {}

/// Initial — nothing has happened yet.
class AuthInitial extends AuthState {}

/// Async operation in progress — show loading indicator.
class AuthLoading extends AuthState {}

/// Login or register succeeded. Always carries a typed [User].
class AuthSuccess extends AuthState {
  AuthSuccess({required this.user});
  final UserModel user;
}

/// An error occurred — show in [AppErrorBanner].
class AuthError extends AuthState {
  AuthError(this.message);
  final String message;
}

/// Reset password email sent — show success banner.
class AuthEmailSent extends AuthState {}

//app is checking disk, don't render yet
class AuthRestoring extends AuthState {}