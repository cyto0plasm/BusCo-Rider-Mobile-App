import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/core/di.dart';
import 'package:rider_app/core/helpers/routing_extensions.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/home/home_bootstrap_cubit.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/features/homeSections/active_trip_section.dart';
import 'package:rider_app/features/homeSections/balance_card.dart';
import 'package:rider_app/features/homeSections/favourite_bus_teaser.dart';
import 'package:rider_app/features/homeSections/home_header.dart';
import 'package:rider_app/features/homeSections/todays_trips.dart';
import 'package:rider_app/features/homeSections/top_card.dart';

class HomeContent extends StatelessWidget {
  final ScrollController scrollController;

  const HomeContent({super.key, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    final profileState = context.watch<ProfileCubit>().state;
    final isLoading = profileState.isProfileLoading;

    return RefreshIndicator(
    onRefresh: () => getIt<HomeBootstrapCubit>().refresh(),
      child: SingleChildScrollView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingH.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10.h),

            // ─── HEADER (clean unified loader) ─────────────────────────
           
              HomeHeader(user: profileState.user),

            SizedBox(height: 10.h),

            HomeTopCard(
  onBusTap: (bus) => context.pushNamed(AppRoutes.map,arguments: bus,),
),
            SizedBox(height: 5.h),

            const BalanceCard(),
            SizedBox(height: 10.h),

            const ActiveTripSection(),
            SizedBox(height: 10.h),

            const TodaysTrips(),
            SizedBox(height: 10.h),

            const FavouriteBusTeaser(),
            SizedBox(height: 30.h),
          ],
        ),
      ),
    );
  }
}