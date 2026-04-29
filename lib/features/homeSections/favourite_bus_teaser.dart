import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/cubit/bus/bus_cubit.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/cubit/profile/profile_state.dart';
import 'package:rider_app/features/busses/select_bus_screen.dart';
import 'package:rider_app/features/widgets/shared_widgets.dart';

class FavouriteBusTeaser extends StatelessWidget {
  const FavouriteBusTeaser({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BlocBuilder<BusCubit, BusState>(
  buildWhen: (prev, curr) => prev.preferredBus != curr.preferredBus,
  builder: (context, state) {
    final bus = state.preferredBus;

        return AppCard(
           onTap: () => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const SelectBusScreen()),
  ),
          child: Row(
            children: [
              Container(
                width: 48.r,
                height: 48.r,
                decoration: BoxDecoration(
                  color: bus != null
                      ? colors.primary.withValues(alpha: 0.12)
                      : colors.onSurface.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  bus != null ? Icons.star_rounded : Icons.star_border_rounded,
                  color: bus != null
                      ? colors.primary
                      : colors.onSurface.withValues(alpha: 0.3),
                  size: 26.r,
                ),
              ),

              SizedBox(width: 14.w),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Favourite Bus',
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.onSurface,
                          ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      bus != null
                          ? '${bus.numberLine} · ${bus.numberBus}'
                          : 'No favourite set yet',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            color: colors.onSurface.withValues(alpha: 0.6),
                          ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.arrow_forward_ios,
                color: colors.onSurface.withValues(alpha: 0.3),
                size: 16.r,
              ),
            ],
          ),
        );
      },
    );
  }
}