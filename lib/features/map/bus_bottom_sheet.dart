import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/features/map/time_utils.dart';
import 'package:rider_app/models/nearby_bus_model.dart';

// ── Public entry points ────────────────────────────────────────────────────────
//
// Use [BusDetailSheet] when a bus is selected.
// Use [NearbyBusList] to show the scrollable chip list.
// Use [EmptyBusSheet] when no buses are found.
//
// All three share [_SheetHandle] and a consistent decoration via [_sheetDecoration].

// ── Sheet decoration helper ────────────────────────────────────────────────────

BoxDecoration _sheetDecoration(ColorScheme cs, {double shadowAlpha = 0.08}) =>
    BoxDecoration(
      color: cs.surface,
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: shadowAlpha),
          blurRadius: 16,
          offset: const Offset(0, -4),
        ),
      ],
    );

// ── Sheet handle ───────────────────────────────────────────────────────────────

class _SheetHandle extends StatelessWidget {
  const _SheetHandle({required this.cs});
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 10.h, bottom: 8.h),
      width: 36.w,
      height: 4,
      decoration: BoxDecoration(
        color: cs.onSurface.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

// ── NearbyBusList ──────────────────────────────────────────────────────────────

class NearbyBusList extends StatelessWidget {
  const NearbyBusList({
    super.key,
    required this.buses,
    required this.onBusTap,
    required this.cs,
  });

  final List<NearbyBus> buses;
  final ValueChanged<NearbyBus> onBusTap;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    if (buses.isEmpty) return EmptyBusSheet(cs: cs);

    return Container(
      decoration: _sheetDecoration(cs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetHandle(cs: cs),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 4.h),
            child: Row(
              children: [
                Text(
                  'Select a bus',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                const Spacer(),
                Text(
                  '${buses.length} nearby',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: cs.onSurface.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 100.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
              itemCount: buses.length,
              separatorBuilder: (_, __) => SizedBox(width: 10.w),
              itemBuilder: (_, i) => _BusChip(
                bus: buses[i],
                cs: cs,
                onTap: () => onBusTap(buses[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── EmptyBusSheet ──────────────────────────────────────────────────────────────

class EmptyBusSheet extends StatelessWidget {
  const EmptyBusSheet({super.key, required this.cs});
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _sheetDecoration(cs, shadowAlpha: 0.05),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetHandle(cs: cs),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.directions_bus_outlined,
                    size: 20.r,
                    color: cs.primary.withValues(alpha: 0.4),
                  ),
                ),
                SizedBox(width: 12.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No buses nearby',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Try again in a moment',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: cs.onSurface.withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── BusDetailSheet ─────────────────────────────────────────────────────────────

class BusDetailSheet extends StatelessWidget {
  const BusDetailSheet({
    super.key,
    required this.bus,
    required this.cs,
    required this.onDismiss,
    required this.onTrack,
  });

  final NearbyBus bus;
  final ColorScheme cs;
  final VoidCallback onDismiss;

  /// Called when the user taps "Track this bus".
  /// The parent is responsible for navigation.
  final VoidCallback onTrack;

  @override
  Widget build(BuildContext context) {
    final color = bus.isStale ? Colors.grey.shade400 : cs.primary;

    return Container(
      decoration: _sheetDecoration(cs, shadowAlpha: 0.10),
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 32.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetHandle(cs: cs),
          _DetailHeader(bus: bus, color: color, cs: cs, onDismiss: onDismiss),
          SizedBox(height: 16.h),
          _DetailTiles(bus: bus, color: color, cs: cs),
          SizedBox(height: 16.h),
          _TrackButton(onTrack: onTrack),
        ],
      ),
    );
  }
}

// ── Detail header ──────────────────────────────────────────────────────────────

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({
    required this.bus,
    required this.color,
    required this.cs,
    required this.onDismiss,
  });

  final NearbyBus bus;
  final Color color;
  final ColorScheme cs;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48.r,
          height: 48.r,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color.withValues(alpha: 0.25), width: 1.5),
          ),
          child: Icon(Icons.directions_bus_rounded, color: color, size: 24.r),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
  bus.lineLabel,
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
  style: TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.w800,
    color: cs.onSurface,
  ),
),
              SizedBox(height: 2.h),
              Text(
                bus.numberBus,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: cs.onSurface.withValues(alpha: 0.45),
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: onDismiss,
          child: Container(
            padding: EdgeInsets.all(6.r),
            decoration: BoxDecoration(
              color: cs.onSurface.withValues(alpha: 0.06),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.close_rounded,
              size: 16.r,
              color: cs.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Detail tiles ───────────────────────────────────────────────────────────────

class _DetailTiles extends StatelessWidget {
  const _DetailTiles({
    required this.bus,
    required this.color,
    required this.cs,
  });

  final NearbyBus bus;
  final Color color;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _InfoTile(
              icon: Icons.straighten_rounded,
              label: 'Distance',
              value: bus.distanceLabel,
              color: color,
              cs: cs,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: _InfoTile(
              icon: bus.isStale
                  ? Icons.cloud_off_rounded
                  : Icons.sensors_rounded,
              label: 'GPS',
              value: bus.isStale ? 'Stale' : 'Live',
              color: bus.isStale ? Colors.grey.shade400 : Colors.green,
              cs: cs,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: _InfoTile(
              icon: Icons.schedule_rounded,
              label: 'Updated',
              value: bus.gpsUpdatedAt != null
                  ? timeAgo(bus.gpsUpdatedAt!)
                  : '—',
              color: color,
              cs: cs,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Info tile ──────────────────────────────────────────────────────────────────

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.cs,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14.r, color: color),
          SizedBox(height: 4.h),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            style: TextStyle(
              fontSize: 10.sp,
              color: cs.onSurface.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Track button ───────────────────────────────────────────────────────────────

class _TrackButton extends StatelessWidget {
  const _TrackButton({required this.onTrack});
  final VoidCallback onTrack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onTrack,
        icon: const Icon(Icons.directions_rounded, size: 18),
        label: const Text('Track this bus'),
        style: FilledButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      ),
    );
  }
}

// ── Bus chip ───────────────────────────────────────────────────────────────────

class _BusChip extends StatelessWidget {
  const _BusChip({
    required this.bus,
    required this.cs,
    required this.onTap,
  });

  final NearbyBus bus;
  final ColorScheme cs;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = bus.isStale ? Colors.grey.shade400 : cs.primary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 130.w,
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: cs.primary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: cs.primary.withValues(alpha: 0.12),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.directions_bus_rounded, size: 14.r, color: color),
                SizedBox(width: 4.w),
                Expanded(
  child: Text(
    bus.lineLabel,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      fontSize: 12.sp,
      fontWeight: FontWeight.w700,
      color: cs.onSurface,
    ),
  ),
),
            ],
            ),
            Text(
              bus.numberBus,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.sp,
                color: cs.onSurface.withValues(alpha: 0.4),
              ),
            ),
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                    child: Text(
                      bus.distanceLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                ),
                if (bus.isStale) ...[
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 10.r,
                    color: cs.onSurface.withValues(alpha: 0.25),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}