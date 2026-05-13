import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/feedback/flash_cubit.dart';
import 'package:rider_app/cubit/main/bottom_bar_visibility_cubit.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/cubit/trip/active_trip_cubit.dart';
import 'package:rider_app/cubit/trip/active_trip_state.dart';
import 'package:rider_app/cubit/trip/trip_cubit.dart';
import 'package:rider_app/cubit/trip/trip_state.dart';
import 'package:rider_app/features/trips/trip_detail_screen.dart';
import 'package:rider_app/l10n/app_localizations.dart';
import 'package:rider_app/models/trip_history_model.dart';
import 'package:intl/intl.dart';

class TripsTab extends StatefulWidget {
  const TripsTab({super.key});

  @override
  State<TripsTab> createState() => _TripsTabState();
}

class _TripsTabState extends State<TripsTab> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialLoad());
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) return;

    // Bottom bar visibility
    final cubit = context.read<BottomBarVisibilityCubit>();
    final direction = _controller.position.userScrollDirection;
    if (direction == ScrollDirection.reverse) {
      cubit.hide();
    } else if (direction == ScrollDirection.forward) {
      cubit.show();
    }

    // Pagination
    final pos = _controller.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _initialLoad() async {
    final passenger = context.read<ProfileCubit>().state.user;
    await context.read<TripCubit>().loadAllTrips();
  }

  Future<void> _loadMore() async {
    final tripCubit = context.read<TripCubit>();
    if (tripCubit.state is! TripLoaded) return;
    if (!(tripCubit.state as TripLoaded).hasMore) return;

    final passenger = context.read<ProfileCubit>().state.user;
    if (passenger == null) return;
    await tripCubit.loadMoreTrips();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<ActiveTripCubit, ActiveTripState>(
      listener: (context, state) {
        if (state is TripAlighted) {
          context.read<FlashCubit>().success(state.message);
        } else if (state is ActiveTripError) {
          context.read<FlashCubit>().error(state.message);
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(l10n.tripHistoryTitle,
              style: AppTextStyles.pageTitle(context)),
          centerTitle: true,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,
        ),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: _initialLoad,
           child: BlocBuilder<TripCubit, TripState>(
  builder: (context, state) {
    if (state is TripError) {
      return _ErrorState(
        message: state.message,
        onRetry: _initialLoad,
      );
    }

    if (state is TripLoaded) {
      if (state.tripHistory.isEmpty) {
        return const _EmptyTrips();
      }

      return _TripListView(
        state: state,
        controller: _controller,
        onLoadMore: _loadMore,
      );
    }

    // ONLY initial/first load shows skeleton
    if (state is TripInitial || state is TripLoading) {
      return const _SkeletonList();
    }

    return const SizedBox.shrink();
  },
),
          ),
        ),
      ),
    );
  }
}

// ── Trip List View ────────────────────────────────────────────────────────────

class _TripListView extends StatelessWidget {
  const _TripListView({
    required this.state,
    required this.controller,
    required this.onLoadMore,
  });

  final TripLoaded state;
  final ScrollController controller;
  final VoidCallback onLoadMore;

  List<dynamic> _buildItems(BuildContext context, List<TripHistoryModel> trips) {
    final items = <dynamic>[];
    String? lastDate;
    for (final trip in trips) {
      final date = _dateLabel(context, trip.boardedAt);
      if (date != lastDate) {
        items.add(date);
        lastDate = date;
      }
      items.add(trip);
    }
    return items;
  }

  String _dateLabel(BuildContext context, DateTime dt) {
    final l10n = AppLocalizations.of(context)!;
    final local = dt.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tripDay = DateTime(local.year, local.month, local.day);
    final diff = today.difference(tripDay).inDays;

    if (diff == 0) return l10n.tripToday;
    if (diff == 1) return l10n.tripYesterday;
    return DateFormat.yMMMd(
      Localizations.localeOf(context).languageCode,
    ).format(local);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = _buildItems(context, state.tripHistory);

    return CustomScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // ── Active trip banner ──────────────────────────────────────────────
        SliverToBoxAdapter(
          child: BlocBuilder<ActiveTripCubit, ActiveTripState>(
            builder: (context, activeState) {
              if (activeState is! ActiveTripLoaded) return const SizedBox.shrink();
              return Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, AppRoutes.activeTrip),
                  child: Container(
                    padding: EdgeInsets.all(14.w),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: AppColors.warning.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.directions_bus_rounded,
                            color: AppColors.warning),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            l10n.activeTripBanner,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // ── Summary stats ───────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: _SummaryStats(trips: state.tripHistory),
        ),

        // ── Trip list ───────────────────────────────────────────────────────
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final item = items[i];

                if (item is String) return _DateHeader(label: item);

                final trip = item as TripHistoryModel;
                final isLast = i == items.length - 1 || items[i + 1] is String;

                return _AnimatedTripTile(
                  trip: trip,
                  isLast: isLast,
                  index: i,
                );
              },
              childCount: items.length,
            ),
          ),
        ),

        // ── Load more / end indicator ───────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 20.h),
            child: state.hasMore
                ? const Center(child: CircularProgressIndicator())
                : Center(
                    child: Text(
                      l10n.tripAllLoaded,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.3),
                      ),
                    ),
                  ),
          ),
        ),

        SliverToBoxAdapter(child: SizedBox(height: 100.h)),
      ],
    );
  }
}

