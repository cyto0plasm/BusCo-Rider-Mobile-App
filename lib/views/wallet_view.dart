import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rider_app/views/widgets/shared_widgets.dart';
import '../../controllers/wallet_controller.dart';
import '../../models/transaction_model.dart';
import '../../core/app_constants.dart';

class WalletView extends StatelessWidget {
  const WalletView({super.key});

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletController>();

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('My Wallet'),
        leading: BackButton(color: AppColors.navyBlue),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.notifs),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Column(
          children: [
            const SizedBox(height: 8),
            _buildBalanceCard(context, wallet),
            const SizedBox(height: 24),
            _buildStats(wallet),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Transactions', style: AppTextStyles.sectionTitle),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.history),
                  child: const Text('Full History', style: TextStyle(color: AppColors.skyBlue)),
                ),
              ],
            ),
            ...wallet.transactions.map((t) => _TransactionTile(transaction: t)),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(BuildContext context, WalletController wallet) {
    return GradientCard(
      colors: const [AppColors.navyBlue, Color(0xFF4A7FA0)],
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.account_balance_wallet, color: Colors.white70, size: 20),
            const SizedBox(width: 8),
            const Text('Current Balance', style: TextStyle(color: Colors.white70, fontSize: 14)),
          ]),
          const SizedBox(height: 14),
          Text(
            'EGP ${wallet.balance.toStringAsFixed(2)}',
            style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Last updated: Today, 12:30 PM',
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
          ),
          const SizedBox(height: 22),
          // Transfer only — no Top Up
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.navyBlue,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.transfer),
              icon: const Icon(Icons.swap_horiz, size: 20),
              label: const Text('Transfer Balance', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(WalletController wallet) {
    return Row(children: [
      _StatCard(
        label: 'Trips Today',
        value: '${wallet.tripsTodayCount}',
        icon: Icons.directions_bus,
        color: AppColors.lightBlue,
      ),
      const SizedBox(width: 14),
      _StatCard(
        label: 'Spent Today',
        value: 'EGP ${wallet.totalSpentToday.toStringAsFixed(0)}',
        icon: Icons.payments_outlined,
        color: AppColors.skyBlue.withOpacity(0.4),
      ),
    ]);
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: AppColors.navyBlue, size: 20),
          ),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(color: AppColors.navyBlue, fontSize: 20, fontWeight: FontWeight.w700)),
          Text(label, style: AppTextStyles.muted),
        ]),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final Transaction transaction;
  const _TransactionTile({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final color = transaction.isCredit ? AppColors.success : AppColors.danger;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
          child: Icon(
            transaction.isCredit ? Icons.arrow_downward : Icons.arrow_upward,
            color: color, size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(transaction.description, style: AppTextStyles.bodyBold),
            const SizedBox(height: 2),
            Text(transaction.time, style: AppTextStyles.muted),
          ]),
        ),
        Text(
          '${transaction.isCredit ? "+" : "-"}EGP ${transaction.amount.toStringAsFixed(2)}',
          style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ]),
    );
  }
}
