import 'package:flutter/material.dart';

// ─── Color Palette ────────────────────────────────────────────────────────────
class AppColors {
  static const Color cream     = Color(0xFFF7F8F0);
  static const Color skyBlue   = Color(0xFF7AAACE);
  static const Color lightBlue = Color(0xFF9CD5FF);
  static const Color navyBlue  = Color(0xFF355872);
  static const Color success   = Color(0xFF4CAF50);
  static const Color danger    = Color(0xFFE05A5A);
  static const Color amber     = Colors.amber;
}

// ─── Routes ───────────────────────────────────────────────────────────────────
class AppRoutes {
  static const String login    = '/';
  static const String home     = '/home';
  static const String wallet   = '/wallet';
  static const String history  = '/history';
  static const String profile  = '/profile';
  static const String transfer = '/transfer';
  static const String notifs   = '/notifs';
  static const String favorite = '/favorite';
}

// ─── Text Styles ──────────────────────────────────────────────────────────────
class AppTextStyles {
  static const TextStyle heading = TextStyle(
    color: AppColors.navyBlue,
    fontSize: 22,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle pageTitle = TextStyle(
    color: AppColors.navyBlue,
    fontSize: 18,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle sectionTitle = TextStyle(
    color: AppColors.navyBlue,
    fontSize: 17,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle bodyBold = TextStyle(
    color: AppColors.navyBlue,
    fontWeight: FontWeight.w600,
    fontSize: 14,
  );

  static TextStyle muted = TextStyle(
    color: AppColors.navyBlue.withOpacity(0.55),
    fontSize: 12,
  );
}
