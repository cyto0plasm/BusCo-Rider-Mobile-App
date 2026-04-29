import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/cubit/profile/profile_state.dart';
import 'package:rider_app/features/wallet/top_up_screen.dart';
import 'package:rider_app/features/widgets/shared_widgets.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocBuilder<ProfileCubit, ProfileState>(
      buildWhen: (prev, curr) =>
          prev.user.balance != curr.user.balance ||
          prev.user.currency != curr.user.currency,
      builder: (context, state) {
        return AppCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Wallet Balance',
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: colors.onSurface.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    SizedBox(height: 6.h),

                    // ✅ real balance from vw_passenger
                    state.user.hasWallet
                        ? Text(
                            state.user.formattedBalance,
                            style: theme.textTheme.headlineSmall!.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.onSurface,
                            ),
                          )
                        : Text(
                            'No wallet linked',
                            style: theme.textTheme.bodySmall!.copyWith(
                              color: colors.onSurface.withValues(alpha: 0.4),
                            ),
                          ),

                    SizedBox(height: 10.h),

                    SizedBox(
                      height: 36.h,
                      child: ElevatedButton(
                       onPressed: state.user.hasWallet
    ? () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const TopUpScreen(),
          ),
        );
      }
    : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add, size: 16.r),
                            SizedBox(width: 4.w),
                            const Text(
                              'Top Up',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: 14.w),

              SizedBox(
                width: 100.w,
                height: 100.h,
                child: SvgPicture.asset(
                  'assets/images/credit_card.svg',
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}