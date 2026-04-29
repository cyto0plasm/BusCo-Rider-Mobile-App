import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/cubit/trip/trip_cubit.dart';
import 'package:rider_app/cubit/trip/trip_state.dart';
import 'package:rider_app/features/trips/trip_detail_screen.dart';
import 'package:rider_app/models/trip_history_model.dart';

class TripsTab extends StatefulWidget {
  final ScrollController scrollController;
  const TripsTab({super.key, required this.scrollController});

  @override
  State<TripsTab> createState() => _TripsTabState();
}

class _TripsTabState extends State<TripsTab> {
  static const _pageSize = 15;
  int _offset = 0;
  bool _hasMore = true;
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialLoad());
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  Future<void> _initialLoad() async {
    if (!mounted) return;
    _offset = 0;
    _hasMore = true;
    final passenger = context.read<ProfileCubit>().state.user;
    await context.read<TripCubit>().loadAllTrips(
          passenger,
          limit: _pageSize,
          offset: 0,
        );
    if (mounted) {
      setState(() {
        _offset = _pageSize;
        _hasMore =
            context.read<TripCubit>().state.tripHistory.length == _pageSize;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    final passenger = context.read<ProfileCubit>().state.user;
    await context.read<TripCubit>().loadMoreTrips(
          passenger,
          limit: _pageSize,
          offset: _offset,
        );
    if (mounted) {
      final count = context.read<TripCubit>().state.tripHistory.length;
      setState(() {
        _hasMore = count - _offset == _pageSize;
        _offset = count;
        _loadingMore = false;
      });
    }
  }

  void _onScroll() {
    if (!widget.scrollController.hasClients) return;
    final pos = widget.scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _initialLoad,
          child: BlocBuilder<TripCubit, TripState>(
            builder: (context, state) {
              if (state.isLoading && state.tripHistory.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.tripHistory.isEmpty) {
                return _EmptyTrips();
              }

              return CustomScrollView(
                controller: widget.scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // ── Header ──
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 8.h),
                      child: Text(
                        'Trip History',
                        style: textTheme.titleLarge!.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ),

                  // ── Grouped list ──
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) {
                          // inject date headers
                          final trips = state.tripHistory;
                          final items = _buildItems(trips);
                          final item = items[i];

                          if (item is String) {
                            return _DateHeader(label: item);
                          }

                          final trip = item as TripHistoryModel;
                          final isLast = i == items.length - 1 ||
                              items[i + 1] is String;

                          return _TripTile(trip: trip, isLast: isLast);
                        },
                        childCount: _buildItems(state.tripHistory).length,
                      ),
                    ),
                  ),

                  // ── Load more indicator ──
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(20.h),
                      child: _loadingMore
                          ? const Center(child: CircularProgressIndicator())
                          : !_hasMore
                              ? Center(
                                  child: Text(
                                    'All trips loaded',
                                    style: textTheme.bodySmall!.copyWith(
                                      color: colors.onSurface
                                          .withValues(alpha: 0.35),
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// Inserts date header strings between trips from different days
  List<dynamic> _buildItems(List<TripHistoryModel> trips) {
    final items = <dynamic>[];
    String? lastDate;
    for (final trip in trips) {
      final date = _dateLabel(trip.boardedAt);
      if (date != lastDate) {
        items.add(date);
        lastDate = date;
      }
      items.add(trip);
    }
    return items;
  }

  String _dateLabel(DateTime dt) {
    final local = dt.toLocal();
    final now = DateTime.now();
    if (local.year == now.year &&
        local.month == now.month &&
        local.day == now.day) return 'Today';
    if (local.year == now.year &&
        local.month == now.month &&
        local.day == now.day - 1) return 'Yesterday';
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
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
      padding: EdgeInsets.only(top: 20.h, bottom: 8.h, left: 4.w),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: colors.onSurface.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}

// ── Trip Tile ─────────────────────────────────────────────────────────────────

class _TripTile extends StatelessWidget {
  const _TripTile({required this.trip, this.isLast = false});
  final TripHistoryModel trip;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final local = trip.boardedAt.toLocal();
    final timeStr =
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TripDetailScreen(trip: trip)),
      ),
      child: Container(
        margin: EdgeInsets.only(bottom: isLast ? 0 : 8.h),
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(14.r),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Icons.directions_bus_rounded,
                color: colors.primary,
                size: 20.r,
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
                  SizedBox(height: 3.h),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 11.r,
                        color: colors.onSurface.withValues(alpha: 0.4),
                      ),
                      SizedBox(width: 3.w),
                      Text(
                        timeStr,
                        style: textTheme.bodySmall!.copyWith(
                          color: colors.onSurface.withValues(alpha: 0.45),
                        ),
                      ),
                      if (trip.distanceKm != null) ...[
                        SizedBox(width: 10.w),
                        Icon(
                          Icons.straighten_rounded,
                          size: 11.r,
                          color: colors.onSurface.withValues(alpha: 0.4),
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          '${trip.distanceKm!.toStringAsFixed(1)} km',
                          style: textTheme.bodySmall!.copyWith(
                            color: colors.onSurface.withValues(alpha: 0.45),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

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
                SizedBox(height: 4.h),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: trip.isCompleted
                        ? AppColors.success.withValues(alpha: 0.10)
                        : colors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  child: Text(
                    trip.isCompleted ? 'Done' : 'Active',
                    style: TextStyle(
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w600,
                      color: trip.isCompleted
                          ? AppColors.success
                          : colors.primary,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(width: 6.w),
            Icon(
              Icons.chevron_right_rounded,
              size: 16.r,
              color: colors.onSurface.withValues(alpha: 0.2),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyTrips extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.directions_bus_outlined,
            size: 52.r,
            color: colors.primary.withValues(alpha: 0.2),
          ),
          SizedBox(height: 14.h),
          Text(
            'No trips yet',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: colors.onSurface.withValues(alpha: 0.4),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'Your trip history will appear here',
            style: TextStyle(
              fontSize: 13.sp,
              color: colors.onSurface.withValues(alpha: 0.3),
            ),
          ),
        ],
      ),
    );
  }
}