

// lib/features/widgets/bottom_nav_bar.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/main/bottom_bar_visibility_cubit.dart';
import 'package:rider_app/cubit/main/nav_cubit.dart';

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({super.key});

 @override
Widget build(BuildContext context) {
  final visible = context.watch<BottomBarVisibilityCubit>().state;
  final currentTab = context.watch<NavCubit>().state;
  final colors = Theme.of(context).colorScheme;

  final double barHeight = visible ? 82.h : 0;

  return AnimatedContainer(
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeInOut,
    height: barHeight,
    child: AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: visible ? 1 : 0,
      child: IgnorePointer(
        ignoring: !visible,
        child: SafeArea(
          top: false,
          child: Material(
            color: Colors.transparent,
            child: Container(
              clipBehavior: Clip.none,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkSurface
                    : AppColors.lightSurface,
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

              child: SizedBox(
               height: 72.h,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    
                    // NAV ITEMS
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: SizedBox(
                        height: 72.h,
                        child: Padding(
                          padding: EdgeInsets.only(top: 8.h),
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
                      ),
                    ),

                    // SCAN BUTTON (FULLY INSIDE LAYOUT)
                   Positioned(
          top: -28.h,   // ← overflow above the bar
          child: const _ScanButton(),
        ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}}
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
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60.r,
            height: 60.r,
            decoration: BoxDecoration(
              color: colors.primary,
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.surface,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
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
              color: colors.onSurface.withValues(alpha: 0.45),
            ),
          ),
        ],
      ),
    );
  }
}