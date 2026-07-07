import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/transfer/transfer_cubit.dart';
import 'package:rider_app/cubit/transfer/transfer_state.dart';
import 'package:rider_app/l10n/app_localizations.dart';
import 'package:rider_app/models/transfer_model.dart';

class TransferDetailScreen extends StatefulWidget {
  const TransferDetailScreen({super.key, required this.transferId});
  final int transferId;

  @override
  State<TransferDetailScreen> createState() => _TransferDetailScreenState();
}

class _TransferDetailScreenState extends State<TransferDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TransferCubit>().loadDetail(widget.transferId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18.r),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Transfer Details',
          style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: BlocBuilder<TransferCubit, TransferState>(
        builder: (context, state) {
          if (state is TransferDetailLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is TransferError) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(32.w),
                child: Text(state.message, textAlign: TextAlign.center),
              ),
            );
          }
          if (state is TransferDetailLoaded) {
            return _buildContent(context, state.transfer, colors, textTheme);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildContent(
      BuildContext context, TransferModel t, ColorScheme colors, TextTheme textTheme) {
    final isSent = t.direction == 'SENT';
    final fmt = DateFormat('MMM d, yyyy • h:mm a');

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 72.r,
              height: 72.r,
              decoration: BoxDecoration(
                color: (isSent ? colors.error : AppColors.success).withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSent ? Icons.north_east_rounded : Icons.south_west_rounded,
                size: 34.r,
                color: isSent ? colors.error : AppColors.success,
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Center(
            child: Text(
              '${isSent ? "-" : "+"}${t.amount.toStringAsFixed(2)} EGP',
              style: textTheme.headlineSmall!.copyWith(
                fontWeight: FontWeight.w800,
                color: isSent ? colors.error : AppColors.success,
              ),
            ),
          ),
          SizedBox(height: 4.h),
          Center(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: t.status == 'SUCCESS'
                    ? AppColors.success.withValues(alpha: 0.12)
                    : colors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                t.status,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: t.status == 'SUCCESS' ? AppColors.success : colors.primary,
                ),
              ),
            ),
          ),
          SizedBox(height: 28.h),
          _SectionCard(
            children: [
              _DetailRow(
                icon: Icons.person_outline_rounded,
                label: isSent ? 'To' : 'From',
                value: t.counterpartyName ?? '—',
                bold: true,
              ),
              _Divider(),
              _DetailRow(
                icon: Icons.phone_iphone_rounded,
                label: 'Phone',
                value: t.counterpartyPhone ?? '—',
              ),
            ],
          ),
          SizedBox(height: 16.h),
          _SectionCard(
            children: [
              _DetailRow(
                icon: Icons.access_time_rounded,
                label: 'Date & Time',
                value: fmt.format(t.createdAt.toLocal()),
              ),
              _Divider(),
              _DetailRow(
                icon: Icons.confirmation_number_outlined,
                label: 'Transfer ID',
                value: '#${t.transferId}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.bold = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        children: [
          Icon(icon, size: 18.r, color: colors.primary.withValues(alpha: 0.7)),
          SizedBox(width: 12.w),
          Text(label,
              style: textTheme.bodyMedium!
                  .copyWith(color: colors.onSurface.withValues(alpha: 0.55))),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: textTheme.bodyMedium!.copyWith(
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 46.w,
      color: AppColors.divider(context),
    );
  }
}