import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/app_constants.dart';
import 'core/app_theme.dart';
import 'models/user_model.dart';
import 'controllers/auth_controller.dart';
import 'controllers/wallet_controller.dart';
import 'controllers/trip_controller.dart';
import 'controllers/profile_controller.dart';
import 'controllers/notification_controller.dart';
import 'controllers/bus_controller.dart';
import 'views/login_view.dart';
import 'views/home_view.dart';
import 'views/wallet_view.dart';
import 'views/other_views.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const RiderApp());
}

class RiderApp extends StatelessWidget {
  const RiderApp({super.key});

  @override
  Widget build(BuildContext context) {
    final seedUser = User(
      id: 'RW-2024-7812',
      name: 'Ahmed Hassan',
      email: 'ahmed.h@email.com',
      phone: '+20 1012345678',
      walletBalance: 248.50,
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => WalletController(seedUser)),
        ChangeNotifierProvider(create: (_) => TripController()),
        ChangeNotifierProvider(create: (_) => ProfileController(seedUser)),
        ChangeNotifierProvider(create: (_) => NotificationController()),
        ChangeNotifierProvider(create: (_) => BusController()),
      ],
      child: MaterialApp(
        title: 'RideWave',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: AppRoutes.login,
        routes: {
          AppRoutes.login:    (_) => const LoginView(),
          AppRoutes.home:     (_) => const HomeView(),
          AppRoutes.wallet:   (_) => const WalletView(),
          AppRoutes.history:  (_) => const TripHistoryView(),
          AppRoutes.profile:  (_) => const ProfileView(),
          AppRoutes.transfer: (_) => const TransferView(),
          AppRoutes.notifs:   (_) => const NotificationsView(),
          AppRoutes.favorite: (_) => const FavoriteBusView(),
        },
      ),
    );
  }
}
