import 'package:flutter/material.dart';
import 'package:rider_app/core/ui_constants.dart';

class AppTheme {
  static final light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,

    colorScheme: const ColorScheme.light(
      primary:   AppColors.dustyBlue,
      secondary: AppColors.mutedBlue,

      surface:   AppColors.lightSurface,

      onPrimary: Colors.white,
      onSurface: AppColors.lightText,

      error: AppColors.danger,
    ),

    scaffoldBackgroundColor: AppColors.lightBackground,
    dividerColor: const Color(0x1A2A3540),
    fontFamily: 'YourFont',
  );

  static final dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,

    colorScheme: const ColorScheme.dark(
      primary:   AppColors.mutedBlue,
      secondary: AppColors.paleBlue,

      surface:   AppColors.darkSurface,

      onPrimary: Colors.white,
      onSurface: AppColors.darkText,

      error: AppColors.danger,
    ),

    scaffoldBackgroundColor: AppColors.darkBackground,
    dividerColor: const Color(0x1AFFFFFF),
    fontFamily: 'YourFont',
  );
}