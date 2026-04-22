import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/core/helpers/routing_extensions.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/cubit/notification/cubit/notification_cubit.dart';
import 'package:rider_app/features/skeleton/home_skeleton.dart';
import 'package:rider_app/features/widgets/shared_widgets.dart';
import 'package:rider_app/models/user_model.dart';

// ── Entry point ───────────────────────────────────────────────────────────────

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: BlocListener<AuthCubit, AuthState>(
          listener: (context, state) {
            // Handles logout redirect — no longer buried in a button
            if (state is AuthInitial) {
              context.pushNamedAndRemoveUntil(
                AppRoutes.login,
                predicate: (_) => false,
              );
            }
          },
          child: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) {
              if (state is AuthRestoring || state is AuthLoading) {
                return const HomeViewSkeleton();
              }
              if (state is! AuthSuccess) return const SizedBox.shrink();

              return _HomeContent(user: state.user);
            },
          ),
        ),
      ),
    );
  }
}

// ── Content — layout only, no logic ──────────────────────────────────────────

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingH.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20.h),
          _HomeHeader(user: user),
          SizedBox(height: 24.h),
          _WalletCard(),
          SizedBox(height: 26.h),
          _QuickActionsRow(),
          SizedBox(height: 26.h),
          _TodaysTrips(),
          SizedBox(height: 24.h),
          _FavouriteBusTeaser(),
          SizedBox(height: 30.h),
        ],
      ),
    );
  }
}

// ── Section: Header ───────────────────────────────────────────────────────────

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final notifState = context.watch<NotificationCubit>().state;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left — greeting
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Good morning,',
                style: AppTextStyles.muted.copyWith(fontSize: 13.sp)),
            SizedBox(height: 2.h),
            Text(user.name,
                style: AppTextStyles.heading.copyWith(fontSize: 22.sp)),
          ],
        ),

        // Right — logout + notif + avatar
        Row(
          children: [
            IconButton(
              icon:
                  Icon(Icons.logout, color: AppColors.navyBlue, size: 22.r),
              onPressed: () => context.read<AuthCubit>().logout(),
              // ↑ Just call logout — BlocListener in HomeView handles redirect
            ),
            Stack(
              children: [
                IconButton(
                  icon: Icon(Icons.notifications_none,
                      color: AppColors.navyBlue, size: 26.r),
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.notifs),
                ),
                if (notifState.unreadCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 16.r,
                      height: 16.r,
                      decoration: const BoxDecoration(
                        color: AppColors.danger,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${notifState.unreadCount}',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            GestureDetector(
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.profile),
              child: CircleAvatar(
                radius: 22.r,
                backgroundColor: AppColors.skyBlue,
                child: Text(
                  user.initials,
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Section: Wallet Card ──────────────────────────────────────────────────────

class _WalletCard extends StatelessWidget {
  const _WalletCard();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.wallet),
      child: GradientCard(
        colors: const [AppColors.navyBlue, AppColors.skyBlue],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Wallet Balance',
                style: TextStyle(color: Colors.white70, fontSize: 13.sp)),
            SizedBox(height: 8.h),
            Text('EGP —',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 32.sp,
                  fontWeight: FontWeight.w700,
                )),
            SizedBox(height: 16.h),
            Row(
              children: [
                Icon(Icons.directions_bus,
                    color: Colors.white70, size: 15.r),
                SizedBox(width: 6.w),
                Text('Tap to view details',
                    style:
                        TextStyle(color: Colors.white54, fontSize: 12.sp)),
                const Spacer(),
                Icon(Icons.arrow_forward_ios,
                    color: Colors.white54, size: 12.r),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Section: Quick Actions ────────────────────────────────────────────────────

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: AppTextStyles.sectionTitle),
        SizedBox(height: 14.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _QuickAction(
                icon: Icons.history,
                label: 'History',
                route: AppRoutes.history),
            _QuickAction(
                icon: Icons.swap_horiz,
                label: 'Transfer',
                route: AppRoutes.transfer),
            _QuickAction(
                icon: Icons.favorite,
                label: 'Favorite',
                route: AppRoutes.favorite),
            _QuickAction(
                icon: Icons.person_outline,
                label: 'Profile',
                route: AppRoutes.profile),
          ],
        ),
      ],
    );
  }
}

// ── Section: Today's Trips ────────────────────────────────────────────────────

class _TodaysTrips extends StatelessWidget {
  const _TodaysTrips();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Today's Trips", style: AppTextStyles.sectionTitle),
            TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.history),
              child: Text('See all',
                  style:
                      TextStyle(color: AppColors.skyBlue, fontSize: 13.sp)),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        AppCard(
          child: Row(
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: AppColors.lightBlue.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(Icons.directions_bus_outlined,
                    color: AppColors.navyBlue, size: 22.r),
              ),
              SizedBox(width: 14.w),
              Text('No trips today yet.', style: AppTextStyles.muted),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Section: Favourite Bus Teaser ─────────────────────────────────────────────

class _FavouriteBusTeaser extends StatelessWidget {
  const _FavouriteBusTeaser();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => Navigator.pushNamed(context, AppRoutes.favorite),
      child: Row(
        children: [
          Container(
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              color: AppColors.lightBlue.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child:
                Icon(Icons.star, color: AppColors.navyBlue, size: 26.r),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Favourite Bus', style: AppTextStyles.bodyBold),
                SizedBox(height: 2.h),
                Text('Line 22 — Nasr City ↔ Downtown',
                    style: AppTextStyles.muted),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios,
              color: AppColors.skyBlue, size: 16.r),
        ],
      ),
    );
  }
}


// ── Quick Action Button ───────────────────────────────────────────────────────

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.route,
  });

  final IconData icon;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Column(
        children: [
          Container(
            width: 60.r,
            height: 60.r,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navyBlue.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: AppColors.navyBlue, size: 26.r),
          ),
          SizedBox(height: 6.h),
          Text(label,
              style: TextStyle(
                color: AppColors.navyBlue.withOpacity(0.7),
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              )),
        ],
      ),
    );
  }
}