import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/core/loader.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/cubit/bus/bus_cubit.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/cubit/trip/active_trip_cubit.dart';
import 'package:rider_app/cubit/trip/trip_cubit.dart';
import 'package:rider_app/cubit/wallet/wallet_cubit.dart';
import 'package:rider_app/features/auth/login_screen.dart';
import 'package:rider_app/features/main/main_view.dart';

class AppGate extends StatefulWidget {
  const AppGate({super.key});

  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> {
  bool _initialized = false;
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthSuccess) {
      _initApp();
    }
  });
}
  Future<void> _initApp() async {
    if (_initialized) return;
    _initialized = true;

    debugPrint('🚀 INIT APP STARTED');

    final profileCubit = context.read<ProfileCubit>();
    final walletCubit = context.read<WalletCubit>();
    final tripCubit = context.read<TripCubit>();
    final activeTripCubit = context.read<ActiveTripCubit>();

    await Future.wait([
      profileCubit.loadProfile(),
      walletCubit.load(),
      tripCubit.loadAllTrips(),
      activeTripCubit.loadActiveTrip(),
       context.read<BusCubit>().init(),
    ]);

    debugPrint('🔥 AFTER LOAD ACTIVE TRIP');
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) async {
        debugPrint('🔐 AUTH STATE CHANGED => $state');

        if (state is AuthSuccess) {
          debugPrint('🟢 AUTH SUCCESS TRIGGERED INIT');
          await _initApp();
        }

        if (state is AuthUnauthenticated) {
          _initialized = false;
          if (!mounted) return;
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
            ],
          );
        },
      ),
    );
  }
}