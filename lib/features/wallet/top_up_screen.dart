import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/localization/localization_ext.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/cubit/wallet/wallet_cubit.dart';
import 'package:rider_app/cubit/wallet/wallet_state.dart';
import 'package:rider_app/l10n/app_localizations.dart';

enum _PayMethod { card, fawry }

class TopUpScreen extends StatefulWidget {
  const TopUpScreen({super.key});

  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends State<TopUpScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  double? _selectedQuick;
  _PayMethod _method = _PayMethod.card;
  bool _loading = false;

  static const _quickAmounts = [50.0, 100.0, 200.0, 500.0];

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  double? get _parsedAmount {
    if (_selectedQuick != null) return _selectedQuick;
    return double.tryParse(_controller.text.trim());
  }

  void _selectQuick(double amount) {
    setState(() {
      _selectedQuick = amount;
      _controller.clear();
      _focusNode.unfocus();
    });
  }

  void _onCustomChanged(String _) {
    if (_selectedQuick != null) {
      setState(() => _selectedQuick = null);
    } else {
      setState(() {}); // rebuild button label
    }
  }

  Future<void> _submit() async {
  final amount = _parsedAmount;
  if (amount == null || amount <= 0) return;

  setState(() => _loading = true);

  final profileId = context.read<ProfileCubit>().state.user.profileId;
  await context.read<WalletCubit>().topUp(profileId, amount);

  if (!mounted) return;
  setState(() => _loading = false);

  final state = context.read<WalletCubit>().state;
  if (state is WalletError) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(state.message)),
    );
    return;
  }

  // ✅ Refresh balance before leaving so BalanceCard shows the new value
  await context.read<ProfileCubit>().loadProfile();

  if (!mounted) return;
  Navigator.pop(context);
}

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final balance =
        context.watch<ProfileCubit>().state.user.balance ?? 0.0;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: _BackButton(),
        title: Text(context.l.walletTopUpTitle,
          style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 32.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Current balance strip ─────────────────────────────────────
              _BalanceStrip(balance: balance),
              SizedBox(height: 20.h),

              // ── Quick amounts ─────────────────────────────────────────────
              _SectionLabel(context.l.walletQuickAmounts),
              SizedBox(height: 8.h),
              Row(
                children: _quickAmounts.map((a) {
                  final selected = _selectedQuick == a;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                          right: a != _quickAmounts.last ? 8.w : 0),
                      child: _ChipButton(
                        label: a.toInt().toString(),
                        selected: selected,
                        onTap: () => _selectQuick(a),
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: 20.h),

              // ── Custom amount ─────────────────────────────────────────────
              _SectionLabel(context.l.walletEnterAmount),
              SizedBox(height: 8.h),
              _AmountField(
                controller: _controller,
                focusNode: _focusNode,
                onChanged: _onCustomChanged,
                onTap: () => setState(() => _selectedQuick = null),
              ),
              SizedBox(height: 20.h),

              // ── Payment method ────────────────────────────────────────────
              _SectionLabel(context.l.walletPayWith),
              SizedBox(height: 8.h),
              _MethodTile(
                icon: Icons.credit_card_rounded,
                title: context.l.walletCardTitle,
                subtitle: context.l.walletCardSubtitle,
                selected: _method == _PayMethod.card,
                onTap: () => setState(() => _method = _PayMethod.card),
              ),
              SizedBox(height: 8.h),
              _MethodTile(
                icon: Icons.account_balance_rounded,
                title: context.l.walletFawryTitle
,
                subtitle: context.l.walletFawrySubtitle,
                selected: _method == _PayMethod.fawry,
                onTap: () => setState(() => _method = _PayMethod.fawry),
              ),
              SizedBox(height: 24.h),

              // ── Confirm button ────────────────────────────────────────────
              _ConfirmButton(
                amount: _parsedAmount,
                loading: _loading,
                onTap: _submit,
              ),
              SizedBox(height: 10.h),

              // ── Secure note ───────────────────────────────────────────────
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 11.r,
                      color: colors.onSurface.withValues(alpha: 0.3),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      context.l.walletSecureNote,
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: colors.onSurface.withValues(alpha: 0.3),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Back Button ───────────────────────────────────────────────────────────────

class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.only(left: 12.w),
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          width: 34.r,
          height: 34.r,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightSurface,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 15.r,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

// ── Balance Strip ─────────────────────────────────────────────────────────────

class _BalanceStrip extends StatelessWidget {
  const _BalanceStrip({required this.balance});
  final double balance;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 16.r,
            color: colors.primary,
          ),
          SizedBox(width: 8.w),
          Text(
            context.l.walletCurrentBalance,
            style: TextStyle(
              fontSize: 12.sp,
              color: colors.primary.withValues(alpha: 0.8),
            ),
          ),
          const Spacer(),
          Text(
            'EGP ${balance.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section Label ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 10.sp,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.35),
      ),
    );
  }
}

