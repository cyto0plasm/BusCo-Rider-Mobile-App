import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/wallet/wallet_cubit.dart';
import 'package:rider_app/cubit/wallet/wallet_state.dart';
import 'package:rider_app/features/trips/trip_detail_screen.dart';
import 'package:rider_app/features/wallet/top_up_screen.dart';
import 'package:rider_app/l10n/app_localizations.dart';
import 'package:rider_app/repositories/wallet_repo.dart';

class WalletTab extends StatefulWidget {
  const WalletTab({super.key});

  @override
  State<WalletTab> createState() => _WalletTabState();
}

class _WalletTabState extends State<WalletTab> {
  @override
  void initState() {
    super.initState();
    context.read<WalletCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: BlocBuilder<WalletCubit, WalletState>(
        builder: (context, state) {
          return CustomScrollView(
            slivers: [
              // ── App Bar ───────────────────────────────────────────────────
              SliverAppBar(
                pinned: true,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                title: Text(
                  l10n.wallet,
                  style: textTheme.titleLarge!
                      .copyWith(fontWeight: FontWeight.w700),
                ),
                actions: [
                  _IconCircleButton(
                    icon: Icons.refresh_rounded,
                    onTap: () => context.read<WalletCubit>().refresh(),
                  ),
                  SizedBox(width: 16.w),
                ],
              ),

              // ── Loading ───────────────────────────────────────────────────
              if (state is WalletLoading)
                SliverToBoxAdapter(child: _WalletSkeleton()),

              // ── Error ─────────────────────────────────────────────────────
              if (state is WalletError)
                SliverFillRemaining(
                  child: _ErrorView(
                    message: state.message,
                    onRetry: () => context.read<WalletCubit>().load(),
                  ),
                ),

              // ── Loaded ────────────────────────────────────────────────────
              if (state is WalletLoaded) ...[
                SliverToBoxAdapter(
                  child: _BalanceCard(data: state.data),
                ),

                SliverToBoxAdapter(
                  child: _SectionHeader(
                    title: l10n.recentTrips,
                    sub: l10n.transactionsCount(state.data.transactions.length),
                  ),
                ),

                if (state.data.transactions.isEmpty)
                  SliverToBoxAdapter(child: _EmptyTransactions()),

                SliverPadding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) =>
                          _TxTile(tx: state.data.transactions[i], index: i),
                      childCount: state.data.transactions.length,
                    ),
                  ),
                ),

                SliverToBoxAdapter(child: SizedBox(height: 100.h)),
              ],
            ],
          );
        },
      ),
    );
  }
}

// ── Balance Card ──────────────────────────────────────────────────────────────

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.data});
  final WalletData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    // Derived stats from transactions
    final now = DateTime.now();
    final thisMonth = data.transactions.where((tx) {
      final local = tx.boardedAt.toLocal();
      return local.year == now.year && local.month == now.month;
    });
    final spentThisMonth =
        thisMonth.fold<double>(0, (sum, tx) => sum + tx.fare);
    final tripsThisMonth = thisMonth.length;

    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
      padding: EdgeInsets.all(22.w),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Balance ──────────────────────────────────────────────────────
          Text(
            l10n.availableBalance,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: colors.onPrimary.withValues(alpha: 0.55),
            ),
          ),
          SizedBox(height: 6.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                data.balance.toStringAsFixed(2),
                style: textTheme.displaySmall!.copyWith(
                  color: colors.onPrimary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.5,
                  height: 1,
                ),
              ),
              SizedBox(width: 6.w),
              Text(
                data.currency,
                style: textTheme.titleSmall!.copyWith(
                  color: colors.onPrimary.withValues(alpha: 0.6),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          // ── Mini stats ───────────────────────────────────────────────────
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: colors.onPrimary.withValues(alpha: 0.15),
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              children: [
                _MiniStat(
                  label: l10n.spentThisMonth,
                  value: 'EGP ${spentThisMonth.toStringAsFixed(2)}',
                  onPrimary: colors.onPrimary,
                ),
                SizedBox(
                  height: 28.h,
                  child: VerticalDivider(
                    width: 32.w,
                    thickness: 0.5,
                    color: colors.onPrimary.withValues(alpha: 0.2),
                  ),
                ),
                _MiniStat(
                  label: l10n.tripsThisMonth,
                  value: '$tripsThisMonth ${tripsThisMonth == 1 ? l10n.tripSingular : l10n.tripPlural}',
                  onPrimary: colors.onPrimary,
                ),
              ],
            ),
          ),

          // ── Top up button ─────────────────────────────────────────────────
          SizedBox(height: 4.h),
          SizedBox(
            width: double.infinity,
            height: 46.h,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TopUpScreen()),
              ),
              icon: Icon(Icons.add_rounded, size: 18.r),
              label:  Text(l10n.topUp),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.onPrimary.withValues(alpha: 0.15),
                foregroundColor: colors.onPrimary,
                elevation: 0,
                shadowColor: Colors.transparent,
                textStyle: textTheme.labelLarge!
                    .copyWith(fontWeight: FontWeight.w600),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13.r),
                  side: BorderSide(
                    color: colors.onPrimary.withValues(alpha: 0.25),
                    width: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.onPrimary,
  });

  final String label;
  final String value;
  final Color onPrimary;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10.sp,
            color: onPrimary.withValues(alpha: 0.55),
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: onPrimary,
          ),
        ),
      ],
    );
  }
}

