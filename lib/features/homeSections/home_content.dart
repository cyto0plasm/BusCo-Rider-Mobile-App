import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/cubit/profile/profile_state.dart';
import 'package:rider_app/features/homeSections/balance_card.dart';
import 'package:rider_app/features/widgets/theme_switcher.dart';
import 'package:rider_app/models/user_model.dart';
import 'home_header.dart';
import 'top_card.dart';
import 'todays_trips.dart';
import 'favourite_bus_teaser.dart';

class HomeContent extends StatelessWidget {
  const HomeContent({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingH.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 10.h),
          BlocBuilder<ProfileCubit, ProfileState>(
  builder: (context, state) => HomeHeader(user: state.user),
),

          SizedBox(height: 10.h),
          const HomeTopCard(),

          SizedBox(height: 5.h),
          BalanceCard(),

          SizedBox(height: 10.h),
          const TodaysTrips(),

          SizedBox(height: 10.h),
          const FavouriteBusTeaser(),
          
          SizedBox(height: 30.h),
        ],
      ),
    );
  }
}