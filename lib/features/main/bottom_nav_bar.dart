import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/main/bottom_bar_visibility_cubit.dart';
import 'package:rider_app/cubit/main/nav_cubit.dart';
import 'package:rider_app/l10n/app_localizations.dart';

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final visible = context.watch<BottomBarVisibilityCubit>().state;
    final currentTab = context.watch<NavCubit>().state;
    final colors = Theme.of(context).colorScheme;
final l10n = AppLocalizations.of(context)!;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      height: visible ? 82.h : 0,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: visible ? 1.0 : 0.0,
        child: IgnorePointer(
          ignoring: !visible,
          child: SafeArea(
            top: false,
            child: Material(
              color: Colors.transparent,
              child: Container(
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
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavItem(
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home_rounded,
                      label: l10n.navHome,
                      tab: NavTab.home,
                      currentTab: currentTab,
                    ),
                    _NavItem(
                      icon: Icons.account_balance_wallet_outlined,
                      activeIcon: Icons.account_balance_wallet_rounded,
                      label: l10n.navWallet,
                      tab: NavTab.wallet,
                      currentTab: currentTab,
                    ),

                    // Scan button overflows upward using OverflowBox
                    SizedBox(
                      width: 64.w,
                      height: 82.h,
                      child: OverflowBox(
                        maxHeight: 82.h + 28.h, // lets it visually exceed the bar
                        alignment: Alignment.bottomCenter,
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.pushNamed(context, AppRoutes.scan);
                          },
                          behavior: HitTestBehavior.opaque,
                          child: _ScanButton(),
                        ),
                      ),
                    ),

                    _NavItem(
                      icon: Icons.access_time_outlined,
                      activeIcon: Icons.access_time_filled,
                      label: l10n.navTrips,
                      tab: NavTab.trips,
                      currentTab: currentTab,
                    ),
                    _NavItem(
                      icon: Icons.person_outline_rounded,
                      activeIcon: Icons.person_rounded,
                      label: l10n.navProfile,
                      tab: NavTab.profile,
                      currentTab: currentTab,
                    ),
                  ],
                ),
              ),
            ),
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
      onTap: () {
        HapticFeedback.selectionClick();
        context.read<NavCubit>().goTo(tab);
      },
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64.w,
        height: 82.h,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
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
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 58.r,
          height: 58.r,
          decoration: BoxDecoration(
            color: colors.primary,
            shape: BoxShape.circle,
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkSurface
                  : AppColors.lightSurface,
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.primary.withValues(alpha: 0.3),
                blurRadius: 14,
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
            color: colors.onSurface.withValues(alpha: 0.45),
          ),
        ),
      ],
    );
  }
}