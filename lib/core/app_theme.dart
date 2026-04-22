import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rider_app/core/ui_constants.dart';

class AppTheme {
  static ThemeData get light => ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(),
        scaffoldBackgroundColor: AppColors.cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.navyBlue,
          primary: AppColors.navyBlue,
          secondary: AppColors.skyBlue,
          background: AppColors.cream,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.cream,
          elevation: 0,
          iconTheme: const IconThemeData(color: AppColors.navyBlue),
          titleTextStyle: GoogleFonts.poppins(
            color: AppColors.navyBlue,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        useMaterial3: true,
      );
}
