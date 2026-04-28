import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/core/localization/locale_cubit.dart';
import 'package:rider_app/core/ui_constants.dart';

class LangSwitcher extends StatelessWidget {
  const LangSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.watch<LocaleCubit>().state;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return _SwitcherShell(
      children: [
        _PillOption(
          label: 'EN',
          isActive: current.languageCode == 'en',
          onTap: () => context.read<LocaleCubit>().setLocale(const Locale('en')),
        ),
        _PillOption(
          label: 'ع',
          isActive: current.languageCode == 'ar',
          onTap: () => context.read<LocaleCubit>().setLocale(const Locale('ar')),
        ),
      ],
    );
  }
}

// ─── Shared shell used by both switchers ──────────────────────────────────────

class _SwitcherShell extends StatelessWidget {
  const _SwitcherShell({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
        children: children,
      ),
    );
  }
}

// ─── Shared pill option ───────────────────────────────────────────────────────

class _PillOption extends StatelessWidget {
  const _PillOption({
    required this.label,
    required this.isActive,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final IconData? icon;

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
        child: icon != null
            ? Icon(
                icon,
                size: 15,
                color: isActive
                    ? cs.onPrimary
                    : cs.onSurface.withValues(alpha: 0.45),
              )
            : Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                  color: isActive
                      ? cs.onPrimary
                      : cs.onSurface.withValues(alpha: 0.45),
                ),
              ),
      ),
    );
  }
}