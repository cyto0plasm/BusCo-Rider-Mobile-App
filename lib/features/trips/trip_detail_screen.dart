import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/models/trip_history_model.dart';

class TripDetailScreen extends StatelessWidget {
  const TripDetailScreen({super.key, required this.trip});

  final TripHistoryModel trip;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18.r),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Trip Details',
          style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Bus badge ──
            Center(
              child: Container(
                width: 72.r,
                height: 72.r,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.directions_bus_rounded,
                  size: 34.r,
                  color: colors.primary,
                ),
              ),
            ),

            SizedBox(height: 12.h),

            Center(
              child: Text(
                trip.displayTitle,
                style: textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.onSurface,
                ),
              ),
            ),

            SizedBox(height: 4.h),

            Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: trip.isCompleted
                      ? AppColors.success.withValues(alpha: 0.12)
                      : colors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  trip.isCompleted ? 'Completed' : 'In Progress',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: trip.isCompleted ? AppColors.success : colors.primary,
                  ),
                ),
              ),
            ),

            SizedBox(height: 28.h),

            // ── Details card ──
            _SectionCard(
              children: [
                _DetailRow(
                  icon: Icons.attach_money_rounded,
                  label: 'Fare Charged',
                  value: 'EGP ${trip.fareCharged.toStringAsFixed(2)}',
                  valueColor: colors.onSurface,
                  bold: true,
                ),
                _Divider(),
                _DetailRow(
                  icon: Icons.login_rounded,
                  label: 'Boarded At',
                  value: _formatDateTime(trip.boardedAt),
                ),
                if (trip.alightedAt != null) ...[
                  _Divider(),
                  _DetailRow(
                    icon: Icons.logout_rounded,
                    label: 'Alighted At',
                    value: _formatDateTime(trip.alightedAt!),
                  ),
                ],
                if (trip.duration != null) ...[
                  _Divider(),
                  _DetailRow(
                    icon: Icons.timer_outlined,
                    label: 'Duration',
                    value: _formatDuration(trip.duration!),
                  ),
                ],
                if (trip.distanceKm != null) ...[
                  _Divider(),
                  _DetailRow(
                    icon: Icons.straighten_rounded,
                    label: 'Distance',
                    value: '${trip.distanceKm!.toStringAsFixed(2)} km',
                  ),
                ],
              ],
            ),

            SizedBox(height: 16.h),

            // ── Trip ID card ──
            _SectionCard(
              children: [
                _DetailRow(
                  icon: Icons.confirmation_number_outlined,
                  label: 'Trip ID',
                  value: '#${trip.tripId}',
                ),
                _Divider(),
                _DetailRow(
                  icon: Icons.credit_card_rounded,
                  label: 'Card ID',
                  value: '#${trip.cardId}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$h:$m — $day/$month/${local.year}';
  }

  String _formatDuration(Duration d) {
    if (d.inHours > 0) return '${d.inHours}h ${d.inMinutes.remainder(60)}m';
    return '${d.inMinutes}m';
  }
}

// ── Section Card ─────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

// ── Detail Row ────────────────────────────────────────────────────────────────

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        children: [
          Icon(icon, size: 18.r, color: colors.primary.withValues(alpha: 0.7)),
          SizedBox(width: 12.w),
          Text(
            label,
            style: textTheme.bodyMedium!.copyWith(
              color: colors.onSurface.withValues(alpha: 0.55),
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: textTheme.bodyMedium!.copyWith(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: valueColor ?? colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 46.w,
      color: AppColors.divider(context),
    );
  }
}