import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/location/location_cubit.dart';   // ← add
import 'package:rider_app/cubit/location/location_state.dart';   // ← add
import 'package:rider_app/features/widgets/shared_widgets.dart';

class HomeTopCard extends StatelessWidget {
  const HomeTopCard({
    super.key,
    // locationText REMOVED — cubit owns this now
    this.nearbyStops = const [],
    this.onAiAsk,
    this.onStopTap,
  });

  final List<BusStop>      nearbyStops;
  final VoidCallback?      onAiAsk;
  final ValueChanged<BusStop>? onStopTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Where are you?',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        color: cs.onSurface,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    const _LocationPill(), // ← no arg
                  ],
                ),
              ),
              SizedBox(width: 10.w),
              _AiButton(onTap: onAiAsk),
            ],
          ),

          SizedBox(height: 16.h),

          // ── Nearby stops section
          Row(
            children: [
              Icon(
                Icons.near_me_rounded,
                size: 13.r,
                color: cs.primary.withValues(alpha: 0.6),
              ),
              SizedBox(width: 5.w),
              Text(
                'NEARBY STOPS',
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: cs.primary.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),

          SizedBox(height: 10.h),

          nearbyStops.isEmpty
              ? _EmptyStops()
              : Column(
                  children: nearbyStops.take(3).map((stop) {
                    return _StopRow(
                      stop: stop,
                      isLast: stop == nearbyStops.take(3).last,
                      onTap: () => onStopTap?.call(stop),
                    );
                  }).toList(),
                ),
        ],
      ),
    );
  }
}

// ── Data model for a stop ─────────────────────────────────────────────────────

class BusStop {
  final String name;
  final String distanceLabel;   // e.g. "120 m"
  final List<IncomingBus> buses;

  const BusStop({
    required this.name,
    required this.distanceLabel,
    this.buses = const [],
  });
}

class IncomingBus {
  final String lineNumber;
  final int etaMinutes; // 0 = arriving now

  const IncomingBus({required this.lineNumber, required this.etaMinutes});
}

// ── Location Pill ─────────────────────────────────────────────────────────────

class _LocationPill extends StatelessWidget {
  const _LocationPill();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return BlocBuilder<LocationCubit, LocationState>(
      builder: (context, state) {
        final String label;
        final double opacity;

        if (state.loading) {
          label   = 'Detecting location…';
          opacity = 0.35;
        } else if (state.error != null) {
          label   = 'Location unavailable';
          opacity = 0.35;
        } else {
          label   = state.address ?? 'Detecting location…';
          opacity = state.address != null ? 0.55 : 0.35;
        }

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Swap to a spinner while loading
            if (state.loading)
              SizedBox(
                width: 12.r,
                height: 12.r,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: AppColors.mutedBlue,
                ),
              )
            else
              Icon(
                state.error != null
                    ? Icons.location_off_rounded
                    : Icons.location_on_rounded,
                size: 12.r,
                color: AppColors.mutedBlue,
              ),
            SizedBox(width: 4.w),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 180.w),
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: cs.onSurface.withValues(alpha: opacity),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
// ── AI Button ─────────────────────────────────────────────────────────────────

class _AiButton extends StatelessWidget {
  const _AiButton({this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        width: 42.r,
        height: 42.r,
        decoration: BoxDecoration(
          color: isDark ? Colors.white : Colors.black,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(
          Icons.auto_awesome_rounded,
          size: 18.r,
          color: isDark ? Colors.black : Colors.white,
        ),
      ),
    );
  }
}

// ── Stop Row ──────────────────────────────────────────────────────────────────

class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.stop,
    required this.onTap,
    this.isLast = false,
  });

  final BusStop  stop;
  final VoidCallback onTap;
  final bool     isLast;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10.r),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: Row(
              children: [
                // Stop icon
                Container(
                  width: 34.r,
                  height: 34.r,
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(9.r),
                  ),
                  child: Icon(
                    Icons.directions_bus_rounded,
                    size: 17.r,
                    color: cs.primary,
                  ),
                ),

                SizedBox(width: 12.w),

                // Stop name + distance
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stop.name,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        stop.distanceLabel,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: cs.onSurface.withValues(alpha: 0.4),
                        ),
                      ),
                    ],
                  ),
                ),

                // Incoming buses ETAs
                if (stop.buses.isNotEmpty)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: stop.buses.take(2).map((bus) {
                      final arriving = bus.etaMinutes == 0;
                      return Padding(
                        padding: EdgeInsets.only(left: 6.w),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 8.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: arriving
                                ? AppColors.success.withValues(alpha: 0.12)
                                : cs.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(7.r),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                bus.lineNumber,
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w800,
                                  color: arriving
                                      ? AppColors.success
                                      : cs.primary,
                                ),
                              ),
                              Text(
                                arriving ? 'Now' : '${bus.etaMinutes}m',
                                style: TextStyle(
                                  fontSize: 9.sp,
                                  fontWeight: FontWeight.w600,
                                  color: arriving
                                      ? AppColors.success
                                      : cs.onSurface.withValues(alpha: 0.45),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                SizedBox(width: 4.w),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16.r,
                  color: cs.onSurface.withValues(alpha: 0.2),
                ),
              ],
            ),
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            thickness: 1,
            indent: 46.w,
            color: AppColors.divider(context),
          ),
      ],
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyStops extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(vertical: 18.h),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.location_searching_rounded,
              size: 26.r, color: cs.primary.withValues(alpha: 0.25)),
          SizedBox(height: 8.h),
          Text(
            'Looking for stops near you…',
            style: TextStyle(
              fontSize: 12.sp,
              color: cs.onSurface.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }
}