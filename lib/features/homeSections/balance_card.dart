import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/cubit/profile/profile_state.dart';
import 'package:rider_app/features/widgets/shared_widgets.dart';
import 'package:rider_app/l10n/app_localizations.dart';
import 'package:rider_app/features/widgets/masked_balance.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<ProfileCubit, ProfileState>(
      buildWhen: (prev, curr) =>
          prev.user.balance != curr.user.balance ||
          prev.user.currency != curr.user.currency,
      builder: (context, state) {
        final hasWallet = state.user.hasWallet;

        return AppCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              // ── Left column ───────────────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Label
                    Text(
                      l10n.walletBalance,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: colors.onSurface.withValues(alpha: 0.45),
                        letterSpacing: 0.2,
                      ),
                    ),
                    SizedBox(height: 5.h),

                    // Balance / no-wallet
                     hasWallet
                        ? MaskedBalance(
                            profileId: state.user.profileId,
                            formattedBalance: state.user.formattedBalance,
                            textStyle: textTheme.headlineSmall!.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.onSurface,
                              height: 1.1,
                            ),
                          )
                        : Text(
                            l10n.walletNoWalletLinked,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: colors.onSurface.withValues(alpha: 0.35),
                            ),
                          ),
                    SizedBox(height: 14.h),

                    // Top-up button
                    // GestureDetector(
                    //   onTap: hasWallet
                    //       ? () => Navigator.push(
                    //             context,
                    //             MaterialPageRoute(
                    //               builder: (_) => const TopUpScreen(),
                    //             ),
                    //           )
                    //       : null,
                    //   child: AnimatedContainer(
                    //     duration: const Duration(milliseconds: 180),
                    //     height: 36.h,
                    //     padding: EdgeInsets.symmetric(horizontal: 14.w),
                    //     decoration: BoxDecoration(
                    //       color: hasWallet
                    //           ? colors.primary
                    //           : colors.onSurface.withValues(alpha: 0.07),
                    //       borderRadius: BorderRadius.circular(10.r),
                    //     ),
                    //     child: Row(
                    //       mainAxisSize: MainAxisSize.min,
                    //       children: [
                    //         Icon(
                    //           Icons.add_rounded,
                    //           size: 15.r,
                    //           color: hasWallet
                    //               ? colors.onPrimary
                    //               : colors.onSurface.withValues(alpha: 0.25),
                    //         ),
                    //         SizedBox(width: 5.w),
                    //         Text(
                    //           l10n.walletTopUp,
                    //           style: TextStyle(
                    //             fontSize: 12.sp,
                    //             fontWeight: FontWeight.w600,
                    //             color: hasWallet
                    //                 ? colors.onPrimary
                    //                 : colors.onSurface.withValues(alpha: 0.25),
                    //           ),
                    //         ),
                    //       ],
                    //     ),
                    //   ),
                    // ),
                  
                  ],
                ),
              ),

              SizedBox(width: 12.w),

              // ── Right: tilted card image ──────────────────────────────────
              Transform.rotate(
                angle: -0.10,
                child: SvgPicture.asset(
                  'assets/images/credit_card.svg',
                  width: 100.w,
                  height: 100.h,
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