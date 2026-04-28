import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/features/widgets/lang_switcher.dart';

// ───────────────────────── AUTH BACKGROUND ─────────────────────────

class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key, required this.size});

  final Size size;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _Orb(
          top: -size.width * 0.35,
          right: -size.width * 0.2,
          size: size.width * 0.75,
          color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.18),
        ),
        _Orb(
          bottom: size.height * 0.28,
          left: -size.width * 0.25,
          size: size.width * 0.60,
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.10), 

        ),
      ],
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({
    this.top,
    this.bottom,
    this.left,
    this.right,
    required this.size,
    required this.color,
  });

  final double? top, bottom, left, right;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── APP LOGO ─────────────────────────

class AppLogoBadge extends StatelessWidget {
  const AppLogoBadge({super.key, this.appName = 'BusCo Rider'});

  final String appName;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        _LogoIcon(),
        const SizedBox(width: 12),
        Text(
          appName,
          style: TextStyle(
           color: Theme.of(context).brightness == Brightness.dark
    ? AppColors.darkText
    : AppColors.lightText,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _LogoIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(13),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Image.asset(
          'assets/images/logo.png',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

// ───────────────────────── AUTH HEADLINE ─────────────────────────

class AuthHeadline extends StatelessWidget {
  const AuthHeadline({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.headlineSmall!.copyWith(
                 color: Theme.of(context).brightness == Brightness.dark
    ? AppColors.darkText
    : AppColors.lightText,
                  fontSize: keyboardOpen ? 22.sp : 28.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const LangSwitcher(),
          ],
        ),
        SizedBox(height: keyboardOpen ? 4.h : 8.h),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall!.copyWith(
           color: (Theme.of(context).brightness == Brightness.dark
    ? AppColors.darkText
    : AppColors.lightText).withValues(alpha: 0.6),
            fontSize: keyboardOpen ? 12.sp : 14.sp,
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── AUTH CARD ─────────────────────────

class AuthCard extends StatelessWidget {
  const AuthCard({
    super.key,
    required this.child,
    this.topPadding = 36,
  });

  final Widget child;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: screenHeight - 260.h,),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(32.r),
          ),
        ),
        padding: EdgeInsets.fromLTRB(
          16.w,
          topPadding.h,
          16.w,
          24.h + bottomInset,
        ),
        child: child,
      ),
    );
  }
}
// ───────────────────────── SCREEN SHELL ─────────────────────────

class AuthScreenShell extends StatelessWidget {
  const AuthScreenShell({
    super.key,
    required this.topContent,
    required this.card,
    this.showBackButton = false,
  });

  final Widget topContent;
  final Widget card;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
     backgroundColor: Theme.of(context).brightness == Brightness.dark
    ? AppColors.darkBackground
    : AppColors.lightBackground,
      body: Stack(
        children: [
          AuthBackground(size: MediaQuery.sizeOf(context)),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         SizedBox(height: 40.h),
            showBackButton ? const _BackButton() : const AppLogoBadge(),
            SizedBox(height: 24.h),
            topContent,
            SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                  card,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.12) : Colors.black.withValues(alpha: 0.08),

              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              color: isDark ? AppColors.darkText : AppColors.lightText,

              size: 20,
            ),
          ),
        ),
        SizedBox(width: 14.w),
        const AppLogoBadge(),
      ],
    );
  }
}

// ───────────────────────── BANNERS ─────────────────────────

class _Banner extends StatelessWidget {
  const _Banner({
    required this.message,
    required this.color,
    required this.icon,
  });

  final String message;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class AppErrorBanner extends StatelessWidget {
  const AppErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: colors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.error.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: colors.error, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: colors.error,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class AuthDividerRow extends StatelessWidget {
  const AuthDividerRow({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: Divider(
            color: colors.onSurface.withValues(alpha: 0.12),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurface.withValues(alpha: 0.6),
                ),
          ),
        ),
        Expanded(
          child: Divider(
            color: colors.onSurface.withValues(alpha: 0.12),
          ),
        ),
      ],
    );
  }
}
class AppSuccessBanner extends StatelessWidget {
  const AppSuccessBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: colors.secondary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.secondary.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline_rounded,
              color: colors.secondary, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: colors.secondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}