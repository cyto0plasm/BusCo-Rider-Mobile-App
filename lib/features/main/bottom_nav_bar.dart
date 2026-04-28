// lib/features/widgets/bottom_nav_bar.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/main/nav_cubit.dart';

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.visible,
  });

  final ValueNotifier<bool> visible;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: visible,
      builder: (context, isVisible, _) {
        return AnimatedSlide(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          offset: isVisible ? Offset.zero : const Offset(0, 1),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: isVisible ? 1 : 0,
            child: const _BottomBarContent(),
          ),
        );
      },
    );
  }
}

class _BottomBarContent extends StatelessWidget {
  const _BottomBarContent();

  @override
  Widget build(BuildContext context) {
    final currentTab = context.watch<NavCubit>().state;
    final colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
    ? AppColors.darkSurface   // #1E2A34
    : AppColors.lightSurface, // #FFFFFF
        border: Border(
          top: BorderSide(
            color: AppColors.divider(context),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72.h,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavItem(
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home_rounded,
                      label: 'Home',
                      tab: NavTab.home,
                      currentTab: currentTab,
                    ),
                    _NavItem(
                      icon: Icons.confirmation_number_outlined,
                      activeIcon: Icons.confirmation_number,
                      label: 'Tickets',
                      tab: NavTab.tickets,
                      currentTab: currentTab,
                    ),
                    SizedBox(width: 64.w),
                    _NavItem(
                      icon: Icons.access_time_outlined,
                      activeIcon: Icons.access_time_filled,
                      label: 'Trips',
                      tab: NavTab.trips,
                      currentTab: currentTab,
                    ),
                    _NavItem(
                      icon: Icons.person_outline_rounded,
                      activeIcon: Icons.person_rounded,
                      label: 'Profile',
                      tab: NavTab.profile,
                      currentTab: currentTab,
                    ),
                  ],
                ),
              ),
              Positioned(
                top: -20.h,
                left: 0,
                right: 0,
                child: const Center(child: _ScanButton()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.tab,
    required this.currentTab,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final NavTab tab;
  final NavTab currentTab;

  bool get isActive => tab == currentTab;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => context.read<NavCubit>().goTo(tab),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isActive ? activeIcon : icon,
                key: ValueKey(isActive),
                size: 24.r,
                color: isActive
                    ? colors.primary
                    : colors.onSurface.withValues(alpha: 0.4),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight:
                    isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive
                    ? colors.primary
                    : colors.onSurface.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanButton extends StatelessWidget {
  const _ScanButton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.scan),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56.r,
            height: 56.r,
            decoration: BoxDecoration(
              color: colors.primary,
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.surface,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.qr_code_scanner_rounded,
              color: colors.onPrimary,
              size: 26.r,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Scan',
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: colors.onSurface.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }
}

class BottomBarVisibilityController {
  BottomBarVisibilityController({required this.controller}) {
    controller.addListener(_onScroll);
  }

  final ScrollController controller;

  final ValueNotifier<bool> visible = ValueNotifier(true);

  double _lastOffset = 0;

  void _onScroll() {
    if (!controller.hasClients || !controller.position.hasPixels) return;

    final offset = controller.offset;

    if (offset > _lastOffset + 8 && offset > 80) {
      visible.value = false;
    }

    if (offset < _lastOffset - 8) {
      visible.value = true;
    }

    _lastOffset = offset;
  }

  void dispose() {
    controller.removeListener(_onScroll);
    visible.dispose();
  }
}