import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/feedback/flash_cubit.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/cubit/transfer/transfer_cubit.dart';
import 'package:rider_app/cubit/transfer/transfer_state.dart';
import 'package:rider_app/cubit/wallet/wallet_cubit.dart';
import 'package:rider_app/cubit/wallet/wallet_fab_cubit.dart';
import 'package:rider_app/cubit/wallet/wallet_state.dart';
import 'package:rider_app/features/trips/trip_detail_screen.dart';
import 'package:rider_app/features/wallet/transfer_detail_screen.dart';
import 'package:rider_app/features/widgets/masked_balance.dart';
import 'package:rider_app/l10n/app_localizations.dart';
import 'package:rider_app/repositories/wallet_repo.dart';

class WalletTab extends StatefulWidget {
  const WalletTab({super.key});

  @override
  State<WalletTab> createState() => _WalletTabState();
}

class _WalletTabState extends State<WalletTab>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late WalletFabCubit _fabCubit; // saved reference

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_syncFab);
    context.read<WalletCubit>().load();
    context.read<TransferCubit>().loadHistory();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fabCubit = context.read<WalletFabCubit>(); // safe here, save it
  }

  void _syncFab() {
    if (_tabController.index == 1) {
      _fabCubit.show();
    } else {
      _fabCubit.hide();
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_syncFab);
    _fabCubit.hide(); // uses saved reference, no context lookup
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          // ── App Bar ───────────────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            title: Text(
              l10n.wallet,
              style: textTheme.titleLarge!.copyWith(fontWeight: FontWeight.w700),
            ),
            actions: [
              _IconCircleButton(
                icon: Icons.refresh_rounded,
                onTap: () {
                  context.read<WalletCubit>().refresh();
                  context.read<TransferCubit>().loadHistory();
                },
              ),
              SizedBox(width: 16.w),
            ],
          ),

          // ── Balance card (shared across both tabs) ──────────────────────
          SliverToBoxAdapter(
            child: BlocBuilder<WalletCubit, WalletState>(
              builder: (context, state) {
               if (state is WalletLoading) return _TabContentSkeleton();

                if (state is WalletError) {
                  return _ErrorView(
                    message: state.message,
                    onRetry: () => context.read<WalletCubit>().load(),
                  );
                }
                if (state is WalletLoaded) {
                  return _BalanceCard(
                    data: state.data,
                    profileId: context.read<ProfileCubit>().state.user.profileId,
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),

          // ── Tab bar ──────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: TabBar(
              controller: _tabController,
              labelColor: colors.primary,
              unselectedLabelColor: colors.onSurface.withValues(alpha: 0.4),
              indicatorColor: colors.primary,
              tabs: [
                Tab(text: l10n.recentTrips),
                Tab(text: l10n.transfers),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: const [
            _TransactionsTabView(),
            _TransfersTabView(),
          ],
        ),
      ),
   
      
    );
  }

  void _openSendSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: context.read<TransferCubit>(),
        child: const SendTransferSheet(),
      ),
    );
  }
}

// ── Trips tab ─────────────────────────────────────────────────────────────────

