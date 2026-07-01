import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/models/active_trip_model.dart';

/// Bottom sheet shown on [MapScreen] while [ActiveTripCubit] reports the
/// passenger is on board a trip. Shows the line, the bus, and the ordered
/// station list with PASSED / CURRENT / UPCOMING status.
class ActiveTripSheet extends StatelessWidget {
  const ActiveTripSheet({
    super.key,
    required this.trip,
    required this.cs,
  });

  final ActiveTripModel trip;
  final ColorScheme cs;

  Color _statusColor(String status) {
    switch (status) {
      case 'PASSED':
        return Colors.grey.shade400;
      case 'CURRENT':
        return Colors.orange.shade600;
      default:
        return cs.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final sortedStops = [...trip.stops]
      ..sort((a, b) => a.stopOrder.compareTo(b.stopOrder));

    return Container(
      constraints: BoxConstraints(maxHeight: 340.h),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: EdgeInsets.only(top: 10.h, bottom: 8.h),
            width: 36.w,
            height: 4,
            decoration: BoxDecoration(
              color: cs.onSurface.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.directions_bus_rounded,
                      color: cs.primary, size: 18.r),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.lineNumber ?? trip.routeName ?? 'Active trip',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                      ),
                      if (trip.busNumber != null)
                        Text(
                          trip.busNumber!,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: cs.onSurface.withValues(alpha: 0.45),
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    'On board',
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.green.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (sortedStops.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 20.h),
              child: Text(
                'Station list unavailable',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: cs.onSurface.withValues(alpha: 0.4),
                ),
              ),
            )
          else
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                itemCount: sortedStops.length,
                itemBuilder: (_, i) {
                  final stop = sortedStops[i];
                  final isLast = i == sortedStops.length - 1;
                  final color = _statusColor(stop.status);
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          if (!isLast)
                            Container(
                              width: 2,
                              height: 28.h,
                              color: cs.onSurface.withValues(alpha: 0.1),
                            ),
                        ],
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 14.h),
                          child: Text(
                            stop.name,
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              fontWeight: stop.status == 'CURRENT'
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: stop.status == 'PASSED'
                                  ? cs.onSurface.withValues(alpha: 0.35)
                                  : cs.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}