// ── Summary Stats ─────────────────────────────────────────────────────────────

class _SummaryStats extends StatelessWidget {
  const _SummaryStats({required this.trips});
  final List<TripHistoryModel> trips;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final currency = NumberFormat.currency(
      locale: Localizations.localeOf(context).toString(),
      symbol: 'EGP',
    );

    final totalFare = trips.fold<double>(0, (sum, t) => sum + t.fareCharged);
    final completedCount = trips.where((t) => t.isCompleted).length;
    final surfaceColor = isDark ? AppColors.darkCard : AppColors.lightSurface;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 4.h),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              label: l10n.tripTotalTrips,
              value: '${trips.length}',
              sub: '$completedCount ${l10n.tripCompleted}',
              color: colors.primary,
              bg: surfaceColor,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: _StatCard(
              label: l10n.tripTotalSpent,
              value: currency.format(totalFare),
              sub: l10n.tripThisPeriod,
              color: AppColors.success,
              bg: surfaceColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.color,
    required this.bg,
  });

  final String label, value, sub;
  final Color color, bg;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: textTheme.labelSmall!.copyWith(
                color: colors.onSurface.withValues(alpha: 0.45),
                fontSize: 11.sp,
              )),
          SizedBox(height: 4.h),
          Text(value,
              style: textTheme.titleMedium!.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
                fontSize: 18.sp,
              )),
          SizedBox(height: 2.h),
          Text(sub,
              style: textTheme.labelSmall!.copyWith(
                color: colors.onSurface.withValues(alpha: 0.35),
                fontSize: 10.sp,
              )),
        ],
      ),
    );
  }
}

// ── Date Header ───────────────────────────────────────────────────────────────

class _DateHeader extends StatelessWidget {
  const _DateHeader({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(top: 18.h, bottom: 8.h),
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: colors.onSurface.withValues(alpha: 0.35),
              )),
          SizedBox(width: 8.w),
          Expanded(
            child: Divider(
              thickness: 0.5,
              color: colors.onSurface.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Animated Trip Tile ────────────────────────────────────────────────────────

class _AnimatedTripTile extends StatefulWidget {
  const _AnimatedTripTile({
    required this.trip,
    required this.isLast,
    required this.index,
  });

  final TripHistoryModel trip;
  final bool isLast;
  final int index;

  @override
  State<_AnimatedTripTile> createState() => _AnimatedTripTileState();
}

class _AnimatedTripTileState extends State<_AnimatedTripTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    final delay = Duration(milliseconds: (widget.index * 40).clamp(0, 300));
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

    Future.delayed(delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Padding(
          padding: EdgeInsets.only(bottom: widget.isLast ? 0 : 8.h),
          child: _TripTile(trip: widget.trip),
        ),
      ),
    );
  }
}

// ── Trip Tile ─────────────────────────────────────────────────────────────────

class _TripTile extends StatelessWidget {
  const _TripTile({required this.trip});
  final TripHistoryModel trip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = NumberFormat.currency(
      locale: Localizations.localeOf(context).toString(),
      symbol: 'EGP',
    );

    final local = trip.boardedAt.toLocal();
    final timeStr = DateFormat.jm(
      Localizations.localeOf(context).languageCode,
    ).format(local);

    final accentColor = trip.isCompleted ? AppColors.success : colors.primary;

    return GestureDetector(
      onTap: () {
        final activeState = context.read<ActiveTripCubit>().state;
        if (activeState is ActiveTripLoaded) {
          context.read<FlashCubit>().info(l10n.tripFinishCurrentFirst);
          return;
        }
        Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => TripDetailScreen(tripId: trip.tripId),
  ),
);
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(14.r),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 3.w, color: accentColor),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _RouteColumn(accentColor: accentColor),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              trip.displayTitle,
                              style: textTheme.bodySmall!.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colors.onSurface,
                                fontSize: 12.sp,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 10.h),
                            Text(
                              '#${trip.tripId}',
                              style: textTheme.bodySmall!.copyWith(
                                color: colors.onSurface.withValues(alpha: 0.5),
                                fontSize: 12.sp,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            _MetaRow(
                              timeStr: timeStr,
                              distanceKm: trip.distanceKm,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            currency.format(trip.fareCharged),
                            style: textTheme.bodyMedium!.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.onSurface,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          _StatusBadge(
                            isCompleted: trip.isCompleted,
                            completedLabel: l10n.tripDone,
                            activeLabel: l10n.tripActive,
                          ),
                          SizedBox(height: 4.h),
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
            ],
          ),
        ),
      ),
    );
  }
}

