import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/features/widgets/shared_widgets.dart';

class FavouriteBusTeaser extends StatelessWidget {
  const FavouriteBusTeaser({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      onTap: () => Navigator.pushNamed(context, AppRoutes.favorite),
      child: Row(
        children: [
          Container(
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.star,
              color: colors.primary,
              size: 26.r,
            ),
          ),

          SizedBox(width: 14.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Favourite Bus',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.onSurface,
                      ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Line 22 — Nasr City ↔ Downtown',
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: colors.onSurface.withValues(alpha: 0.6),
                      ),
                ),
              ],
            ),
          ),

          Icon(
            Icons.arrow_forward_ios,
            color: colors.onSurface.withValues(alpha: 0.6),
            size: 16.r,
          ),
        ],
      ),
    );
  }
}