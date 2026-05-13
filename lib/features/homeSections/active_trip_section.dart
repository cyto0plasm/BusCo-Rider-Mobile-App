import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/core/helpers/routing_extensions.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/trip/active_trip_cubit.dart';
import 'package:rider_app/cubit/trip/active_trip_state.dart';

class ActiveTripSection extends StatelessWidget {
  const ActiveTripSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BlocBuilder<ActiveTripCubit, ActiveTripState>(
      builder: (context, state) {
     final isLoading = state is ActiveTripLoading;
final hasTrip = state is ActiveTripLoaded;

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Column(
            key: ValueKey(state.runtimeType),
            children: [
              // 🔥 TOP LINE LOADER (ONLY WHEN LOADING)
              if (isLoading)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: const LinearProgressIndicator(minHeight: 2),
                ),

              // ❌ NO ACTIVE TRIP (stable layout, no jump)
              if (!hasTrip && !isLoading)
                Container(
                  margin: EdgeInsets.only(bottom: 12.h),
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                  decoration: BoxDecoration(
                    color: colors.onSurface.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.directions_bus_outlined,
                        color: colors.onSurface.withOpacity(0.4),
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        'No active trip',
                        style: TextStyle(
                          color: colors.onSurface.withOpacity(0.5),
                          fontSize: 13.sp,
                        ),
                      ),
                    ],
                  ),
                ),

              // ✅ ACTIVE TRIP CARD
              if (state is ActiveTripLoaded)
                GestureDetector(
                  onTap: () =>
                      context.pushNamed(AppRoutes.activeTrip),
                  child: Container(
                    margin: EdgeInsets.only(bottom: 12.h),
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.08),
                      borderRadius:
                          BorderRadius.circular(AppDimens.radiusCard),
                      border: Border.all(
                        color: AppColors.success.withValues(alpha: 0.30),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40.r,
                          height: 40.r,
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.directions_bus_rounded,
                            color: AppColors.success,
                            size: 20.r,
                          ),
                        ),

                        SizedBox(width: 12.w),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Active Trip',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                  color: colors.onSurface,
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                'Fare: ${state.trip!.fare.toStringAsFixed(2)} EGP'
                                ' · Balance: ${state.trip!.balanceAfter.toStringAsFixed(2)} EGP',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: colors.onSurface.withOpacity(0.55),
                                ),
                              ),
                            ],
                          ),
                        ),

                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14.r,
                          color: colors.onSurface.withOpacity(0.3),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}