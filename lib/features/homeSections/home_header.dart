import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/cubit/main/nav_cubit.dart';
import 'package:rider_app/cubit/notification/cubit/notification_cubit.dart';
import 'package:rider_app/l10n/app_localizations.dart';
import 'package:rider_app/models/passenger_model.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.user});

  final PassengerModel user;

String _greeting(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final hour = DateTime.now().hour;

  if (hour < 12) {
    return l10n.homeGreetingMorning;
  }

  if (hour < 17) {
    return l10n.homeGreetingAfternoon;
  }

  return l10n.homeGreetingEvening;
}

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final notifState = context.watch<NotificationCubit>().state;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _greeting(context),
              style: textTheme.bodySmall!.copyWith(
                color: colors.onSurface.withValues(alpha: 0.6),
                fontSize: 13.sp,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              user.name,
              style: textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
              ),
            ),
          ],
        ),

        Row(
          children: [
            // IconButton(
            //   icon: Icon(
            //     Icons.logout,
            //     color: colors.primary,
            //     size: 22.r,
            //   ),
            //   onPressed: () => context.read<AuthCubit>().logout(),
            // ),

            _NotificationButton(unreadCount: notifState.unreadCount),

            SizedBox(width: 8.w),

            // _AvatarButton(initials: user.initials),
          ],
        ),
      ],
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({required this.unreadCount});

  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Stack(
      children: [
        IconButton(
          icon: Icon(
            Icons.notifications_none,
            color: colors.primary,
            size: 26.r,
          ),
          onPressed: () =>
              Navigator.pushNamed(context, AppRoutes.notifs),
        ),

        if (unreadCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              width: 16.r,
              height: 16.r,
              decoration: BoxDecoration(
                color: colors.error,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '$unreadCount',
                style: TextStyle(
                  color: colors.onError,
                  fontSize: 9.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AvatarButton extends StatelessWidget {
  const _AvatarButton({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () =>
          context.read<NavCubit>().goTo(NavTab.profile),

      child: CircleAvatar(
        radius: 22.r,
        backgroundColor: colors.primary,
        child: Text(
          initials,
          style: TextStyle(
            color: colors.onPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 14.sp,
          ),
        ),
      ),
    );
  }
}