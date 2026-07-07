import 'package:get_it/get_it.dart';
import 'package:rider_app/cubit/bus/bus_cubit.dart';
import 'package:rider_app/cubit/home/home_bootstrap_cubit.dart';
import 'package:rider_app/cubit/location/location_cubit.dart';
import 'package:rider_app/cubit/main/bottom_bar_visibility_cubit.dart';
import 'package:rider_app/cubit/main/text_scale_cubit.dart';
import 'package:rider_app/cubit/scan/scan_cubit.dart';
import 'package:rider_app/cubit/transfer/transfer_cubit.dart';
import 'package:rider_app/cubit/trip/active_trip_cubit.dart';
import 'package:rider_app/cubit/wallet/wallet_fab_cubit.dart';
import 'package:rider_app/repositories/bus_repo.dart';
import 'package:rider_app/repositories/location_repository.dart';
import 'package:rider_app/repositories/notifiction_repo.dart';
import 'package:rider_app/repositories/profile_repo.dart';
import 'package:rider_app/repositories/scan_repo.dart';
import 'package:rider_app/repositories/transfer_repo.dart';
import 'package:rider_app/repositories/trip_repo.dart';
import 'package:rider_app/repositories/wallet_repo.dart';
import 'package:rider_app/services/bus_service.dart';
import 'package:rider_app/services/location_service.dart';
import 'package:rider_app/services/notification_service.dart';
import 'package:rider_app/services/scan_service.dart';
import 'package:rider_app/services/transfer_service.dart';
import 'package:rider_app/services/wallet_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/cubit/main/loader_cubit.dart';
import 'package:rider_app/cubit/main/nav_cubit.dart';
import 'package:rider_app/cubit/main/theme_cubit.dart';
import 'package:rider_app/cubit/feedback/flash_cubit.dart';
import 'package:rider_app/cubit/notification/cubit/notification_cubit.dart';
import 'package:rider_app/cubit/trip/trip_cubit.dart';
import 'package:rider_app/cubit/wallet/wallet_cubit.dart';
import 'package:rider_app/core/localization/locale_cubit.dart';

import 'package:rider_app/services/auth_service.dart';
import 'package:rider_app/services/profile_service.dart';
import 'package:rider_app/services/card_service.dart';

import 'package:rider_app/repositories/auth_repo.dart';
import 'package:rider_app/repositories/card_repo.dart';

import 'package:rider_app/cubit/balance_pin/balance_pin_cubit.dart';
import 'package:rider_app/repositories/balance_pin_repo.dart';
import 'package:rider_app/services/balance_pin_service.dart';

final getIt = GetIt.instance;

void setupDI() {
  // ─── Core ───────────────────────────────────────
  getIt.registerLazySingleton<SupabaseClient>(
    () => Supabase.instance.client,
  );

  // ─── Services ───────────────────────────────────
  getIt.registerLazySingleton<AuthService>(() => AuthService());
  getIt.registerLazySingleton<ProfileService>(() => ProfileService());
  getIt.registerLazySingleton<TripService>(() => TripService());
  getIt.registerLazySingleton<BusService>(() => BusService());
  getIt.registerLazySingleton<WalletService>(() => WalletService());
  getIt.registerLazySingleton<CardService>(
    () => CardService(getIt<CardRepository>()),
  );
  getIt.registerLazySingleton(() => ScanService());

  // ─── Repositories ───────────────────────────────
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepository(getIt<AuthService>()),
  );
  getIt.registerLazySingleton<CardRepository>(() => CardRepository());
  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepository(getIt<ProfileService>()),
  );
  getIt.registerLazySingleton<TripRepository>(
    () => TripRepository(getIt<TripService>()),
  );
  getIt.registerLazySingleton<BusRepository>(
    () => BusRepository(getIt<BusService>()),
  );
  getIt.registerLazySingleton<WalletRepository>(
    () => WalletRepository(getIt<WalletService>()),
  );
getIt.registerLazySingleton(() => LocationService());

getIt.registerLazySingleton(
  () => LocationRepository(getIt<LocationService>(), getIt<BusRepository>()),
);

getIt.registerLazySingleton(
  () => LocationCubit(getIt<LocationRepository>()),
);

getIt.registerLazySingleton(
  () => ScanRepository(getIt<ScanService>()),
);

  // ─── Cubits ─────────────────────────────────────
  getIt.registerLazySingleton(() => LoaderCubit());
  getIt.registerLazySingleton(() => AuthCubit(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => ThemeCubit());
  getIt.registerLazySingleton(() => FlashCubit());
  getIt.registerLazySingleton(() => LocaleCubit());
  getIt.registerLazySingleton(() => TextScaleCubit());
  getIt.registerLazySingleton(() => NavCubit());
  getIt.registerLazySingleton(() => BottomBarVisibilityCubit());
  getIt.registerLazySingleton(() => WalletFabCubit());

 getIt.registerLazySingleton(
  () => HomeBootstrapCubit(
    trips: () => getIt<TripCubit>().loadAllTrips(),
    activeTrip: () => getIt<ActiveTripCubit>().loadActiveTrip(),
    profile: () => getIt<ProfileCubit>().loadProfile(),
    notifications: () async {
      final cubit = getIt<NotificationCubit>();
      await cubit.loadNotifications();
      cubit.subscribeToLive();
    },
  ),
);
  // services
getIt.registerLazySingleton(() => NotificationService());

// repos
getIt.registerLazySingleton(() => NotificationRepository(getIt()));

// cubits
getIt.registerLazySingleton(() => NotificationCubit(getIt(), getIt()));

  getIt.registerLazySingleton(
    () => ProfileCubit(
      getIt<AuthService>(),
      getIt<ProfileRepository>(),
      getIt<CardService>(),
      getIt<LoaderCubit>(),
    ),
  );
 getIt.registerLazySingleton(
  () => TripCubit(getIt<TripRepository>()),
);
  getIt.registerLazySingleton(
    () => BusCubit(getIt<BusRepository>()),
  );
 getIt.registerLazySingleton(
    () => WalletCubit(
      getIt<WalletRepository>(),
      getIt<LoaderCubit>(),
      getIt<ProfileCubit>(),
    ),
  );

  getIt.registerLazySingleton<TransferService>(() => TransferService());
  getIt.registerLazySingleton<TransferRepository>(
    () => TransferRepository(getIt<TransferService>()),
  );
  getIt.registerLazySingleton(
    () => TransferCubit(
      getIt<TransferRepository>(),
      getIt<WalletCubit>(),
      getIt<ProfileCubit>(),
    ),
  );
  
 getIt.registerLazySingleton<BalancePinService>(() => BalancePinService());
  getIt.registerLazySingleton<BalancePinRepository>(
    () => BalancePinRepository(getIt<BalancePinService>()),
  );
  // Factory, not singleton — must be a fresh cubit per screen so it re-locks on navigation
  getIt.registerFactory<BalancePinCubit>(
    () => BalancePinCubit(getIt<BalancePinRepository>()),
  );
  getIt.registerLazySingleton(
    () => ScanCubit(getIt<ScanRepository>()),
  );
  getIt.registerLazySingleton<ActiveTripCubit>(() => ActiveTripCubit(getIt<TripRepository>()));
  
}