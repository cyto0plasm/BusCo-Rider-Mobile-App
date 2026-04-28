import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:rider_app/app_gate.dart';
import 'package:rider_app/core/app_router.dart';
import 'package:rider_app/core/app_theme.dart';
import 'package:rider_app/core/localization/locale_cubit.dart';
import 'package:rider_app/cubit/main/text_scale_cubit.dart';
import 'package:rider_app/cubit/main/theme_cubit.dart';
import 'package:rider_app/features/Feedback/flash_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/l10n/app_localizations.dart';


class RiderApp extends StatelessWidget {
  final Locale initialLocale;

  const RiderApp({
    required this.initialLocale,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,

      builder: (context, child) {
        return BlocBuilder<LocaleCubit, Locale>(
          builder: (context, locale) {
            return BlocBuilder<ThemeCubit, ThemeMode>(
              builder: (context, themeMode) {
                return BlocBuilder<TextScaleCubit, double>(
                  builder: (context, textScale) {
                    return MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        textScaler: TextScaler.linear(textScale),
                      ),

                      child: MaterialApp(
                        title: 'BusCo Rider',
                        debugShowCheckedModeBanner: false,

                        theme: AppTheme.light,
                        darkTheme: AppTheme.dark,
                        themeMode: themeMode,

                        locale: locale,

                        onGenerateRoute: AppRouter().generateRoute,

                        localizationsDelegates:
                            AppLocalizations.localizationsDelegates,
                        supportedLocales:
                            AppLocalizations.supportedLocales,

                        builder: (context, child) {
                          return FlashBar(child: child!);
                        },

                        // IMPORTANT: keep AppGate here ONLY
                        home: const AppGate(),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}