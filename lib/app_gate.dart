import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/core/loader.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/cubit/main/loader_cubit.dart';
import 'package:rider_app/features/auth/login_screen.dart';
import 'package:rider_app/features/main/main_view.dart';

class AppGate extends StatelessWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
     listener: (context, state) {
  if (state is AuthUnauthenticated) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
},
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          return Stack(
            children: [
              if (authState is AuthRestoring)
                const Loader()
              else if (authState is AuthSuccess)
                const MainView()
              else
                const LoginScreen(),

              BlocBuilder<LoaderCubit, bool>(
                builder: (context, loading) {
                  if (!loading) return const SizedBox.shrink();
                  return const Positioned.fill(child: Loader());
                },
              ),
            ],
          );
        },
      ),
    );
  }
}