import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/notification/cubit/notification_cubit.dart';
import 'package:rider_app/l10n/app_localizations.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
 @override
void initState() {
  super.initState();
  context.read<NotificationCubit>()
    ..loadNotifications()
    ..markAllRead();
}

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: _BackButton(),
        title: Text(
          l10n.notificationsTitle,
          style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
        ),
        actions: [
          BlocBuilder<NotificationCubit, NotificationState>(
            builder: (context, state) {
              if (state.notifications.isEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: () => context.read<NotificationCubit>().clearAll(),

                child: Text(
                  l10n.notificationsClearAll,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: colors.onSurface.withValues(alpha: 0.4),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<NotificationCubit, NotificationState>(
        builder: (context, state) {
          if (state.isLoading) {
            return Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.primary,
              ),
            );
          }

          if (state.notifications.isEmpty) {
            return _EmptyState();
          }

          // Group by today / earlier
          final now = DateTime.now();
          final today = state.notifications
              .where((n) => _isToday(n.createdAt, now))
              .toList();
          final earlier = state.notifications
              .where((n) => !_isToday(n.createdAt, now))
              .toList();

          return ListView(
            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 32.h),
            children: [
              if (today.isNotEmpty) ...[
                _SectionLabel(l10n.notificationsToday),
                SizedBox(height: 8.h),
                ...today.map((n) => _NotifTile(notif: n, isDark: isDark)),
                SizedBox(height: 20.h),
              ],
              if (earlier.isNotEmpty) ...[
                _SectionLabel(l10n.notificationsEarlier),
                SizedBox(height: 8.h),
                ...earlier.map((n) => _NotifTile(notif: n, isDark: isDark)),
              ],
            ],
          );
        },
      ),
    );
  }

  bool _isToday(DateTime date, DateTime now) =>
      date.year == now.year &&
      date.month == now.month &&
      date.day == now.day;
}

// ── Back Button (same as TopUpScreen) ─────────────────────────────────────────

class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.only(left: 12.w),
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          width: 34.r,
          height: 34.r,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightSurface,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 15.r,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

// ── Section Label (same as TopUpScreen) ───────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 10.sp,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.35),
      ),
    );
  }
}

// ── Notification Tile ─────────────────────────────────────────────────────────

class _NotifTile extends StatelessWidget {
  const _NotifTile({required this.notif, required this.isDark});

  final AppNotification notif;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: notif.isRead
                ? colors.onSurface.withValues(alpha: 0.08)
                : colors.primary.withValues(alpha: 0.25),
            width: notif.isRead ? 0.5 : 1.0,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon container
            Container(
              width: 38.r,
              height: 38.r,
              decoration: BoxDecoration(
                color: _iconColor(notif.type, colors)
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                _icon(notif.type),
                size: 18.r,
                color: _iconColor(notif.type, colors),
              ),
            ),
            SizedBox(width: 12.w),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notif.title,
                          style: textTheme.bodySmall!.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 13.sp,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                      if (!notif.isRead)
                        Container(
                          width: 7.r,
                          height: 7.r,
                          margin: EdgeInsets.only(left: 6.w, top: 2.h),
                          decoration: BoxDecoration(
                            color: colors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    notif.body,
                    style: textTheme.bodySmall!.copyWith(
                      fontSize: 11.sp,
                      color: colors.onSurface.withValues(alpha: 0.5),
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    _timeAgo(context, notif.createdAt),
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: colors.onSurface.withValues(alpha: 0.3),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _icon(NotificationType type) {
    switch (type) {
      case NotificationType.trip:
        return Icons.directions_bus_rounded;
      case NotificationType.wallet:
        return Icons.account_balance_wallet_outlined;
      case NotificationType.promo:
        return Icons.local_offer_outlined;
      case NotificationType.system:
        return Icons.info_outline_rounded;
    }
  }

  Color _iconColor(NotificationType type, ColorScheme colors) {
    switch (type) {
      case NotificationType.trip:
        return colors.primary;
      case NotificationType.wallet:
        return AppColors.success;
      case NotificationType.promo:
        return AppColors.warning;
      case NotificationType.system:
        return colors.onSurface.withValues(alpha: 0.5);
    }
  }

String _timeAgo(BuildContext context, DateTime date) {
  final l10n = AppLocalizations.of(context)!;

  final diff = DateTime.now().difference(date);

  if (diff.inMinutes < 1) {
    return l10n.notificationsJustNow;
  }

  if (diff.inMinutes < 60) {
    return l10n.notificationsMinutesAgo(diff.inMinutes);
  }

  if (diff.inHours < 24) {
    return l10n.notificationsHoursAgo(diff.inHours);
  }

  return l10n.notificationsDaysAgo(diff.inDays);
}
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64.r,
            height: 64.r,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 30.r,
              color: colors.primary.withValues(alpha: 0.5),
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            l10n.notificationsEmptyTitle,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: colors.onSurface,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            l10n.notificationsEmptySubtitle,
            style: TextStyle(
              fontSize: 12.sp,
              color: colors.onSurface.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }
}