import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/features/Feedback/error_screen.dart';

import 'package:rider_app/features/auth/login_screen.dart';
import 'package:rider_app/features/auth/register_screen.dart';
import 'package:rider_app/features/auth/reset_password.dart';
import 'package:rider_app/features/main/main_view.dart'; // 👈 IMPORTANT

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

            if (state is AuthSuccess) {
              return const MainView(); 
            }

            return const LoginScreen();
          },
        );

      default:
        return MaterialPageRoute(builder: (_) => const ErrorScreen());
    }
  }
}