import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        offset: visible ? Offset.zero : const Offset(0, 1),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: visible ? 1.0 : 0.0,
          child: SizedBox(
            height: 96,
            child: SafeArea(
              top: false,
              bottom: false,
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
                    children: [
                      Expanded(
                        child: Center(
                          child: _NavItem(
                            icon: Icons.home_outlined,
                            activeIcon: Icons.home_rounded,
                            label: l10n.navHome,
                            tab: NavTab.home,
                            currentTab: currentTab,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: _NavItem(
                            icon: Icons.account_balance_wallet_outlined,
                            activeIcon: Icons.account_balance_wallet_rounded,
                            label: l10n.navWallet,
                            tab: NavTab.wallet,
                            currentTab: currentTab,
                          ),
                        ),
                      ),

                     SizedBox(
  width: 64,
  child: Stack(
    clipBehavior: Clip.none,
    alignment: Alignment.center,
    children: [
      Positioned(
        top: -16,
        child: GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            Navigator.pushNamed(context, AppRoutes.scan);
          },
          behavior: HitTestBehavior.opaque,
          child: const _ScanButton(),
        ),
      ),
    ],
  ),
),

                      Expanded(
                        child: Center(
                          child: _NavItem(
                            icon: Icons.access_time_outlined,
                            activeIcon: Icons.access_time_filled,
                            label: l10n.navTrips,
                            tab: NavTab.trips,
                            currentTab: currentTab,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: _NavItem(
                            icon: Icons.person_outline_rounded,
                            activeIcon: Icons.person_rounded,
                            label: l10n.navProfile,
                            tab: NavTab.profile,
                            currentTab: currentTab,
                          ),
                        ),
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
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Icon(
                isActive ? activeIcon : icon,
                key: ValueKey(isActive),
                size: 24,
                color: isActive
                    ? colors.primary
                    : colors.onSurface.withValues(alpha: 0.4),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
              style: TextStyle(
                fontSize: 10,
                height: 1.0,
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
          width: 58,
          height: 58,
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
            size: 26,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'Scan',
          style: TextStyle(
            fontSize: 10,
            height: 1.0,
            fontWeight: FontWeight.w600,
            color: colors.onSurface.withValues(alpha: 0.45),
          ),
        ),
      ],
    );
  }
}