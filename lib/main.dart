import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:rider_app/cubit/home/home_bootstrap_cubit.dart';
import 'package:rider_app/cubit/location/location_cubit.dart';
import 'package:rider_app/cubit/main/bottom_bar_visibility_cubit.dart';
import 'package:rider_app/cubit/scan/scan_cubit.dart';
import 'package:rider_app/cubit/transfer/transfer_cubit.dart';
import 'package:rider_app/cubit/trip/active_trip_cubit.dart';
import 'package:rider_app/cubit/wallet/wallet_fab_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rider_app/core/di.dart';
import 'package:rider_app/core/localization/locale_cubit.dart';
import 'package:rider_app/core/localization/locale_service.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/cubit/bus/bus_cubit.dart';
import 'package:rider_app/cubit/feedback/flash_cubit.dart';
import 'package:rider_app/cubit/main/loader_cubit.dart';
import 'package:rider_app/cubit/main/nav_cubit.dart';
import 'package:rider_app/cubit/main/text_scale_cubit.dart';
import 'package:rider_app/cubit/main/theme_cubit.dart';
import 'package:rider_app/cubit/notification/cubit/notification_cubit.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/cubit/trip/trip_cubit.dart';
import 'package:rider_app/cubit/wallet/wallet_cubit.dart';
import 'package:rider_app/rider-app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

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

  final initialLocale = await LocaleService.resolveLocale();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<AuthCubit>()),
        BlocProvider(create: (_) => getIt<ThemeCubit>()),
        BlocProvider(create: (_) => getIt<LocaleCubit>()),
        BlocProvider(create: (_) => getIt<TextScaleCubit>()),
        BlocProvider(create: (_) => getIt<LoaderCubit>()),
        BlocProvider(create: (_) => getIt<NavCubit>()),
        BlocProvider(create: (_) => getIt<HomeBootstrapCubit>()),
        BlocProvider(create: (_) => getIt<BottomBarVisibilityCubit>()),
        BlocProvider(create: (_) => getIt<FlashCubit>()),
        BlocProvider(create: (_) => getIt<NotificationCubit>()),
        BlocProvider(create: (_) => getIt<ProfileCubit>()),
        BlocProvider(create: (_) => getIt<TripCubit>()),
        BlocProvider(create: (_) => getIt<BusCubit>()),
        BlocProvider(create: (_) => getIt<WalletCubit>()),
        BlocProvider(create: (_) => getIt<TransferCubit>()),
        BlocProvider(create: (_) => getIt<ScanCubit>()),
        BlocProvider(create: (_) => getIt<WalletFabCubit>()),
        BlocProvider.value(value: getIt<ActiveTripCubit>()),
        BlocProvider(create: (_) => getIt<LocationCubit>()),
      ],
      child: RiderApp(initialLocale: initialLocale),
    ),
  );

  // restore session after app is running
  await getIt<AuthCubit>().restoreSession();
}