// ── Route Column ──────────────────────────────────────────────────────────────

class _RouteColumn extends StatelessWidget {
  const _RouteColumn({required this.accentColor});
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 7.r,
          height: 7.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: accentColor, width: 1.5),
            color: Theme.of(context).scaffoldBackgroundColor,
          ),
        ),
        SizedBox(
          width: 1,
          height: 18.h,
          child: VerticalDivider(
            thickness: 1,
            color: colors.onSurface.withValues(alpha: 0.15),
          ),
        ),
        Container(
          width: 7.r,
          height: 7.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: accentColor,
          ),
        ),
      ],
    );
  }
}

// ── Meta Row ──────────────────────────────────────────────────────────────────

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.timeStr, this.distanceKm});
  final String timeStr;
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final muted = colors.onSurface.withValues(alpha: 0.38);
    final l10n = AppLocalizations.of(context)!;

    return Row(
      children: [
        Icon(Icons.access_time_rounded, size: 10.r, color: muted),
        SizedBox(width: 3.w),
        Text(timeStr, style: TextStyle(fontSize: 10.sp, color: muted)),
        if (distanceKm != null) ...[
          SizedBox(width: 8.w),
          Icon(Icons.straighten_rounded, size: 10.r, color: muted),
          SizedBox(width: 3.w),
          Text(
            '${distanceKm!.toStringAsFixed(1)} ${l10n.km}',
            style: TextStyle(fontSize: 10.sp, color: muted),
          ),
        ],
      ],
    );
  }
}

// ── Status Badge ──────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.isCompleted,
    required this.completedLabel,
    required this.activeLabel,
  });

  final bool isCompleted;
  final String completedLabel, activeLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bgColor = isCompleted
        ? AppColors.success.withValues(alpha: 0.10)
        : colors.primary.withValues(alpha: 0.08);
    final textColor = isCompleted ? AppColors.success : colors.primary;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        isCompleted ? completedLabel : activeLabel,
        style: TextStyle(
          fontSize: 9.sp,
          fontWeight: FontWeight.w700,
          color: textColor,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

// ── Error State ───────────────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded,
                size: 40.r, color: colors.error.withValues(alpha: 0.5)),
            SizedBox(height: 12.h),
            Text(message,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: colors.onSurface.withValues(alpha: 0.5),
                    fontSize: 13.sp)),
            SizedBox(height: 16.h),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

// ── Skeleton + Empty (unchanged) ──────────────────────────────────────────────

class _SkeletonList extends StatelessWidget {
  const _SkeletonList();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(child: _SkeletonBox(height: 70.h)),
              SizedBox(width: 10.w),
              Expanded(child: _SkeletonBox(height: 70.h)),
            ],
          ),
          SizedBox(height: 20.h),
          _SkeletonBox(height: 12.h, width: 60.w),
          SizedBox(height: 10.h),
          ...List.generate(5, (_) => const _SkeletonTile()),
        ],
      ),
    );
  }
}

class _SkeletonTile extends StatelessWidget {
  const _SkeletonTile();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 76.h,
      margin: EdgeInsets.only(bottom: 8.h),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Row(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SkeletonBox(height: 7.r, width: 7.r, radius: 100),
                SizedBox(height: 6.h),
                _SkeletonBox(height: 18.h, width: 2.w),
                SizedBox(height: 6.h),
                _SkeletonBox(height: 7.r, width: 7.r, radius: 100),
              ],
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _SkeletonBox(height: 11.h, width: 120.w),
                  SizedBox(height: 10.h),
                  _SkeletonBox(height: 10.h, width: 90.w),
                  SizedBox(height: 6.h),
                  _SkeletonBox(height: 9.h, width: 70.w),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _SkeletonBox(height: 13.h, width: 60.w),
                _SkeletonBox(height: 18.h, width: 36.w, radius: 20.r),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({required this.height, this.width, this.radius = 4});
  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.black.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _EmptyTrips extends StatelessWidget {
  const _EmptyTrips();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72.r,
              height: 72.r,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.directions_bus_outlined,
                size: 34.r,
                color: colors.primary.withValues(alpha: 0.4),
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              l10n.tripNoTrips,
              textAlign: TextAlign.center,
              style: textTheme.titleSmall!.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.onSurface.withValues(alpha: 0.55),
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              l10n.tripNoTripsSubtitle,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall!.copyWith(
                color: colors.onSurface.withValues(alpha: 0.32),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}