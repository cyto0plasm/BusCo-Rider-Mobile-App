import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/features/widgets/lang_switcher.dart';
import '../../core/app_constants.dart';

// ─── App Logo Badge ───────────────────────────────────────────────────────────
/// Top-left brand mark used on all auth screens.
class AppLogoBadge extends StatelessWidget {
  const AppLogoBadge({super.key, this.appName = 'BusCo Rider'});

  final String appName;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 236, 241, 245).withOpacity(0.4),
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                color:      const Color.fromARGB(255, 236, 241, 245).withOpacity(0.4),
                blurRadius: 6,
                offset:     const Offset(0, 4),
              ),
            ],
          ),
         child: ClipRRect(
  borderRadius: BorderRadius.circular(13),
  child: Image.asset(
    'assets/images/logo.png',
    fit: BoxFit.cover,
    
  ),
),
        ),
        const SizedBox(width: 12),
        Text(
          appName,
          style: const TextStyle(
            color:       AppColors.cream,
            fontSize:    22,
            fontWeight:  FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

// ─── Auth Headline ────────────────────────────────────────────────────────────
/// Title + subtitle shown on the dark (navy) top section.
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
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        //  Title + LangSwitcher in one row
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.headingLight.copyWith(
                  fontSize: isKeyboardOpen ? 22.sp : 28.sp,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const LangSwitcher(),
          ],
        ),

        SizedBox(height: isKeyboardOpen ? 4.h : 8.h),

        Text(
          subtitle,
          style: AppTextStyles.subtitleLight.copyWith(
            fontSize: isKeyboardOpen ? 12.sp : 14.sp,
          ),
        ),
      ],
    );
  }
}
// ─── Error Banner ─────────────────────────────────────────────────────────────
/// Displays an inline error message inside form cards.
class AppErrorBanner extends StatelessWidget {
  const AppErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color:        AppColors.danger.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.danger.withOpacity(0.25),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.danger,
            size:  18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color:      AppColors.danger,
                fontSize:   13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Success Banner ───────────────────────────────────────────────────────────
class AppSuccessBanner extends StatelessWidget {
  const AppSuccessBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color:        AppColors.success.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.success.withOpacity(0.25),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            color: AppColors.success,
            size:  18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color:      AppColors.success,
                fontSize:   13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Auth Background ──────────────────────────────────────────────────────────
/// Decorative radial gradient orbs behind all auth screens.
class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key, required this.size});

  final Size size;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top:   -size.width * 0.35,
          right: -size.width * 0.2,
          child: _Orb(
            size:  size.width * 0.75,
            color: AppColors.skyBlue.withOpacity(0.30),
          ),
        ),
        Positioned(
          bottom: size.height * 0.28,
          left:  -size.width * 0.25,
          child: _Orb(
            size:  size.width * 0.6,
            color: AppColors.lightBlue.withOpacity(0.18),
          ),
        ),
        Positioned(
          top:  size.height * 0.12,
          left: 0, right: 0,
          child: Divider(
            color:     Colors.white.withOpacity(0.05),
            thickness: 0.5,
            indent:    28,
            endIndent: 28,
          ),
        ),
      ],
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});
  final double size;
  final Color  color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withOpacity(0)],
        ),
      ),
    );
  }
}

// ─── Divider Row ──────────────────────────────────────────────────────────────
/// Horizontal divider with a centred label — used between buttons.
class AuthDividerRow extends StatelessWidget {
  const AuthDividerRow({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Divider(color: AppColors.navyBlue.withOpacity(0.12)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(label, style: AppTextStyles.caption),
        ),
        Expanded(
          child: Divider(color: AppColors.navyBlue.withOpacity(0.12)),
        ),
      ],
    );
  }
}