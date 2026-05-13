import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rider_app/core/localization/localization_ext.dart';
import 'package:rider_app/cubit/trip/trip_cubit.dart';
import 'package:rider_app/cubit/trip/trip_state.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/models/trip_history_model.dart';

class TripDetailScreen extends StatefulWidget {
  const TripDetailScreen({super.key, required this.tripId});
  final int tripId;

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TripCubit>().getTripById(widget.tripId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<TripCubit, TripState>(
      builder: (context, state) {
        if (state is TripError) {
          return Scaffold(
            body: Center(child: Text(state.message, style: textTheme.bodyMedium)),
          );
        }

        final loaded = state is TripLoaded ? state : null;
        final t = loaded?.selectedTrip;
        final isLoading = state is TripLoading || loaded == null || t == null;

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
              context.l.tripDetailsTitle,
              style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          body: isLoading
              ? const _TripDetailSkeleton()
              : SingleChildScrollView(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 72.r,
                          height: 72.r,
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.10),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.directions_bus_rounded,
                              size: 34.r, color: colors.primary),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Center(
                        child: Text(
                          t.displayTitle,
                          style: textTheme.titleLarge!
                              .copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Center(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 12.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: t.isCompleted
                                ? AppColors.success.withValues(alpha: 0.12)
                                : colors.primary.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            t.isCompleted
                                ? context.l.tripStatusCompleted
                                : context.l.tripStatusInProgress,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: t.isCompleted
                                  ? AppColors.success
                                  : colors.primary,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 28.h),
                      _SectionCard(
                        children: [
                          _DetailRow(
                            icon: Icons.attach_money_rounded,
                            label: context.l.tripFareCharged,
                            value: 'EGP ${t.fareCharged.toStringAsFixed(2)}',
                            bold: true,
                          ),
                          _Divider(),
                          _DetailRow(
                            icon: Icons.login_rounded,
                            label: context.l.tripBoardedAt,
                            value: _formatDateTime(t.boardedAt, context),
                          ),
                          if (t.alightedAt != null) ...[
                            _Divider(),
                            _DetailRow(
                              icon: Icons.logout_rounded,
                              label: context.l.tripAlightedAt,
                              value: _formatDateTime(t.alightedAt!, context),
                            ),
                          ],
                          if (t.duration != null) ...[
                            _Divider(),
                            _DetailRow(
                              icon: Icons.timer_outlined,
                              label: context.l.tripDuration,
                              value: _formatDuration(t.duration!, context),
                            ),
                          ],
                          if (t.distanceKm != null) ...[
                            _Divider(),
                            _DetailRow(
                              icon: Icons.straighten_rounded,
                              label: context.l.tripDistance,
                              value: '${t.distanceKm!.toStringAsFixed(2)} km',
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 16.h),
                      _SectionCard(
                        children: [
                          _DetailRow(
                            icon: Icons.confirmation_number_outlined,
                            label: context.l.tripId,
                            value: '#${t.tripId}',
                          ),
                          _Divider(),
                          _DetailRow(
                            icon: Icons.credit_card_rounded,
                            label: context.l.tripCardId,
                            value: '#${t.cardId}',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  String _formatDateTime(DateTime dt, BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.yMMMd(locale).add_Hm().format(dt.toLocal());
  }

  String _formatDuration(Duration d, BuildContext context) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final locale = Localizations.localeOf(context).languageCode;
    if (locale == 'ar') {
      if (hours > 0) return '$hours س $minutes د';
      return '$minutes د';
    }
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }
}

// ─────────────────────────────────────────────────────────────
// Skeleton
// ─────────────────────────────────────────────────────────────

class _TripDetailSkeleton extends StatefulWidget {
  const _TripDetailSkeleton();

  @override
  State<_TripDetailSkeleton> createState() => _TripDetailSkeletonState();
}

class _TripDetailSkeletonState extends State<_TripDetailSkeleton>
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
        final s = colors.onSurface.withValues(alpha: _anim.value * 0.12);
        final sd = colors.onSurface.withValues(alpha: _anim.value * 0.22);

        Widget box(double w, double h, {double radius = 8}) => Container(
              width: w,
              height: h,
              decoration: BoxDecoration(
                color: sd,
                borderRadius: BorderRadius.circular(radius.r),
              ),
            );

        Widget row(double labelW, double valueW) => Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Row(
                children: [
                  box(18.r, 18.r, radius: 4),
                  SizedBox(width: 12.w),
                  box(labelW, 12),
                  const Spacer(),
                  box(valueW, 12),
                ],
              ),
            );

        final isDark = Theme.of(context).brightness == Brightness.dark;
        final cardColor = isDark ? AppColors.darkCard : AppColors.lightSurface;

        return SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            children: [
              // Circle icon
              Container(
                width: 72.r,
                height: 72.r,
                decoration: BoxDecoration(color: s, shape: BoxShape.circle),
              ),
              SizedBox(height: 12.h),
              box(140.w, 18),
              SizedBox(height: 8.h),
              box(80.w, 24, radius: 20),
              SizedBox(height: 28.h),

              // Card 1 — fare + times
              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  children: [
                    row(60.w, 80.w),
                    Divider(height: 1, thickness: 1, indent: 46.w,
                        color: AppColors.divider(context)),
                    row(70.w, 110.w),
                    Divider(height: 1, thickness: 1, indent: 46.w,
                        color: AppColors.divider(context)),
                    row(70.w, 110.w),
                    Divider(height: 1, thickness: 1, indent: 46.w,
                        color: AppColors.divider(context)),
                    row(50.w, 40.w),
                  ],
                ),
              ),

              SizedBox(height: 16.h),

              // Card 2 — ids
              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  children: [
                    row(50.w, 40.w),
                    Divider(height: 1, thickness: 1, indent: 46.w,
                        color: AppColors.divider(context)),
                    row(60.w, 40.w),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Shared Components
// ─────────────────────────────────────────────────────────────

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