import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/feedback/flash_cubit.dart';
import 'package:rider_app/cubit/trip/active_trip_cubit.dart';
import 'package:rider_app/cubit/trip/active_trip_state.dart';

class ActiveTripScreen extends StatefulWidget {
  const ActiveTripScreen({super.key});

  @override
  State<ActiveTripScreen> createState() => _ActiveTripScreenState();
}

class _ActiveTripScreenState extends State<ActiveTripScreen>
    with TickerProviderStateMixin {
  Timer? _elapsedTimer;
  Duration _elapsed = Duration.zero;
  DateTime? _boardedAt;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _startTimer(DateTime boardedAt) {
    if (_elapsedTimer != null) return;
    _boardedAt = boardedAt;
    _elapsed = DateTime.now().difference(boardedAt);
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsed = DateTime.now().difference(_boardedAt!));
    });
  }

  @override
  void dispose() {
    _elapsedTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  String get _elapsedLabel {
    final h = _elapsed.inHours;
    final m = _elapsed.inMinutes % 60;
    final s = _elapsed.inSeconds % 60;
    if (h > 0) return '${h}h ${m.toString().padLeft(2, '0')}m';
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _alight(int historyId) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _AlightSheet(),
    );
    if (confirmed != true || !mounted) return;
    await context.read<ActiveTripCubit>().alight(
          historyId: historyId,
          exitLat: null,
          exitLng: null,
        );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final card = isDark ? AppColors.darkCard : AppColors.lightCard;
    final text = isDark ? AppColors.darkText : AppColors.lightText;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    final divider = AppColors.divider(context);

    return BlocConsumer<ActiveTripCubit, ActiveTripState>(
      listenWhen: (_, s) =>
          s is TripAlighted || s is ActiveTripError || s is NoActiveTrip,
      listener: (context, state) {
        if (state is TripAlighted) {
          HapticFeedback.mediumImpact();
          context.read<FlashCubit>().success('Trip completed — fare deducted.');
          Navigator.pushReplacementNamed(context, AppRoutes.home);
          return;
        }
        if (state is ActiveTripError) {
          context.read<FlashCubit>().error(state.message);
        }
        if (state is NoActiveTrip) {
          Navigator.pushReplacementNamed(context, AppRoutes.home);
        }
      },
      builder: (context, state) {
        // ── Loading ──────────────────────────────────────────────────────
        if (state is ActiveTripInitial || state is ActiveTripLoading) {
          return Scaffold(
            backgroundColor: bg,
            body: const SafeArea(child: Center(child: CircularProgressIndicator())),
          );
        }

        // ── Error ────────────────────────────────────────────────────────
        if (state is ActiveTripError) {
          return Scaffold(
            backgroundColor: bg,
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimens.paddingH),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72, height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.danger.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.error_outline_rounded,
                            size: 36, color: AppColors.danger),
                      ),
                      const SizedBox(height: 20),
                      Text('Something went wrong',
                          style: AppTextStyles.pageTitle(context).copyWith(color: text)),
                      const SizedBox(height: 8),
                      Text(state.message,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.muted(context).copyWith(color: muted)),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: () => context.read<ActiveTripCubit>().loadActiveTrip(),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Try again'),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () =>
                            Navigator.pushReplacementNamed(context, AppRoutes.home),
                        child: Text('Go home', style: TextStyle(color: muted)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        if (state is! ActiveTripLoaded) {
          return Scaffold(
            backgroundColor: bg,
            body: const SafeArea(child: Center(child: CircularProgressIndicator())),
          );
        }

        final trip = state.trip;
        if (trip.boardedAt != null) _startTimer(trip.boardedAt!);

        final routeLabel = [trip.lineNumber, trip.busNumber]
            .where((e) => (e ?? '').trim().isNotEmpty)
            .join(' · ');

        return Scaffold(
          backgroundColor: bg,
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                // ── App Bar ───────────────────────────────────────────────
                SliverAppBar(
                  backgroundColor: bg,
                  elevation: 0,
                  pinned: true,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  title: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: _pulseAnim,
                        builder: (_, __) => Opacity(
                          opacity: _pulseAnim.value,
                          child: Container(
                            width: 8, height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.success, shape: BoxShape.circle),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('On Board',
                          style: AppTextStyles.bodyBold(context).copyWith(color: text)),
                    ],
                  ),
                  centerTitle: false,
                  actions: [
                    Container(
                      margin: const EdgeInsets.only(right: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.success.withOpacity(0.25)),
                      ),
                      child: Text(
                        _elapsedLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.success,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                      AppDimens.paddingH, 8, AppDimens.paddingH, 32),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // ── Route Hero Card ──────────────────────────────────
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isDark
                                ? [AppColors.dustyBlue.withOpacity(0.22), card]
                                : [AppColors.dustyBlue.withOpacity(0.07), Colors.white],
                          ),
                          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                          border: Border.all(color: AppColors.dustyBlue.withOpacity(0.18)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 56, height: 56,
                              decoration: BoxDecoration(
                                color: AppColors.dustyBlue.withOpacity(isDark ? 0.2 : 0.12),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Icon(Icons.directions_bus_rounded,
                                  color: isDark ? AppColors.paleBlue : AppColors.dustyBlue,
                                  size: 28),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("You're riding",
                                      style: AppTextStyles.caption(context).copyWith(color: muted)),
                                  const SizedBox(height: 4),
                                  Text(routeLabel.isEmpty ? 'Active Trip' : routeLabel,
                                      style: AppTextStyles.pageTitle(context)
                                          .copyWith(color: text, fontSize: 20)),
                                  if (trip.driverName != null) ...[
                                    const SizedBox(height: 4),
                                    Row(children: [
                                      Icon(Icons.person_rounded, size: 13, color: muted),
                                      const SizedBox(width: 4),
                                      Text(trip.driverName!,
                                          style: AppTextStyles.caption(context).copyWith(color: muted)),
                                    ]),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      // ── Fare + Balance ───────────────────────────────────
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              isDark: isDark,
                              icon: Icons.receipt_rounded,
                              label: 'Fare',
                              value: '${trip.fare.toStringAsFixed(2)} EGP',
                              accent: AppColors.warning,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatCard(
                              isDark: isDark,
                              icon: Icons.account_balance_wallet_rounded,
                              label: 'Balance',
                              value: '${trip.balanceAfter.toStringAsFixed(2)} EGP',
                              accent: AppColors.success,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // ── Journey Timeline ─────────────────────────────────
                    Container(
  padding: const EdgeInsets.all(20),
  decoration: BoxDecoration(
    color: surface,
    borderRadius: BorderRadius.circular(AppDimens.radiusCard),
    border: Border.all(color: divider),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Route',
              style: AppTextStyles.sectionTitle(context).copyWith(color: text)),
          Text(_elapsedLabel,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.success,
                fontFeatures: const [FontFeature.tabularFigures()],
              )),
        ],
      ),
      const SizedBox(height: 16),
      if (trip.stops.isEmpty)
        _TimelineRow(
          isDark: isDark,
          icon: Icons.more_horiz_rounded,
          label: 'In transit',
          value: trip.nextStop ?? '—',
          active: true,
          isFirst: true,
          isLast: true,
        )
      else
        ...trip.stops.asMap().entries.map((entry) {
          final i = entry.key;
          final stop = entry.value;
          final isPassed = stop.status == 'PASSED';
          final isCurrent = stop.status == 'CURRENT';
          final isFirst = i == 0;
          final isLast = i == trip.stops.length - 1;

          return _MetroStop(
            isDark: isDark,
            name: stop.name,
            isPassed: isPassed,
            isCurrent: isCurrent,
            isFirst: isFirst,
            isLast: isLast,
            passedAt: stop.passedAt,
          );
        }),
    ],
  ),
),
                      const SizedBox(height: 20),

                      // ── Alight Button ────────────────────────────────────
                      SizedBox(
                        height: AppDimens.buttonHeight,
                        child: ElevatedButton.icon(
                          onPressed: () => _alight(trip.historyId),
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('Alight from bus'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.warning,
                            foregroundColor: Colors.black,
                            textStyle: AppTextStyles.buttonText(context),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppDimens.radiusButton),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Center(
                        child: TextButton.icon(
                          onPressed: () {},
                          icon: Icon(Icons.help_outline_rounded, size: 16, color: muted),
                          label: Text('Need help?', style: TextStyle(color: muted)),
                        ),
                      ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

String _fmt(DateTime dt) {
  final local = dt.toLocal();
  return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
}
  String _dash(String? v) {
    final t = v?.trim();
    return (t == null || t.isEmpty) ? '—' : t;
  }
}

// ── Stat Card ──────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.isDark,
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final bool isDark;
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final card = isDark ? AppColors.darkCard : AppColors.lightSurface;
    final text = isDark ? AppColors.darkText : AppColors.lightText;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: AppColors.divider(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 18),
          ),
          const SizedBox(height: 10),
          Text(label, style: AppTextStyles.caption(context).copyWith(color: muted)),
          const SizedBox(height: 2),
          Text(value,
              style: AppTextStyles.bodyBold(context)
                  .copyWith(color: text, fontSize: 15)),
        ],
      ),
    );
  }
}

