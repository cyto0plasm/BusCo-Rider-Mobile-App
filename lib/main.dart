import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/core/di.dart';
import 'package:rider_app/core/localization/locale_cubit.dart';
import 'package:rider_app/core/localization/locale_service.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/cubit/feedback/flash_cubit.dart';
import 'package:rider_app/cubit/notification/cubit/notification_cubit.dart';
import 'package:rider_app/cubit/trip/cubit/trip_cubit.dart';
import 'package:rider_app/cubit/wallet/wallet_cubit.dart';
import 'package:rider_app/rider-app.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {                          // ← add async
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");
   // Supabase first — before anything else
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
  );


  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  setupDI();

  await getIt<AuthCubit>().restoreSession();

  final initialLocale = await LocaleService.resolveLocale();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<AuthCubit>()),  
        BlocProvider(create: (_) => getIt<FlashCubit>()),
        BlocProvider(create: (_) => getIt<LocaleCubit>()),

        BlocProvider(create: (_) => getIt<TripCubit>()),
        BlocProvider(create: (_) => getIt<WalletCubit>()),
        BlocProvider(create: (_) => getIt<NotificationCubit>()),

      ],
      child: RiderApp(initialLocale: initialLocale),       
    ),
  );
}