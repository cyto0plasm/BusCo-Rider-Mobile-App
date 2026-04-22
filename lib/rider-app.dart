import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/core/app_router.dart';
import 'package:rider_app/core/app_theme.dart';
import 'package:rider_app/core/localization/locale_cubit.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/features/Feedback/flash_bar.dart';
import 'package:rider_app/features/auth/auth_widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/l10n/app_localizations.dart';

class RiderApp extends StatelessWidget {
  final Locale initialLocale;
  const RiderApp({required this.initialLocale, super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      builder: (context, child) => BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) => BlocBuilder<AuthCubit, AuthState>(
  builder: (context, authState) {
    if (authState is AuthRestoring) {
      // Show splash/loading — no flash, no wrong screen
      return MaterialApp(
        home: Scaffold(
          backgroundColor: AppColors.navyBlue,
          body: Center(
            child: CircularProgressIndicator(color: AppColors.skyBlue),
          ),
        ),
      );
    }
    return MaterialApp(
      title: 'BusCo Rider',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      initialRoute: authState is AuthSuccess
          ? AppRoutes.home
          : AppRoutes.login,
      onGenerateRoute: AppRouter().generateRoute,
      builder: (context, child) => FlashBar(
        child: Stack(
          children: [
            const AuthBackground(size: Size(375, 812)),
            child ?? const SizedBox(),
          ],
        ),
      ),
    );
  },
),
      ),
    );
  }
}