class _TransactionsTabView extends StatelessWidget {
  const _TransactionsTabView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<WalletCubit, WalletState>(
      builder: (context, state) {
        if (state is WalletLoading) return _WalletSkeleton();
        if (state is WalletError) {
          return _ErrorView(
            message: state.message,
            onRetry: () => context.read<WalletCubit>().load(),
          );
        }
        if (state is WalletLoaded) {
          if (state.data.transactions.isEmpty) return _EmptyTransactions();
          return ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            itemCount: state.data.transactions.length,
            itemBuilder: (context, i) =>
                _TxTile(tx: state.data.transactions[i], index: i),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

// ── Transfers tab ─────────────────────────────────────────────────────────────

class _TransfersTabView extends StatelessWidget {
  const _TransfersTabView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<TransferCubit, TransferState>(
      builder: (context, state) {
if (state is TransferLoading) return _TabContentSkeleton();
        if (state is TransferError) {
          return _ErrorView(
            message: state.message,
            onRetry: () => context.read<TransferCubit>().loadHistory(),
          );
        }
        if (state is TransferHistoryLoaded) {
          if (state.transfers.isEmpty) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 40.w),
              child: Center(
                child: Column(
                  children: [
                    Container(
                      width: 64.r,
                      height: 64.r,
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.07),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.swap_horiz_rounded,
                        size: 28.r,
                        color: colors.primary.withValues(alpha: 0.35),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Text(
                      l10n.noTransfersYet,
                      style: textTheme.titleSmall!.copyWith(
                        color: colors.onSurface.withValues(alpha: 0.45),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            itemCount: state.transfers.length,
            itemBuilder: (context, i) =>
                _TransferTile(transfer: state.transfers[i], index: i),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _TransferTile extends StatefulWidget {
  const _TransferTile({required this.transfer, required this.index});
  final dynamic transfer; // TransferModel
  final int index;

  @override
  State<_TransferTile> createState() => _TransferTileState();
}

class _TransferTileState extends State<_TransferTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    final delay = Duration(milliseconds: (widget.index * 40).clamp(0, 280));
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    Future.delayed(delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: _TransferTileContent(transfer: widget.transfer),
      ),
    );
  }
}

class _TransferTileContent extends StatelessWidget {
  const _TransferTileContent({required this.transfer});
  final dynamic transfer; // TransferModel

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fmt = DateFormat('MMM d, h:mm a');
return GestureDetector(
  onTap: () => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: context.read<TransferCubit>(),
        child: TransferDetailScreen(transferId: transfer.transferId),
      ),
    ),
  ),
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(14.r),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 3.w, color: colors.primary),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                  child: Row(
                    children: [
                      Container(
                        width: 38.r,
                        height: 38.r,
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Icon(Icons.swap_horiz_rounded,
                            size: 18.r, color: colors.primary),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                          Text(
  transfer.direction == 'SENT'
      ? 'To ${transfer.counterpartyName ?? "Unknown"}'
      : 'From ${transfer.counterpartyName ?? "Unknown"}',
  style: textTheme.bodySmall!.copyWith(
    fontWeight: FontWeight.w600,
    color: colors.onSurface,
    fontSize: 12.sp,
  ),
),
                            SizedBox(height: 3.h),
                            Row(
                              children: [
                                Icon(Icons.access_time_rounded,
                                    size: 10.r,
                                    color: colors.onSurface.withValues(alpha: 0.35)),
                                SizedBox(width: 3.w),
                                Text(
                                  fmt.format(transfer.createdAt.toLocal()),
                                  style: textTheme.bodySmall!.copyWith(
                                    color: colors.onSurface.withValues(alpha: 0.4),
                                    fontSize: 10.sp,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                         Text(
  '${transfer.direction == "SENT" ? "-" : "+"}${transfer.amount.toStringAsFixed(2)} EGP',
  style: textTheme.bodySmall!.copyWith(
    fontWeight: FontWeight.w700,
    color: transfer.direction == 'SENT' ? colors.error : AppColors.success,
    fontSize: 12.sp,
  ),
),
                          SizedBox(height: 5.h),
                          _TransferStatusBadge(status: transfer.status),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TransferStatusBadge extends StatelessWidget {
  const _TransferStatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isSuccess = status == 'SUCCESS';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: isSuccess
            ? AppColors.success.withValues(alpha: 0.10)
            : colors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 9.sp,
          fontWeight: FontWeight.w700,
          color: isSuccess ? AppColors.success : colors.primary,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

// ── Send money sheet ─────────────────────────────────────────────────────────

class SendTransferSheet extends StatefulWidget {
  const SendTransferSheet({super.key});

  @override
  State<SendTransferSheet> createState() => _SendTransferSheetState();
}

class _SendTransferSheetState extends State<SendTransferSheet> {
  final _phoneCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<TransferCubit, TransferState>(
    listener: (context, state) {
  if (state is TransferSuccess) {
    Navigator.of(context).pop();
    context.read<FlashCubit>().success(l10n.transferSentSuccess(state.amount));
  }
  if (state is TransferError) {
    context.read<FlashCubit>().error(state.message);
  }
},
      builder: (context, state) {
        final sending = state is TransferSending;
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          padding: EdgeInsets.fromLTRB(
            20.w,
            12.h,
            20.w,
            MediaQuery.of(context).viewInsets.bottom +
                MediaQuery.of(context).viewPadding.bottom +
                24.h,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 36.w,
                    height: 4.h,
                    margin: EdgeInsets.only(bottom: 20.h),
                    decoration: BoxDecoration(
                      color: colors.onSurface.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 44.r,
                      height: 44.r,
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.send_rounded,
                          size: 20.r, color: colors.primary),
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      l10n.sendMoney,
                      style: textTheme.titleMedium!
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),
                Text(
                  l10n.recipientPhone,
                  style: textTheme.labelSmall!.copyWith(
                    color: colors.onSurface.withValues(alpha: 0.5),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6.h),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  style: textTheme.bodyMedium,
                  decoration: InputDecoration(
                    hintText: '01xxxxxxxxx',
                    prefixIcon: Icon(Icons.phone_iphone_rounded,
                        size: 18.r, color: colors.onSurface.withValues(alpha: 0.4)),
                    filled: true,
                    fillColor: colors.onSurface.withValues(alpha: 0.04),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l10n.fieldRequired : null,
                ),
                SizedBox(height: 16.h),
                Text(
                  l10n.amountEgp,
                  style: textTheme.labelSmall!.copyWith(
                    color: colors.onSurface.withValues(alpha: 0.5),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6.h),
                TextFormField(
                  controller: _amountCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: textTheme.bodyMedium,
                  decoration: InputDecoration(
                    hintText: '0.00',
                    prefixIcon: Icon(Icons.payments_outlined,
                        size: 18.r, color: colors.onSurface.withValues(alpha: 0.4)),
                    suffixText: 'EGP',
                    suffixStyle: textTheme.bodySmall!
                        .copyWith(color: colors.onSurface.withValues(alpha: 0.5)),
                    filled: true,
                    fillColor: colors.onSurface.withValues(alpha: 0.04),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (v) {
                    final n = double.tryParse(v ?? '');
                    if (n == null || n <= 0) return l10n.enterValidAmount;
                    return null;
                  },
                ),
                SizedBox(height: 24.h),
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: ElevatedButton(
                    onPressed: sending
                        ? null
                        : () {
                            if (!_formKey.currentState!.validate()) return;
                            context.read<TransferCubit>().send(
                                  toPhone: _phoneCtrl.text.trim(),
                                  amount: double.parse(_amountCtrl.text.trim()),
                                );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    child: sending
                        ? SizedBox(
                            width: 20.r,
                            height: 20.r,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.onPrimary,
                            ),
                          )
                        : Text(
                            l10n.send,
                            style: textTheme.labelLarge!
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Balance Card ──────────────────────────────────────────────────────────────

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.data, required this.profileId});
  final WalletData data;
  final String profileId;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    final now = DateTime.now();
    final thisMonth = data.transactions.where((tx) {
      final local = tx.boardedAt.toLocal();
      return local.year == now.year && local.month == now.month;
    });
    final spentThisMonth = thisMonth.fold<double>(0, (sum, tx) => sum + tx.fare);
    final tripsThisMonth = thisMonth.length;

    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
      padding: EdgeInsets.all(22.w),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.availableBalance,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: colors.onPrimary.withValues(alpha: 0.55),
            ),
          ),
          SizedBox(height: 6.h),
          MaskedBalance(
            profileId: profileId,
            formattedBalance: '${data.balance.toStringAsFixed(2)} ${data.currency}',
            textStyle: textTheme.displaySmall!.copyWith(
              color: colors.onPrimary,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.5,
              height: 1,
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: colors.onPrimary.withValues(alpha: 0.15),
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              children: [
                _MiniStat(
                  label: l10n.spentThisMonth,
                  value: 'EGP ${spentThisMonth.toStringAsFixed(2)}',
                  onPrimary: colors.onPrimary,
                ),
                SizedBox(
                  height: 28.h,
                  child: VerticalDivider(
                    width: 32.w,
                    thickness: 0.5,
                    color: colors.onPrimary.withValues(alpha: 0.2),
                  ),
                ),
                _MiniStat(
                  label: l10n.tripsThisMonth,
                  value:
                      '$tripsThisMonth ${tripsThisMonth == 1 ? l10n.tripSingular : l10n.tripPlural}',
                  onPrimary: colors.onPrimary,
                ),
              ],
            ),
          ),
          SizedBox(height: 4.h),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.onPrimary,
  });

  final String label;
  final String value;
  final Color onPrimary;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10.sp,
            color: onPrimary.withValues(alpha: 0.55),
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: onPrimary,
          ),
        ),
      ],
    );
  }
}

// ── Transaction Tile ──────────────────────────────────────────────────────────

class _TxTile extends StatefulWidget {
  const _TxTile({required this.tx, required this.index});
  final WalletTransaction tx;
  final int index;

  @override
  State<_TxTile> createState() => _TxTileState();
}

class _TxTileState extends State<_TxTile> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    final delay = Duration(milliseconds: (widget.index * 40).clamp(0, 280));
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    Future.delayed(delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: _TxTileContent(tx: widget.tx),
      ),
    );
  }
}

class _TxTileContent extends StatelessWidget {
  const _TxTileContent({required this.tx});
  final WalletTransaction tx;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fmt = DateFormat('MMM d, h:mm a');
    final isCompleted = tx.status == 'completed';
    final l10n = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TripDetailScreen(tripId: tx.tripId)),
      ),
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(14.r),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 3.w,
                color: isCompleted ? AppColors.success : colors.primary,
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                  child: Row(
                    children: [
                      Container(
                        width: 38.r,
                        height: 38.r,
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Icon(Icons.directions_bus_rounded,
                            size: 18.r, color: colors.primary),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              l10n.tripNumber(tx.tripId),
                              style: textTheme.bodySmall!.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colors.onSurface,
                                fontSize: 12.sp,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Row(
                              children: [
                                Icon(Icons.access_time_rounded,
                                    size: 10.r,
                                    color:
                                        colors.onSurface.withValues(alpha: 0.35)),
                                SizedBox(width: 3.w),
                                Text(
                                  fmt.format(tx.boardedAt.toLocal()),
                                  style: textTheme.bodySmall!.copyWith(
                                    color: colors.onSurface.withValues(alpha: 0.4),
                                    fontSize: 10.sp,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '- ${tx.fare.toStringAsFixed(2)} EGP',
                            style: textTheme.bodySmall!.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.error,
                              fontSize: 12.sp,
                            ),
                          ),
                          SizedBox(height: 5.h),
                          _StatusBadge(isCompleted: isCompleted),
                        ],
                      ),
                      SizedBox(width: 4.w),
                      Icon(Icons.chevron_right_rounded,
                          size: 16.r, color: colors.onSurface.withValues(alpha: 0.2)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isCompleted});
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: isCompleted
            ? AppColors.success.withValues(alpha: 0.10)
            : colors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        isCompleted ? l10n.done : l10n.active,
        style: TextStyle(
          fontSize: 9.sp,
          fontWeight: FontWeight.w700,
          color: isCompleted ? AppColors.success : colors.primary,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyTransactions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 40.w),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 64.r,
              height: 64.r,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.receipt_long_outlined,
                  size: 28.r, color: colors.primary.withValues(alpha: 0.35)),
            ),
            SizedBox(height: 14.h),
            Text(
              l10n.noTripsYet,
              style: textTheme.titleSmall!.copyWith(
                color: colors.onSurface.withValues(alpha: 0.45),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              l10n.fareHistoryEmpty,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall!
                  .copyWith(color: colors.onSurface.withValues(alpha: 0.3)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Error View ────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64.r,
              height: 64.r,
              decoration: BoxDecoration(
                color: colors.error.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.wifi_off_rounded,
                  size: 28.r, color: colors.error.withValues(alpha: 0.6)),
            ),
            SizedBox(height: 16.h),
            Text(
              l10n.somethingWentWrong,
              style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall!.copyWith(
                color: colors.onSurface.withValues(alpha: 0.45),
                height: 1.4,
              ),
            ),
            SizedBox(height: 20.h),
            TextButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh_rounded, size: 16.r),
              label: Text(l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Skeleton ──────────────────────────────────────────────────────────────────

class _WalletSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 4.h),
          _SkeletonBox(height: 200.h, radius: 22.r),
          SizedBox(height: 20.h),
          _SkeletonBox(height: 14.h, width: 100.w),
          SizedBox(height: 12.h),
          ...List.generate(4, (_) => _SkeletonTile()),
        ],
      ),
    );
  }
}
class _TabContentSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Column(
        children: List.generate(5, (_) => _SkeletonTile()),
      ),
    );
  }
}

class _SkeletonTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 64.h,
      margin: EdgeInsets.only(bottom: 8.h),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Row(
          children: [
            _SkeletonBox(height: 38.r, width: 38.r, radius: 10.r),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _SkeletonBox(height: 11.h, width: 80.w),
                  SizedBox(height: 6.h),
                  _SkeletonBox(height: 9.h, width: 120.w),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SkeletonBox(height: 11.h, width: 60.w),
                SizedBox(height: 6.h),
                _SkeletonBox(height: 16.h, width: 36.w, radius: 20.r),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.height,
    this.width,
    this.radius = 4,
  });
  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.black.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

// ── Icon Circle Button ────────────────────────────────────────────────────────

class _IconCircleButton extends StatelessWidget {
  const _IconCircleButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34.r,
        height: 34.r,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightSurface,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18.r, color: colors.onSurface.withValues(alpha: 0.5)),
      ),
    );
  }
}