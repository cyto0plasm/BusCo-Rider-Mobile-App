
// ─── Text Styles ──────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';


// ─── Color Palette ────────────────────────────────────────────────────────────
class AppColors {
  // Primary Colors
  static const Color cream     = Color(0xFFF7F8F0);
  static const Color skyBlue   = Color(0xFF7AAACE);
  static const Color lightBlue = Color(0xFF9CD5FF);
  static const Color navyBlue  = Color(0xFF355872);
  static const Color success   = Color(0xFF4CAF50);
  static const Color danger    = Color(0xFFE05A5A);
  static const Color amber     = Colors.amber;
  // inputBg, divider, mutedText, hintText are defined in terms of the above colors
static const Color white      = Color(0xFFFFFFFF);
  static const Color inputBg    = Color(0xFFFFFFFF);
  static       Color divider    = navyBlue.withOpacity(0.10);
  static       Color mutedText  = navyBlue.withOpacity(0.45);
  static       Color hintText   = navyBlue.withOpacity(0.35);
}

 
// ─── Text Styles ──────────────────────────────────────────────────────────────
class AppTextStyles {
  AppTextStyles._();
 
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
 
  static TextStyle label = TextStyle(
    color: AppColors.navyBlue.withOpacity(0.50),
    fontSize: 14,
  );
 
  static TextStyle caption = TextStyle(
    color: AppColors.navyBlue.withOpacity(0.40),
    fontSize: 12,
    height: 1.5,
  );
 
  static const TextStyle buttonText = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
  );
 
  // used on dark (navy) backgrounds
  static const TextStyle headingLight = TextStyle(
    color: AppColors.cream,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: -0.5,
  );
 
  static TextStyle subtitleLight = TextStyle(
    color: AppColors.lightBlue.withOpacity(0.75),
    fontSize: 14,
    height: 1.5,
  );
}
 
// ─── Dimensions ───────────────────────────────────────────────────────────────
class AppDimens {
  AppDimens._();
 
  static const double radiusInput  = 14.0;
  static const double radiusCard   = 32.0;
  static const double radiusButton = 14.0;
  static const double paddingH     = 28.0;
  static const double fieldHeight  = 54.0;
  static const double buttonHeight = 54.0;
}