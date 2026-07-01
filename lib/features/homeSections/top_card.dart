import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/core/helpers/routing_extensions.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/location/location_cubit.dart';
import 'package:rider_app/cubit/location/location_state.dart';
import 'package:rider_app/features/widgets/shared_widgets.dart';
import 'package:rider_app/l10n/app_localizations.dart';
import 'package:rider_app/models/nearby_bus_model.dart';
import 'package:rider_app/services/location_service.dart';

class HomeTopCard extends StatelessWidget {
  const HomeTopCard({
    super.key,
    this.onAiAsk,
    this.onBusTap,
  });

  final VoidCallback? onAiAsk;
  final ValueChanged<NearbyBus>? onBusTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header row ──────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.homeWhereAreYou,
                      style: TextStyle(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w800,
                        color: cs.onSurface,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    const _LocationPill(),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              _AiButton(onTap: onAiAsk),
            ],
          ),

          SizedBox(height: 18.h),

          // ── Section label + map link + refresh ───────────────────
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.directions_bus_rounded, size: 11.r, color: cs.primary),
                    SizedBox(width: 4.w),
                    Text(
                      l10n.homeNearbyStops,
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                        color: cs.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => context.pushNamed(AppRoutes.map),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Map',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface.withValues(alpha: 0.4),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 14.r,
                      color: cs.onSurface.withValues(alpha: 0.3),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10.w),
              // ── Continuous spinning refresh ──────────────────────
              BlocBuilder<LocationCubit, LocationState>(
                buildWhen: (p, c) => p.loading != c.loading,
                builder: (context, state) => _SpinningRefresh(
                  isLoading: state.loading,
                  onTap: () => context.read<LocationCubit>().loadLocation(force: true),
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          // ── Bus list or empty/error state ────────────────────────
          BlocBuilder<LocationCubit, LocationState>(
            buildWhen: (p, c) =>
                p.nearbyBuses != c.nearbyBuses ||
                p.loading != c.loading ||
                p.error != c.error,
            builder: (context, state) {
              if (state.loading && state.nearbyBuses.isEmpty) {
                return const _LoadingBuses();
              }
              if (state.error != null && state.nearbyBuses.isEmpty) {
                return _ErrorState(
                  error: state.error!,
                  onRetry: () => context.read<LocationCubit>().loadLocation(force: true),
                );
              }
              if (state.nearbyBuses.isEmpty) {
                return const _EmptyBuses();
              }
              final buses = (List<NearbyBus>.of(state.nearbyBuses)
                    ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters)))
                  .take(6)
                  .toList();
              return _StaggeredBusList(buses: buses, onBusTap: onBusTap);
            },
          ),
        ],
      ),
    );
  }
}

// ── Staggered bus list with entrance animation ─────────────────────────────────

class _StaggeredBusList extends StatefulWidget {
  const _StaggeredBusList({required this.buses, this.onBusTap});
  final List<NearbyBus> buses;
  final ValueChanged<NearbyBus>? onBusTap;

  @override
  State<_StaggeredBusList> createState() => _StaggeredBusListState();
}

