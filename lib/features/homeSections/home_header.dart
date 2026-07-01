import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/cubit/main/nav_cubit.dart';
import 'package:rider_app/cubit/notification/cubit/notification_cubit.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/l10n/app_localizations.dart';
import 'package:rider_app/models/passenger_model.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.user});

  final PassengerModel user;

  String _greeting(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hour = DateTime.now().hour;

    if (hour < 12) return l10n.homeGreetingMorning;
    if (hour < 17) return l10n.homeGreetingAfternoon;
    return l10n.homeGreetingEvening;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final isLoading = context.watch<ProfileCubit>().state.isProfileLoading;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ───────────────── LOADER SPACE (stable, reserved) ─────────────────
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: isLoading
              ? const LinearProgressIndicator(minHeight: 2)
              : const SizedBox(height: 2),
        ),

        SizedBox(height: 10.h),

        // ───────────────── HEADER CONTENT ─────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _UserInfo(
              greeting: _greeting(context),
              user: user,
            ),
            const _Actions(),
          ],
        ),
      ],
    );
  }
}

class _UserInfo extends StatelessWidget {
  const _UserInfo({
    required this.user,
    required this.greeting,
  });

  final PassengerModel user;
  final String greeting;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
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
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        _NotificationButton(),
        SizedBox(width: 8),
        _AvatarButton(),
      ],
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BlocSelector<NotificationCubit, dynamic, int>(
      selector: (state) => state.unreadCount,
      builder: (context, unreadCount) {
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
      },
    );
  }
}

class _AvatarButton extends StatelessWidget {
  const _AvatarButton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final state = context.watch<ProfileCubit>().state;

    final user = state.user;
    final localPath = state.localImagePath;
    final avatarUrl = user.avatarUrl;

    ImageProvider? imageProvider;

    if (localPath != null && localPath.isNotEmpty) {
      imageProvider = FileImage(File(localPath));
    } else if (avatarUrl != null && avatarUrl.isNotEmpty) {
      imageProvider = NetworkImage(
        '$avatarUrl?t=${DateTime.now().millisecondsSinceEpoch}',
      );
    }

    return GestureDetector(
      onTap: () => context.read<NavCubit>().goTo(NavTab.profile),
      child: CircleAvatar(
        key: ValueKey(localPath ?? avatarUrl),
        radius: 22.r,
        backgroundColor: colors.primary.withValues(alpha: 0.12),
        backgroundImage: imageProvider,
        child: imageProvider == null
            ? Text(
                user.name.isNotEmpty
                    ? user.name[0].toUpperCase()
                    : '?',
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.sp,
                ),
              )
            : null,
      ),
    );
  }
}