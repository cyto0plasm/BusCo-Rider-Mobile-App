import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/main/theme_cubit.dart';

class ThemeSwitcher extends StatelessWidget {
  const ThemeSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, mode) {
        return Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkBackground.withValues(alpha: 0.6)
                : AppColors.lightBackground,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.divider(context),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PillOption(
                icon: Icons.light_mode_rounded,
                isActive: mode == ThemeMode.light,
                onTap: () =>
                    context.read<ThemeCubit>().setMode(ThemeMode.light),
              ),
              _PillOption(
                icon: Icons.brightness_auto_rounded,
                isActive: mode == ThemeMode.system,
                onTap: () =>
                    context.read<ThemeCubit>().setMode(ThemeMode.system),
              ),
              _PillOption(
                icon: Icons.dark_mode_rounded,
                isActive: mode == ThemeMode.dark,
                onTap: () =>
                    context.read<ThemeCubit>().setMode(ThemeMode.dark),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PillOption extends StatelessWidget {
  const _PillOption({
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? cs.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(
          icon,
          size: 15,
          color: isActive
              ? cs.onPrimary
              : cs.onSurface.withValues(alpha: 0.45),
        ),
      ),
    );
  }
}