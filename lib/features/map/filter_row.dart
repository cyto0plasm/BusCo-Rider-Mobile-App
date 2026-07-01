import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/models/nearby_bus_model.dart';

class FilterRow extends StatelessWidget {
  const FilterRow({
    super.key,
    required this.allBuses,
    required this.liveOnly,
    required this.lineFilters,
    required this.onLiveToggle,
    required this.onLineToggle,
    required this.cs,
  });

  final List<NearbyBus> allBuses;
  final bool liveOnly;
  final Set<String> lineFilters;
  final VoidCallback onLiveToggle;
  final ValueChanged<String> onLineToggle;
  final ColorScheme cs;

  @override
@override
Widget build(BuildContext context) {
  final lines = allBuses.map((b) => b.lineLabel).toSet().toList()..sort();

  return SizedBox(
    height: 44.h,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 6.h),
      child: Row(
        children: [
          _Pill(
            label: 'Live only',
            icon: Icons.sensors_rounded,
            active: liveOnly,
            onTap: onLiveToggle,
            cs: cs,
          ),
          ...lines.map(
            (line) => Padding(
              padding: EdgeInsets.only(left: 8.w),
              child: _Pill(
                label: line,
                icon: Icons.route_rounded,
                active: lineFilters.contains(line),
                onTap: () => onLineToggle(line),
                cs: cs,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    required this.cs,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
color: active ? cs.primary : cs.surface.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: active ? cs.primary : cs.outline.withValues(alpha: 0.22),
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x1A000000), blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12.r, color: active ? cs.onPrimary : cs.onSurface.withValues(alpha: 0.55)),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: active ? cs.onPrimary : cs.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}