// ── Timeline Row ───────────────────────────────────────────────────────────────
class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.isDark,
    required this.icon,
    required this.label,
    required this.value,
    required this.active,
    this.isFirst = false,
    this.isLast = false,
  });

  final bool isDark;
  final IconData icon;
  final String label;
  final String value;
  final bool active;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final text = isDark ? AppColors.darkText : AppColors.lightText;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    final accent = active ? AppColors.success : muted;
    final lineColor = active
        ? AppColors.success.withOpacity(0.35)
        : AppColors.divider(context);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                if (!isFirst)
                  Expanded(child: Center(child: Container(width: 2, color: lineColor))),
                Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.12), shape: BoxShape.circle),
                  child: Icon(icon, size: 14, color: accent),
                ),
                if (!isLast)
                  Expanded(child: Center(child: Container(width: 2, color: lineColor))),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label,
                      style: AppTextStyles.label(context)
                          .copyWith(color: active ? text : muted)),
                  Text(value,
                      style: AppTextStyles.bodyBold(context).copyWith(
                        color: active ? text : muted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Alight Sheet ──────────────────────────────────────────────────────────────
class _AlightSheet extends StatelessWidget {
  const _AlightSheet();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final text = isDark ? AppColors.darkText : AppColors.lightText;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    final divider = AppColors.divider(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: divider)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: muted.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            const SizedBox(height: 28),
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.logout_rounded, color: AppColors.warning, size: 30),
            ),
            const SizedBox(height: 16),
            Text('Alight from bus?',
                style: AppTextStyles.pageTitle(context).copyWith(color: text)),
            const SizedBox(height: 8),
            Text(
              'You will be marked as alighted.\nYour fare was already paid at boarding.',

              textAlign: TextAlign.center,
              style: AppTextStyles.muted(context).copyWith(color: muted),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      foregroundColor: text,
                      side: BorderSide(color: divider),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusButton),
                      ),
                    ),
                    child: const Text('Stay on bus'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      backgroundColor: AppColors.warning,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusButton),
                      ),
                    ),
                    child: const Text('Alight',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetroStop extends StatelessWidget {
  const _MetroStop({
    required this.isDark,
    required this.name,
    required this.isPassed,
    required this.isCurrent,
    required this.isFirst,
    required this.isLast,
    this.passedAt,
  });

  final bool isDark;
  final String name;
  final bool isPassed;
  final bool isCurrent;
  final bool isFirst;
  final bool isLast;
  final DateTime? passedAt;

  @override
  Widget build(BuildContext context) {
    final text = isDark ? AppColors.darkText : AppColors.lightText;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;

    final Color dotColor = isPassed
        ? AppColors.success
        : isCurrent
            ? AppColors.warning
            : muted.withOpacity(0.4);

    final Color lineColor = isPassed
        ? AppColors.success.withOpacity(0.5)
        : AppColors.divider(context);

    final Color nameColor = isPassed || isCurrent ? text : muted;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                if (!isFirst)
                  Expanded(
                    child: Center(
                      child: Container(width: 2, color: lineColor),
                    ),
                  ),
                Container(
                  width: isCurrent ? 16 : 12,
                  height: isCurrent ? 16 : 12,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                    border: isCurrent
                        ? Border.all(color: AppColors.warning, width: 2)
                        : null,
                    boxShadow: isCurrent
                        ? [
                            BoxShadow(
                              color: AppColors.warning.withOpacity(0.4),
                              blurRadius: 6,
                              spreadRadius: 2,
                            )
                          ]
                        : null,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Center(
                      child: Container(width: 2, color: lineColor),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      if (isPassed)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Icon(Icons.check_circle_rounded,
                              size: 14, color: AppColors.success),
                        ),
                      if (isCurrent)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Icon(Icons.directions_bus_rounded,
                              size: 14, color: AppColors.warning),
                        ),
                      Text(name,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isCurrent
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: nameColor,
                          )),
                    ],
                  ),
                  if (passedAt != null)
                    Text(
                      '${passedAt!.toLocal().hour.toString().padLeft(2, '0')}:${passedAt!.toLocal().minute.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.success,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}