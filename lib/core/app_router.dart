import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/features/Feedback/error_screen.dart';
import 'package:rider_app/features/auth/login_screen.dart';
import 'package:rider_app/features/auth/register_screen.dart';
import 'package:rider_app/features/auth/reset_password.dart';
import 'package:rider_app/features/main/main_view.dart';
import 'package:rider_app/features/notifications/notifications_screen.dart';
import 'package:rider_app/features/scan/scan_screen.dart';
import 'package:rider_app/features/trips/active_trip_screen.dart';

class AppRouter {
  Route generateRoute(RouteSettings settings) {
    switch (settings.name) {

      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());

      case AppRoutes.resetPassword:
        return MaterialPageRoute(builder: (_) => const ResetPasswordScreen());

      case AppRoutes.home:
        return MaterialPageRoute(
          builder: (context) {
            final state = context.read<AuthCubit>().state;
            if (state is AuthSuccess) return const MainView();
            return const LoginScreen();
          },
        );

      case AppRoutes.scan:
        return MaterialPageRoute(builder: (_) => const ScanScreen());

      case AppRoutes.activeTrip:
        final args = settings.arguments as ActiveTripArgs;
        return MaterialPageRoute(
          builder: (_) => ActiveTripScreen(args: args),
        );
        case AppRoutes.notifs:
  return MaterialPageRoute(builder: (_) => const NotificationsScreen());

      default:
        return MaterialPageRoute(builder: (_) => const ErrorScreen());
    }
  }
}