import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/cubit/main/nav_cubit.dart';
import 'package:rider_app/features/home_tab.dart';
import 'package:rider_app/features/profile/profile_tab.dart';
import 'package:rider_app/features/tickets_tab.dart';
import 'package:rider_app/features/trips_tab.dart';
import 'package:rider_app/features/main/bottom_nav_bar.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  final ScrollController _scrollController = ScrollController();

  late final BottomBarVisibilityController _bottomBarController =
      BottomBarVisibilityController(controller: _scrollController);

  @override
  void dispose() {
    _bottomBarController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildTab(NavTab tab) {
    switch (tab) {
      case NavTab.home:
        return HomeTab(scrollController: _scrollController);
      case NavTab.tickets:
        return Ticketstab(scrollController: _scrollController);
      case NavTab.trips:
        return TripsTab(scrollController: _scrollController);
      case NavTab.profile:
        return ProfileTab(scrollController: _scrollController);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: BlocBuilder<NavCubit, NavTab>(
        builder: (context, tab) => _buildTab(tab),
      ),

      bottomNavigationBar: AppBottomNavBar(
        visible: _bottomBarController.visible,
      ),
    );
  }
}