// ── Quick Chip ────────────────────────────────────────────────────────────────

class _ChipButton extends StatelessWidget {
  const _ChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(vertical: 11.h),
        decoration: BoxDecoration(
          color: selected
              ? colors.primary
              : (isDark ? AppColors.darkCard : AppColors.lightSurface),
          borderRadius: BorderRadius.circular(11.r),
          border: Border.all(
            color: selected
                ? colors.primary
                : colors.onSurface.withValues(alpha: 0.1),
            width: selected ? 1.5 : 0.5,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: selected ? colors.onPrimary : colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Amount Field ──────────────────────────────────────────────────────────────

class _AmountField extends StatelessWidget {
  const _AmountField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onTap,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onTap: onTap,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      style: TextStyle(
        fontSize: 22.sp,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
      decoration: InputDecoration(
         hintText: context.l.walletAmountHint,

        hintStyle: TextStyle(
          fontSize: 22.sp,
          fontWeight: FontWeight.w400,
          color: colors.onSurface.withValues(alpha: 0.2),
        ),
        prefixText: context.l.currencyPrefix,
        prefixStyle: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
          color: colors.onSurface.withValues(alpha: 0.4),
        ),
        filled: true,
        fillColor:
            isDark ? AppColors.darkCard : AppColors.lightSurface,
        contentPadding:
            EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(
            color: colors.onSurface.withValues(alpha: 0.1),
            width: 0.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(
            color: colors.onSurface.withValues(alpha: 0.1),
            width: 0.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
      ),
    );
  }
}

// ── Payment Method Tile ───────────────────────────────────────────────────────

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: selected
                ? colors.primary
                : colors.onSurface.withValues(alpha: 0.1),
            width: selected ? 1.5 : 0.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38.r,
              height: 38.r,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, size: 18.r, color: colors.primary),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.bodySmall!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                      fontSize: 13.sp,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall!.copyWith(
                      color: colors.onSurface.withValues(alpha: 0.4),
                      fontSize: 11.sp,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 18.r,
              height: 18.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? colors.primary
                      : colors.onSurface.withValues(alpha: 0.2),
                  width: 1.5,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 9.r,
                        height: 9.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.primary,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Confirm Button ────────────────────────────────────────────────────────────

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({
    required this.amount,
    required this.loading,
    required this.onTap,
  });

  final double? amount;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasAmount = amount != null && amount! > 0;

    return GestureDetector(
      onTap: hasAmount && !loading ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 52.h,
        decoration: BoxDecoration(
          color: hasAmount
              ? colors.primary
              : colors.onSurface.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Center(
          child: loading
              ? SizedBox(
                  width: 20.r,
                  height: 20.r,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.onPrimary,
                  ),
                )
              : Text(
                 amount != null
  ? context.l.walletPayAmount(amount!.toStringAsFixed(2))
  : context.l.walletSelectAmount,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: hasAmount
                        ? colors.onPrimary
                        : colors.onSurface.withValues(alpha: 0.3),
                  ),
                ),
        ),
      ),
    );
  }
}