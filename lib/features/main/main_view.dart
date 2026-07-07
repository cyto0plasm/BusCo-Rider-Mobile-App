import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/core/di.dart';
import 'package:rider_app/cubit/main/nav_cubit.dart';
import 'package:rider_app/cubit/transfer/transfer_cubit.dart';
import 'package:rider_app/cubit/wallet/wallet_fab_cubit.dart';
import 'package:rider_app/features/home_tab.dart';
import 'package:rider_app/features/profile/profile_tab.dart';
import 'package:rider_app/features/trips_tab.dart';
import 'package:rider_app/features/main/bottom_nav_bar.dart';
import 'package:rider_app/features/wallet/wallet_tab.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  DateTime? _lastBackPress;

  Future<bool> _onWillPop() async {
    final now = DateTime.now();
    if (_lastBackPress == null ||
        now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
      _lastBackPress = now;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Press back again to exit'),
          duration: Duration(seconds: 2),
        ),
      );
      return false;
    }
    return true;
  }

  Widget _buildTab(NavTab tab) {
    switch (tab) {
      case NavTab.home:
        return const HomeTab();
      case NavTab.wallet:
        return const WalletTab();
      case NavTab.trips:
        return const TripsTab();
      case NavTab.profile:
        return const ProfileTab();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final shouldExit = await _onWillPop();
        if (shouldExit && mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        extendBody: true,
        resizeToAvoidBottomInset: false,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
          children: [
            Positioned.fill(
              child: BlocBuilder<NavCubit, NavTab>(
                builder: (context, tab) => _buildTab(tab),
              ),
            ),
            Positioned(
              right: 16,
              bottom: 100,
              child: BlocBuilder<WalletFabCubit, bool>(
                builder: (context, showFab) {
                  if (!showFab) return const SizedBox.shrink();
                  return FloatingActionButton.extended(
                    onPressed: () => openSendTransferSheet(context),
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Send Money'),
                  );
                },
              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AppBottomNavBar(),
            ),
          ],
        ),    ),
    );
  }
}
void openSendTransferSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => BlocProvider.value(
      value: getIt<TransferCubit>(),
      child: const SendTransferSheet(),
    ),
  );
}