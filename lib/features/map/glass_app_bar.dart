import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/cubit/location/location_cubit.dart';
import 'package:rider_app/cubit/location/location_state.dart';

/// A frosted-glass [AppBar] used by [MapScreen].
///
/// Blurs map tiles behind it so the title stays readable regardless of
/// what's scrolled underneath.
class GlassMapAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GlassMapAppBar({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: AppBar(
          backgroundColor: cs.surface.withValues(alpha: 0.75),
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: GestureDetector(
            onTap: onBack,
            child: Container(
              margin: EdgeInsets.all(8.r),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.7),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                size: 20.r,
                color: cs.onSurface,
              ),
            ),
          ),
          title: BlocBuilder<LocationCubit, LocationState>(
            buildWhen: (p, c) =>
                p.nearbyBuses.length != c.nearbyBuses.length ||
                p.loading != c.loading,
            builder: (_, state) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nearby buses',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: state.nearbyBuses.isNotEmpty
                      ? Text(
                          key: const ValueKey('count'),
                          '${state.nearbyBuses.length} found within 2 km',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: cs.onSurface.withValues(alpha: 0.45),
                          ),
                        )
                      : state.loading
                          ? Text(
                              key: const ValueKey('loading'),
                              'Searching nearby…',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: cs.onSurface.withValues(alpha: 0.35),
                              ),
                            )
                          : const SizedBox.shrink(
                              key: ValueKey('empty'),
                            ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}