class _StaggeredBusListState extends State<_StaggeredBusList>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _fadeAnimations;
  late final List<Animation<Offset>> _slideAnimations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      widget.buses.length,
      (i) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 320),
      ),
    );
    _fadeAnimations = _controllers
        .map((c) => CurvedAnimation(parent: c, curve: Curves.easeOut))
        .toList();
    _slideAnimations = _controllers
        .map((c) => Tween<Offset>(
              begin: const Offset(0.12, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: c, curve: Curves.easeOutCubic)))
        .toList();

    for (var i = 0; i < _controllers.length; i++) {
      Future.delayed(Duration(milliseconds: 50 * i), () {
        if (mounted) _controllers[i].forward();
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 118.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.hardEdge,
        // top/bottom padding so shadow + corners are never clipped
        padding: EdgeInsets.fromLTRB(0, 2.h, 4.w, 4.h),
        itemCount: widget.buses.length,
        separatorBuilder: (_, __) => SizedBox(width: 10.w),
        itemBuilder: (_, i) {
          final bus = widget.buses[i];
          return FadeTransition(
            opacity: _fadeAnimations[i],
            child: SlideTransition(
              position: _slideAnimations[i],
              child: _BusChip(
                bus: bus,
                onTap: () => widget.onBusTap?.call(bus),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Spinning refresh button ────────────────────────────────────────────────────

class _SpinningRefresh extends StatefulWidget {
  const _SpinningRefresh({required this.isLoading, required this.onTap});
  final bool isLoading;
  final VoidCallback onTap;

  @override
  State<_SpinningRefresh> createState() => _SpinningRefreshState();
}

class _SpinningRefreshState extends State<_SpinningRefresh>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void didUpdateWidget(_SpinningRefresh old) {
    super.didUpdateWidget(old);
    if (widget.isLoading && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isLoading) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return IgnorePointer(
      ignoring: widget.isLoading,
      child: GestureDetector(
        onTap: widget.onTap,
        child: RotationTransition(
          turns: _controller,
          child: Icon(
            Icons.refresh_rounded,
            size: 16.r,
            color: cs.onSurface.withValues(alpha: widget.isLoading ? 0.15 : 0.35),
          ),
        ),
      ),
    );
  }
}

// ── Location Pill ──────────────────────────────────────────────────────────────

class _LocationPill extends StatelessWidget {
  const _LocationPill();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<LocationCubit, LocationState>(
      buildWhen: (p, c) =>
          p.address != c.address ||
          p.loading != c.loading ||
          p.error != c.error,
      builder: (context, state) {
        final isError = state.error != null;

        if (state.loading && state.address == null) {
          return const _LocationShimmer();
        }

        final label = isError
            ? _errorLabel(state.error!, l10n)
            : state.address ?? l10n.locationDetecting;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(3.r),
              decoration: BoxDecoration(
                color: isError
                    ? cs.error.withValues(alpha: 0.1)
                    : AppColors.mutedBlue.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isError ? Icons.location_off_rounded : Icons.location_on_rounded,
                size: 10.r,
                color: isError
                    ? cs.error.withValues(alpha: 0.7)
                    : AppColors.mutedBlue,
              ),
            ),
            SizedBox(width: 6.w),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 190.w),
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String _errorLabel(LocationError error, AppLocalizations l10n) {
    return switch (error) {
      LocationError.permissionPermanentlyDenied => l10n.locationOpenSettings,
      LocationError.serviceDisabled => l10n.locationEnableGps,
      LocationError.permissionDenied => l10n.locationPermissionDenied,
      LocationError.timeout => l10n.locationTimeout,
    };
  }
}

// ── Location shimmer (pulse while detecting) ──────────────────────────────────

class _LocationShimmer extends StatefulWidget {
  const _LocationShimmer();

  @override
  State<_LocationShimmer> createState() => _LocationShimmerState();
}

class _LocationShimmerState extends State<_LocationShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        final alpha = 0.06 + _controller.value * 0.10;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16.r,
              height: 16.r,
              decoration: BoxDecoration(
                color: cs.onSurface.withValues(alpha: alpha * 1.5),
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 6.w),
            Container(
              width: 110.w,
              height: 10.h,
              decoration: BoxDecoration(
                color: cs.onSurface.withValues(alpha: alpha),
                borderRadius: BorderRadius.circular(5.r),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── AI Button — with personality ──────────────────────────────────────────────

class _AiButton extends StatefulWidget {
  const _AiButton({this.onTap});
  final VoidCallback? onTap;

  @override
  State<_AiButton> createState() => _AiButtonState();
}

class _AiButtonState extends State<_AiButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    final iconColor = isDark ? Colors.black : Colors.white;
    final bgColor = isDark ? Colors.white : cs.primary;
    final glowColor = isDark ? Colors.white : cs.primary;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, child) {
          // Slow breathing glow effect
          final glow = (math.sin(_controller.value * 2 * math.pi) + 1) / 2;
          return Container(
            width: 52.r,
            height: 52.r,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(15.r),
              boxShadow: [
                BoxShadow(
                  color: glowColor.withValues(alpha: 0.18 + glow * 0.18),
                  blurRadius: 10 + glow * 8,
                  spreadRadius: glow * 2,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: child,
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.auto_awesome_rounded, size: 17.r, color: iconColor),
            SizedBox(height: 2.h),
            Text(
              'Ask AI',
              style: TextStyle(
                fontSize: 8.5.sp,
                fontWeight: FontWeight.w800,
                color: iconColor.withValues(alpha: 0.85),
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Bus Chip ──────────────────────────────────────────────────────────────────

class _BusChip extends StatelessWidget {
  const _BusChip({required this.bus, required this.onTap});

  final NearbyBus bus;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = bus.isStale ? cs.onSurface.withValues(alpha: 0.35) : cs.primary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 138.w,
        // explicit height so content never fights a SizedBox ceiling
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
        decoration: BoxDecoration(
          color: cs.primary.withValues(alpha: 0.045),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: cs.primary.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,  // let column shrink-wrap, not stretch
          children: [
            Row(
              children: [
                Container(
                  width: 26.r,
                  height: 26.r,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(Icons.directions_bus_rounded, size: 14.r, color: color),
                ),
                const Spacer(),
                Container(
                  width: 7.r,
                  height: 7.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: bus.isStale
                        ? cs.onSurface.withValues(alpha: 0.2)
                        : Colors.greenAccent.shade400,
                    boxShadow: bus.isStale
                        ? null
                        : [
                            BoxShadow(
                              color: Colors.greenAccent.withValues(alpha: 0.5),
                              blurRadius: 4,
                            ),
                          ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 9.h),
           Text(
  bus.lineLabel,
  overflow: TextOverflow.ellipsis,
  maxLines: 1,
  style: TextStyle(
    fontSize: 12.5.sp,
    fontWeight: FontWeight.w800,
    color: cs.onSurface,
  ),
),
            SizedBox(height: 2.h),
            Text(
              bus.numberBus,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: TextStyle(
                fontSize: 10.sp,
                color: cs.onSurface.withValues(alpha: 0.4),
              ),
            ),
            SizedBox(height: 7.h),
            Text(
              bus.distanceLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Loading state ──────────────────────────────────────────────────────────────

class _LoadingBuses extends StatefulWidget {
  const _LoadingBuses();

  @override
  State<_LoadingBuses> createState() => _LoadingBusesState();
}

class _LoadingBusesState extends State<_LoadingBuses>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 118.h,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 3,
            separatorBuilder: (_, __) => SizedBox(width: 10.w),
            itemBuilder: (_, i) {
              // Stagger the shimmer phase per card
              final phase = (i / 3);
              final v = ((_controller.value + phase) % 1.0);
              final alpha = 0.04 + v * 0.06;
              return Container(
                width: 138.w,
                decoration: BoxDecoration(
                  color: cs.onSurface.withValues(alpha: alpha),
                  borderRadius: BorderRadius.circular(16.r),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ── Empty state ────────────────────────────────────────────────────────────────

class _EmptyBuses extends StatelessWidget {
  const _EmptyBuses();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 22.h),
      decoration: BoxDecoration(
        color: cs.onSurface.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16.r),
      ),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(
            Icons.directions_bus_outlined,
            size: 24.r,
            color: cs.primary.withValues(alpha: 0.25),
          ),
          SizedBox(height: 6.h),
          Text(
            l10n.homeLookingForStops,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: cs.onSurface.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Error state ────────────────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error, required this.onRetry});
  final LocationError error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    final (icon, message, actionLabel, onAction) = switch (error) {
      LocationError.serviceDisabled => (
          Icons.gps_off_rounded,
          l10n.locationEnableGps,
          l10n.locationOpenSettings,
          Geolocator.openLocationSettings,
        ),
      LocationError.permissionPermanentlyDenied => (
          Icons.location_off_rounded,
          l10n.locationOpenSettings,
          l10n.locationOpenSettings,
          Geolocator.openAppSettings,
        ),
      LocationError.permissionDenied => (
          Icons.location_off_rounded,
          l10n.locationPermissionDenied,
          l10n.tryAgain,
          () async => onRetry(),
        ),
      LocationError.timeout => (
          Icons.gps_not_fixed_rounded,
          l10n.locationTimeout,
          l10n.tryAgain,
          () async => onRetry(),
        ),
    };

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: cs.error.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: cs.error.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20.r, color: cs.error.withValues(alpha: 0.6)),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.sp,
                color: cs.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                color: cs.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}