// ── Section Header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.sub});
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 10.h),
      child: Row(
        children: [
          Text(
            title,
            style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700),
          ),
          const Spacer(),
          Text(
            sub,
            style: textTheme.labelSmall!.copyWith(
              color: colors.onSurface.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Transaction Tile ──────────────────────────────────────────────────────────

class _TxTile extends StatefulWidget {
  const _TxTile({required this.tx, required this.index});
  final WalletTransaction tx;
  final int index;

  @override
  State<_TxTile> createState() => _TxTileState();
}

class _TxTileState extends State<_TxTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    final delay =
        Duration(milliseconds: (widget.index * 40).clamp(0, 280));
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
            begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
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
        child: _TxTileContent(tx: widget.tx),
      ),
    );
  }
}

class _TxTileContent extends StatelessWidget {
  const _TxTileContent({required this.tx});
  final WalletTransaction tx;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fmt = DateFormat('MMM d, h:mm a');
    final isCompleted = tx.status == 'completed';
        final l10n = AppLocalizations.of(context)!;


    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TripDetailScreen(tripId: tx.tripId),
        ),
      ),
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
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
              // ── Left accent bar ──────────────────────────────────────────
              Container(
                width: 3.w,
                color: isCompleted ? AppColors.success : colors.primary,
              ),

              // ── Content ──────────────────────────────────────────────────
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: 12.w, vertical: 12.h),
                  child: Row(
                    children: [
                      // ── Icon ────────────────────────────────────────────
                      Container(
                        width: 38.r,
                        height: 38.r,
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Icon(
                          Icons.directions_bus_rounded,
                          size: 18.r,
                          color: colors.primary,
                        ),
                      ),

                      SizedBox(width: 12.w),

                      // ── Trip info ────────────────────────────────────────
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              l10n.tripNumber(tx.tripId),
                              style: textTheme.bodySmall!.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colors.onSurface,
                                fontSize: 12.sp,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time_rounded,
                                  size: 10.r,
                                  color: colors.onSurface
                                      .withValues(alpha: 0.35),
                                ),
                                SizedBox(width: 3.w),
                                Text(
                                  fmt.format(tx.boardedAt.toLocal()),
                                  style: textTheme.bodySmall!.copyWith(
                                    color: colors.onSurface
                                        .withValues(alpha: 0.4),
                                    fontSize: 10.sp,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // ── Fare + badge ─────────────────────────────────────
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '- ${tx.fare.toStringAsFixed(2)} EGP',
                            style: textTheme.bodySmall!.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.error,
                              fontSize: 12.sp,
                            ),
                          ),
                          SizedBox(height: 5.h),
                          _StatusBadge(isCompleted: isCompleted),
                        ],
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
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isCompleted});

  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: isCompleted
            ? AppColors.success.withValues(alpha: 0.10)
            : colors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        isCompleted ? l10n.done : l10n.active,
        style: TextStyle(
          fontSize: 9.sp,
          fontWeight: FontWeight.w700,
          color: isCompleted ? AppColors.success : colors.primary,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyTransactions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
        final l10n = AppLocalizations.of(context)!;

    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 40.w),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 64.r,
              height: 64.r,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                size: 28.r,
                color: colors.primary.withValues(alpha: 0.35),
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              l10n.noTripsYet,
              style: textTheme.titleSmall!.copyWith(
                color: colors.onSurface.withValues(alpha: 0.45),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              l10n.fareHistoryEmpty,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall!.copyWith(
                color: colors.onSurface.withValues(alpha: 0.3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Error View ────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
        final l10n = AppLocalizations.of(context)!;

    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64.r,
              height: 64.r,
              decoration: BoxDecoration(
                color: colors.error.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: 28.r,
                color: colors.error.withValues(alpha: 0.6),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              l10n.somethingWentWrong,
              style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall!.copyWith(
                color: colors.onSurface.withValues(alpha: 0.45),
                height: 1.4,
              ),
            ),
            SizedBox(height: 20.h),
            TextButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh_rounded, size: 16.r),
              label:  Text(l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Skeleton ──────────────────────────────────────────────────────────────────

class _WalletSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 4.h),
          // Balance card skeleton
          _SkeletonBox(height: 200.h, radius: 22.r),
          SizedBox(height: 20.h),
          _SkeletonBox(height: 14.h, width: 100.w),
          SizedBox(height: 12.h),
          ...List.generate(4, (_) => _SkeletonTile()),
        ],
      ),
    );
  }
}

class _SkeletonTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 64.h,
      margin: EdgeInsets.only(bottom: 8.h),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Row(
          children: [
            _SkeletonBox(height: 38.r, width: 38.r, radius: 10.r),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _SkeletonBox(height: 11.h, width: 80.w),
                  SizedBox(height: 6.h),
                  _SkeletonBox(height: 9.h, width: 120.w),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SkeletonBox(height: 11.h, width: 60.w),
                SizedBox(height: 6.h),
                _SkeletonBox(height: 16.h, width: 36.w, radius: 20.r),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.height,
    this.width,
    this.radius = 4,
  });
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

// ── Icon Circle Button ────────────────────────────────────────────────────────

class _IconCircleButton extends StatelessWidget {
  const _IconCircleButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34.r,
        height: 34.r,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightSurface,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 18.r,
          color: colors.onSurface.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}