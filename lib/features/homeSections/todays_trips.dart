import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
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
      buildWhen: (prev, curr) {
        if (prev is TripLoaded && curr is TripLoaded) {
          return prev.tripHistory != curr.tripHistory;
        }
        return prev.runtimeType != curr.runtimeType;
      },
      builder: (context, state) {
        return Column(
          children: [
            // ── Header ──────────────────────────────────────────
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
                  onPressed: () => context.read<NavCubit>().goTo(NavTab.trips),
                  child: Text(
                    l10n.tripsSeeAll,
                    style: TextStyle(color: colors.primary, fontSize: 13.sp),
                  ),
                ),
              ],
            ),

            SizedBox(height: 8.h),

            // ── Body ────────────────────────────────────────────
            if (state is TripLoading || state is TripInitial)
              const _TripSkeleton()
            else if (state is TripLoaded && state.todayTrips.isEmpty)
              _EmptyTrips(colors: colors, textTheme: textTheme, l10n: l10n)
            else if (state is TripLoaded)
              _TripList(trips: state.todayTrips.take(5).toList()),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Skeleton
// ─────────────────────────────────────────────────────────────

class _TripSkeleton extends StatefulWidget {
  const _TripSkeleton();

  @override
  State<_TripSkeleton> createState() => _TripSkeletonState();
}

class _TripSkeletonState extends State<_TripSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final shimmer = colors.onSurface.withValues(alpha: _anim.value * 0.15);
        final shimmerDark = colors.onSurface.withValues(alpha: _anim.value * 0.25);
        return AppCard(
          child: Column(
            children: List.generate(3, (i) {
              final isLast = i == 2;
              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    child: Row(
                      children: [
                        // Icon placeholder
                        Container(
                          width: 38.r,
                          height: 38.r,
                          decoration: BoxDecoration(
                            color: shimmer,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        // Text placeholders
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 13.h,
                                width: 120.w,
                                decoration: BoxDecoration(
                                  color: shimmerDark,
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Container(
                                height: 10.h,
                                width: 80.w,
                                decoration: BoxDecoration(
                                  color: shimmer,
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Fare placeholder
                        Container(
                          height: 13.h,
                          width: 52.w,
                          decoration: BoxDecoration(
                            color: shimmerDark,
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                        ),
                      ],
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
            }),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Empty State
// ─────────────────────────────────────────────────────────────

class _EmptyTrips extends StatelessWidget {
  const _EmptyTrips({
    required this.colors,
    required this.textTheme,
    required this.l10n,
  });

  final ColorScheme colors;
  final TextTheme textTheme;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.directions_bus_outlined,
              color: colors.primary.withValues(alpha: 0.5),
              size: 22.r,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.tripsNoTripsToday,
                  style: textTheme.bodyMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Your rides will appear here',
                  style: textTheme.bodySmall!.copyWith(
                    color: colors.onSurface.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Trip List
// ─────────────────────────────────────────────────────────────

class _TripList extends StatelessWidget {
  const _TripList({required this.trips});
  final List<TripHistoryModel> trips;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: trips.asMap().entries.map((entry) {
          return _TripRow(
            trip: entry.value,
            isLast: entry.key == trips.length - 1,
          );
        }).toList(),
      ),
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
    final locale = Localizations.localeOf(context).languageCode;

    final timeStr = DateFormat.jm(locale).format(trip.boardedAt.toLocal());
    final isOnBoard = !trip.isCompleted;

    String subtitle;
    if (isOnBoard) {
      subtitle = timeStr;
    } else if (trip.duration != null) {
      final mins = trip.duration!.inMinutes;
      final distStr = trip.distanceKm != null
          ? ' · ${trip.distanceKm!.toStringAsFixed(1)} km'
          : '';
      subtitle = '$timeStr · ${mins}min$distStr';
    } else {
      subtitle = timeStr;
    }

    return Column(
      children: [
        InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TripDetailScreen(tripId: trip.tripId),
            ),
          ),
          borderRadius: BorderRadius.circular(10.r),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Row(
              children: [
                // ── Icon ──────────────────────────────────────
                Container(
                  width: 38.r,
                  height: 38.r,
                  decoration: BoxDecoration(
                    color: isOnBoard
                        ? colors.primary.withValues(alpha: 0.12)
                        : colors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    isOnBoard
                        ? Icons.directions_bus_rounded
                        : Icons.directions_bus_outlined,
                    color: isOnBoard
                        ? colors.primary
                        : colors.primary.withValues(alpha: 0.6),
                    size: 18.r,
                  ),
                ),

                SizedBox(width: 12.w),

                // ── Title + subtitle ──────────────────────────
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              trip.displayTitle,
                              style: textTheme.bodyMedium!.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colors.onSurface,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isOnBoard) ...[
                            SizedBox(width: 6.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              child: Text(
                                'On board',
                                style: TextStyle(
                                  fontSize: 9.sp,
                                  fontWeight: FontWeight.w700,
                                  color: colors.primary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        subtitle,
                        style: textTheme.bodySmall!.copyWith(
                          color: colors.onSurface.withValues(alpha: 0.45),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Fare ──────────────────────────────────────
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'EGP ${trip.fareCharged.toStringAsFixed(2)}',
                      style: textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16.r,
                      color: colors.onSurface.withValues(alpha: 0.2),
                    ),
                  ],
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