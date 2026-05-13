import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/bus/bus_cubit.dart';
import 'package:rider_app/models/bus_model.dart';

class SelectBusScreen extends StatefulWidget {
  const SelectBusScreen({super.key});

  @override
  State<SelectBusScreen> createState() => _SelectBusScreenState();
}

class _SelectBusScreenState extends State<SelectBusScreen> {
  @override
  void initState() {
    super.initState();
    context.read<BusCubit>().loadRiddenBuses();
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
          'Select Favourite Bus',
          style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: BlocBuilder<BusCubit, BusState>(
        builder: (context, state) {
          if (state is BusLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is BusError) {
            return Center(child: Text(state.message));
          }
          if (state is BusLoaded) {
            if (state.riddenBuses.isEmpty) {
              return Center(
                child: Text(
                  'No rides yet.\nTake a bus first!',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium!.copyWith(
                    color: colors.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              );
            }
            return ListView.separated(
              padding: EdgeInsets.all(20.w),
              itemCount: state.riddenBuses.length,
              separatorBuilder: (_, __) => SizedBox(height: 10.h),
              itemBuilder: (context, i) {
                final bus = state.riddenBuses[i];
                final isSelected = state.preferredBus?.busId == bus.busId;
                return _BusTile(
                  bus: bus,
                  isSelected: isSelected,
                  onTap: () async {
                    await context.read<BusCubit>().setPreferredBus(bus.busId);
                    if (context.mounted) Navigator.pop(context);
                  },
                );
              },
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}

class _BusTile extends StatelessWidget {
  const _BusTile({
    required this.bus,
    required this.isSelected,
    required this.onTap,
  });

  final BusModel bus;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: isSelected
              ? colors.primary.withValues(alpha: 0.08)
              : isDark
                  ? AppColors.darkCard
                  : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isSelected
                ? colors.primary
                : colors.outline.withValues(alpha: 0.15),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44.r,
              height: 44.r,
              decoration: BoxDecoration(
                color: isSelected
                    ? colors.primary.withValues(alpha: 0.12)
                    : colors.onSurface.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(11.r),
              ),
              child: Icon(
                Icons.directions_bus_rounded,
                size: 22.r,
                color: isSelected
                    ? colors.primary
                    : colors.onSurface.withValues(alpha: 0.4),
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bus.numberLine,
                    style: textTheme.bodyMedium!.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    bus.numberBus,
                    style: textTheme.bodySmall!.copyWith(
                      color: colors.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 20.r,
              color: isSelected
                  ? colors.primary
                  : colors.onSurface.withValues(alpha: 0.2),
            ),
          ],
        ),
      ),
    );
  }
}