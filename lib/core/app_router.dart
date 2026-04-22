
import 'package:flutter/material.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart'; 
import 'package:rider_app/features/auth/login_screen.dart';
import 'package:rider_app/features/auth/register_screen.dart';
import 'package:rider_app/features/auth/reset_password.dart';
import 'package:rider_app/features/home_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppRouter{

Route generateRoute(RouteSettings settings){
    switch (settings.name) {
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) =>LoginScreen());
      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => RegisterScreen());
      case AppRoutes.resetPassword:
        return MaterialPageRoute(builder: (_) =>ResetPasswordScreen());
      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) =>HomeView());
      // case AppRoutes.wallet:
      //   return MaterialPageRoute(builder: (_) =>WalletView());
      // case AppRoutes.history:
      //   return MaterialPageRoute(builder: (_) =>TripHistoryView());
      // case AppRoutes.profile:
      //   return MaterialPageRoute(builder: (_) =>ProfileView());
      // case AppRoutes.transfer:
      //   return MaterialPageRoute(builder: (_) =>TransferView());
      // case AppRoutes.notifs:
      //   return MaterialPageRoute(builder: (_) =>NotificationsView());
      // case AppRoutes.favorite:
      //   return MaterialPageRoute(builder: (_) =>FavoriteBusView());
      case AppRoutes.home:
      // Guard — if somehow someone reaches /home without auth, redirect to login
        return MaterialPageRoute(
          builder: (context) {
            final state = context.read<AuthCubit>().state;
            if (state is AuthSuccess) return const HomeView();
            return const LoginScreen();
          },
        );
      default:
        return MaterialPageRoute(builder: (_) => const Scaffold(body: Center(child: Text('Unknown Route'))));
    }
  }
  }