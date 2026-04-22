import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/core/localization/locale_cubit.dart';
import 'package:rider_app/core/ui_constants.dart'; // AppColors

class LangSwitcher extends StatelessWidget {
  const LangSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.watch<LocaleCubit>().state;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        // Sits on navyBlue — white at low opacity reads as a soft inset
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(
          color: Colors.white.withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LangOption(
            label: 'EN',
            locale: const Locale('en'),
            current: current,
          ),
          const SizedBox(width: 2),
          _LangOption(
            label: 'ع',
            locale: const Locale('ar'),
            current: current,
          ),
        ],
      ),
    );
  }
}

class _LangOption extends StatelessWidget {
  const _LangOption({
    required this.label,
    required this.locale,
    required this.current,
  });

  final String label;
  final Locale locale;
  final Locale current;

  @override
  Widget build(BuildContext context) {
    final isActive = current.languageCode == locale.languageCode;

    return GestureDetector(
      onTap: () => context.read<LocaleCubit>().setLocale(locale),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          // Active → skyBlue pill, same as Sign In button accent
          color: isActive ? AppColors.skyBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(50),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppColors.skyBlue.withOpacity(0.40),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
            color: isActive
                ? AppColors.white              // solid white on skyBlue pill
                : Colors.white.withOpacity(0.45), // dim white when inactive
          ),
        ),
      ),
    );
  }
}