import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/bus/bus_cubit.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/cubit/profile/profile_state.dart';
import 'package:rider_app/cubit/trip/trip_cubit.dart';
import 'package:rider_app/cubit/location/location_cubit.dart';
import 'package:rider_app/features/homeSections/balance_card.dart';
import 'home_header.dart';
import 'top_card.dart';
import 'todays_trips.dart';
import 'favourite_bus_teaser.dart';

class HomeContent extends StatefulWidget {
  final ScrollController scrollController;
  const HomeContent({super.key, required this.scrollController});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll());
  }

  Future<void> _loadAll() async {
    if (!mounted) return;

    // 1. Start loading location, but DON'T 'await' it here.
    // This allows the profile and trips to load in parallel 
    // and the UI to render immediately.
    context.read<LocationCubit>().loadLocation();

    // 2. Load Profile
    final profileCubit = context.read<ProfileCubit>();
    await profileCubit.loadProfile();

    if (!mounted) return;
    final passenger = profileCubit.state.user;

    // 3. Load other data that depends on the passenger
    await Future.wait([
      context.read<TripCubit>().loadAllTrips(
        passenger,
        limit: 10,
      ),
      if (passenger.idBusPreferred != null)
        context.read<BusCubit>().loadPreferredBus(passenger.idBusPreferred!),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        if (state.isProfileLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: _loadAll,
          child: SingleChildScrollView(
            controller: widget.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingH.w),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10.h),
                  HomeHeader(user: state.user),
                  SizedBox(height: 10.h),
                  const HomeTopCard(),
                  SizedBox(height: 5.h),
                  const BalanceCard(),
                  SizedBox(height: 10.h),
                  const TodaysTrips(),
                  SizedBox(height: 10.h),
                  const FavouriteBusTeaser(),
                  SizedBox(height: 30.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}