import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/features/widgets/shared_widgets.dart';

class TodaysTrips extends StatelessWidget {
  const TodaysTrips({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Today's Trips",
              style: textTheme.titleMedium!.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
              ),
            ),

            TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.history),
              child: Text(
                'See all',
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 13.sp,
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 8.h),

        AppCard(
          child: Row(
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.directions_bus_outlined,
                  color: colors.primary,
                  size: 22.r,
                ),
              ),

              SizedBox(width: 14.w),

              Text(
                'No trips today yet.',
                style: textTheme.bodyMedium!.copyWith(
                  color: colors.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}