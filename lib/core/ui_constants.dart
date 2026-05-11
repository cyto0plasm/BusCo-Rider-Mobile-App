
// ─── Text Styles ──────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';


// ─── Color Palette ────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';

import 'package:flutter/material.dart';

import 'package:flutter/material.dart';

class AppColors {
  // ───────────────────────── BRAND ─────────────────────────
  static const Color dustyBlue = Color(0xFF4A7FA5); // primary
  static const Color mutedBlue = Color(0xFF6A9BBF); // secondary / hover
  static const Color paleBlue  = Color(0xFFB8D4E8); // light tint

  // ───────────────────────── STATUS ────────────────────────
  static const Color success = Color(0xFF5A9E72);
  static const Color danger  = Color(0xFFB94A4A);
  static const Color warning = Color(0xFFCC8A3A);

  // ───────────────────────── LIGHT THEME ───────────────────
  static const Color lightBackground = Color(0xFFF5F3EE); // warm cream
  static const Color lightSurface    = Color(0xFFFFFFFF); // pure white
  static const Color lightCard       = Color(0xFFE8D9C0); // cream card

  static const Color lightText       = Color(0xFF2A3540); // dark slate
  static const Color lightMutedText  = Color(0xFF5A7080); // muted slate

  // ───────────────────────── DARK THEME ────────────────────
  static const Color darkBackground = Color(0xFF141C22); // deep slate
  static const Color darkSurface    = Color(0xFF1E2A34); // lifted slate
  static const Color darkCard       = Color(0xFF263340); // card

  static const Color darkText       = Color(0xFFE8EFF5); // cool off-white
  static const Color darkMutedText  = Color(0xFF7A9AB0); // muted blue-grey

  // ───────────────────────── HELPERS ───────────────────────
  static Color divider(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0x1AFFFFFF)
          : const Color(0x1A2A3540);
}

class AppTextStyles {
  AppTextStyles._();

  static TextStyle heading(BuildContext context) =>
      Theme.of(context).textTheme.headlineSmall!.copyWith(
        fontWeight: FontWeight.w700,
      );

  static TextStyle pageTitle(BuildContext context) =>
      Theme.of(context).textTheme.titleLarge!.copyWith(
        fontWeight: FontWeight.w700,
      );

  static TextStyle sectionTitle(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium!.copyWith(
        fontWeight: FontWeight.w700,
      );

  static TextStyle bodyBold(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
        fontWeight: FontWeight.w600,
      );

  static TextStyle muted(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall!.copyWith(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
      );

  static TextStyle label(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall!.copyWith(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
      );

  static TextStyle caption(BuildContext context) =>
      Theme.of(context).textTheme.labelSmall!.copyWith(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
      );

  static TextStyle buttonText(BuildContext context) =>
      Theme.of(context).textTheme.labelLarge!.copyWith(
        fontWeight: FontWeight.w700,
      );
}
// ─── Dimensions ───────────────────────────────────────────────────────────────
class AppDimens {
  AppDimens._();
 
  static const double radiusInput  = 14.0;
  static const double radiusCard   = 32.0;
  static const double radiusButton = 14.0;
  static const double paddingH     = 16.0;
  static const double paddingV     = 16.0;
  static const double fieldHeight  = 54.0;
  static const double buttonHeight = 54.0;
}