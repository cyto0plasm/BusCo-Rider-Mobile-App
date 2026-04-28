import 'package:get_it/get_it.dart';
import 'package:rider_app/core/localization/locale_cubit.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/cubit/feedback/flash_cubit.dart';
import 'package:rider_app/cubit/main/loader_cubit.dart';
import 'package:rider_app/cubit/main/nav_cubit.dart';
import 'package:rider_app/cubit/main/theme_cubit.dart';
import 'package:rider_app/cubit/notification/cubit/notification_cubit.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/cubit/trip/cubit/trip_cubit.dart';
import 'package:rider_app/cubit/wallet/wallet_cubit.dart';
import 'package:rider_app/repositories/auth_repo.dart';
import 'package:rider_app/repositories/profile_repo.dart';
import 'package:rider_app/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final getIt = GetIt.instance;
void setupDI(){
// Supabase client
  getIt.registerLazySingleton<SupabaseClient>(
    () => Supabase.instance.client,
  );

  // Service — depends on SupabaseClient
getIt.registerLazySingleton<AuthService>(
  () => AuthService(),
);

    // Repository — depends on AuthService
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepository(getIt<AuthService>()),
  );
  
  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepository(),
  );
  
 // Cubits
 getIt.registerLazySingleton(() => LoaderCubit());
  getIt.registerLazySingleton(() => AuthCubit(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => ThemeCubit());

  getIt.registerLazySingleton(() => FlashCubit());
  getIt.registerLazySingleton(() => LocaleCubit());

  getIt.registerLazySingleton(()=>NavCubit());
  getIt.registerLazySingleton(() => ProfileCubit(getIt<AuthService>(), getIt<ProfileRepository>()));
  getIt.registerLazySingleton(()=>TripCubit());
  getIt.registerLazySingleton(()=>WalletCubit());
  getIt.registerLazySingleton(()=>NotificationCubit());
}