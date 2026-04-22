import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/features/widgets/shimmer_box.dart';

/// Drop-in replacement for the home content while AuthRestoring.
/// Mirrors HomeView's layout exactly — same padding, same spacing.
class HomeViewSkeleton extends StatelessWidget {
  const HomeViewSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingH.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20.h),

          // ── Header ────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 90.w, height: 13.h),
                  SizedBox(height: 2.h),
                  ShimmerBox(width: 140.w, height: 22.h),
                ],
              ),
              Row(
                children: [
                  ShimmerBox(width: 40.r, height: 40.r, radius: 20.r),
                  SizedBox(width: 4.w),
                  ShimmerBox(width: 40.r, height: 40.r, radius: 20.r),
                  SizedBox(width: 8.w),
                  ShimmerBox.circle(size: 44.r),
                ],
              ),
            ],
          ),

          SizedBox(height: 24.h),

          // ── Wallet Card ───────────────────────────────────────────
          ShimmerBox(width: double.infinity, height: 110.h, radius: 16.r),

          SizedBox(height: 26.h),

          // ── Quick Actions ─────────────────────────────────────────
          ShimmerBox(width: 110.w, height: 16.h),
          SizedBox(height: 14.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              4,
              (_) => Column(
                children: [
                  ShimmerBox(width: 60.r, height: 60.r, radius: 16.r),
                  SizedBox(height: 6.h),
                  ShimmerBox(width: 44.w, height: 12.h),
                ],
              ),
            ),
          ),

          SizedBox(height: 26.h),

          // ── Today's Trips ─────────────────────────────────────────
          ShimmerBox(width: 120.w, height: 16.h),
          SizedBox(height: 8.h),
          ShimmerBox(width: double.infinity, height: 70.h, radius: 12.r),

          SizedBox(height: 24.h),

          // ── Favourite Bus card ────────────────────────────────────
          ShimmerBox(width: double.infinity, height: 80.h, radius: 12.r),

          SizedBox(height: 30.h),
        ],
      ),
    );
  }
}
