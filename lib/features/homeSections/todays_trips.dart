import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/main/nav_cubit.dart';
import 'package:rider_app/cubit/trip/trip_cubit.dart';
import 'package:rider_app/cubit/trip/trip_state.dart';
import 'package:rider_app/features/trips/trip_detail_screen.dart';
import 'package:rider_app/features/widgets/shared_widgets.dart';
import 'package:rider_app/l10n/app_localizations.dart';
import 'package:rider_app/models/trip_history_model.dart';

class TodaysTrips extends StatelessWidget {
  const TodaysTrips({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<TripCubit, TripState>(
      buildWhen: (prev, curr) =>
          prev.tripHistory != curr.tripHistory ||
          prev.isLoading != curr.isLoading,
      builder: (context, state) {
        final trips = context.watch<TripCubit>().todayTrips;

        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.tripsToday,
                  style: textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      context.read<NavCubit>().goTo(NavTab.trips),
                  child: Text(
                    l10n.tripsSeeAll,
                    style: TextStyle(color: colors.primary, fontSize: 13.sp),
                  ),
                ),
              ],
            ),

            SizedBox(height: 8.h),

            if (state.isLoading && trips.isEmpty)
              const AppCard(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (trips.isEmpty)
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
                      l10n.tripsNoTripsToday,
                      style: textTheme.bodyMedium!.copyWith(
                        color: colors.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              )
            else
              AppCard(
                child: Column(
                  children: trips.asMap().entries.map((entry) {
                    final i = entry.key;
                    final trip = entry.value;
                    final isLast = i == trips.length - 1;

                    return _TripRow(trip: trip, isLast: isLast);
                  }).toList(),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Trip Row
// ─────────────────────────────────────────────────────────────

class _TripRow extends StatelessWidget {
  const _TripRow({required this.trip, this.isLast = false});

  final TripHistoryModel trip;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    final local = trip.boardedAt.toLocal();
    final timeStr =
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';

    return Column(
      children: [
        InkWell(
         onTap: () => Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => TripDetailScreen(
      tripId: trip.tripId,
    ),
  ),
),
          borderRadius: BorderRadius.circular(10.r),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: Row(
              children: [
                Container(
                  width: 38.r,
                  height: 38.r,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    Icons.directions_bus_rounded,
                    color: colors.primary,
                    size: 18.r,
                  ),
                ),

                SizedBox(width: 12.w),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.displayTitle,
                        style: textTheme.bodyMedium!.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        timeStr,
                        style: textTheme.bodySmall!.copyWith(
                          color: colors.onSurface.withValues(alpha: 0.45),
                        ),
                      ),
                    ],
                  ),
                ),

                Text(
                  'EGP ${trip.fareCharged.toStringAsFixed(2)}',
                  style: textTheme.bodyMedium!.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),

                SizedBox(width: 4.w),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16.r,
                  color: colors.onSurface.withValues(alpha: 0.2),
                ),
              ],
            ),
          ),
        ),

        if (!isLast)
          Divider(
            height: 1,
            thickness: 1,
            color: AppColors.divider(context),
          ),
      ],
    );
  }
}