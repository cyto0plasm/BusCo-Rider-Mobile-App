import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rider_app/views/widgets/shared_widgets.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/trip_controller.dart';
import '../../controllers/wallet_controller.dart';
import '../../controllers/notification_controller.dart';
import '../../models/trip_model.dart';
import '../../core/app_constants.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final user     = context.watch<AuthController>().currentUser;
    final trips    = context.watch<TripController>();
    final wallet   = context.watch<WalletController>();
    final notifCtrl = context.watch<NotificationController>();

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildHeader(context, user?.name ?? '', notifCtrl.unreadCount),
              const SizedBox(height: 24),
              _buildWalletCard(context, wallet.balance, trips.todayCount),
              const SizedBox(height: 24),
              const Text('Quick Actions', style: AppTextStyles.sectionTitle),
              const SizedBox(height: 14),
              _buildQuickActions(context),
              const SizedBox(height: 26),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Today's Trips", style: AppTextStyles.sectionTitle),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.history),
                    child: const Text('See all', style: TextStyle(color: AppColors.skyBlue)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...trips.todayTrips.map((t) => _TripTile(trip: t)),
              const SizedBox(height: 20),
              _buildFavoriteBusTeaser(context),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String name, int unreadCount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Good morning,', style: TextStyle(color: AppColors.navyBlue.withOpacity(0.55), fontSize: 14)),
          Text(name, style: AppTextStyles.heading),
        ]),
        Row(children: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none, color: AppColors.navyBlue, size: 26),
                onPressed: () => Navigator.pushNamed(context, AppRoutes.notifs),
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 8, top: 8,
                  child: Container(
                    width: 16, height: 16,
                    decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Text('$unreadCount', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                  ),
                ),
            ],
          ),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
            child: CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.skyBlue,
              child: Text(
                context.read<AuthController>().currentUser?.initials ?? 'U',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ]),
      ],
    );
  }

  Widget _buildWalletCard(BuildContext context, double balance, int todayTrips) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.wallet),
      child: GradientCard(
        colors: const [AppColors.navyBlue, AppColors.skyBlue],
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Wallet Balance', style: TextStyle(color: Colors.white70, fontSize: 14)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
              child: const Text('Active', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ]),
          const SizedBox(height: 10),
          Text('EGP ${balance.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w700)),
          const SizedBox(height: 18),
          Row(children: [
            const Icon(Icons.directions_bus, color: Colors.white70, size: 16),
            const SizedBox(width: 6),
            Text('$todayTrips trips today', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
            const Spacer(),
            const Text('Tap to view details', style: TextStyle(color: Colors.white54, fontSize: 12)),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 12),
          ]),
        ]),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _QuickAction(icon: Icons.history,      label: 'History',  route: AppRoutes.history),
        _QuickAction(icon: Icons.swap_horiz,   label: 'Transfer', route: AppRoutes.transfer),
        _QuickAction(icon: Icons.favorite,     label: 'Favorite', route: AppRoutes.favorite),
        _QuickAction(icon: Icons.person_outline, label: 'Profile', route: AppRoutes.profile),
      ],
    );
  }

  Widget _buildFavoriteBusTeaser(BuildContext context) {
    return AppCard(
      onTap: () => Navigator.pushNamed(context, AppRoutes.favorite),
      child: Row(children: [
        Container(
          width: 48, height: 48,
          decoration: BoxDecoration(color: AppColors.lightBlue.withOpacity(0.3), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.star, color: AppColors.navyBlue, size: 26),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Favorite Bus', style: AppTextStyles.bodyBold),
          Text('Line 22 — Nasr City ↔ Downtown', style: AppTextStyles.muted),
        ])),
        const Icon(Icons.arrow_forward_ios, color: AppColors.skyBlue, size: 16),
      ]),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;

  const _QuickAction({required this.icon, required this.label, required this.route});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Column(children: [
        Container(
          width: 60, height: 60,
          decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: AppColors.navyBlue.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Icon(icon, color: AppColors.navyBlue, size: 28),
        ),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(color: AppColors.navyBlue.withOpacity(0.7), fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class _TripTile extends StatelessWidget {
  final Trip trip;
  const _TripTile({required this.trip});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(color: AppColors.lightBlue.withOpacity(0.25), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.directions_bus, color: AppColors.navyBlue, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${trip.bus} · ${trip.line}', style: AppTextStyles.bodyBold),
          const SizedBox(height: 2),
          Text('${trip.from} → ${trip.to}', style: AppTextStyles.muted),
          const SizedBox(height: 2),
          Text('${trip.time} · ${trip.driver}', style: TextStyle(color: AppColors.navyBlue.withOpacity(0.45), fontSize: 11)),
        ])),
        Text('- EGP ${trip.price.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700, fontSize: 14)),
      ]),
    );
  }
}
