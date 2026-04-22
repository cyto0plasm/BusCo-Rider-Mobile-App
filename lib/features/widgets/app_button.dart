import 'package:flutter/material.dart';
import 'package:rider_app/core/ui_constants.dart';
import '../../core/app_constants.dart';

/// Primary filled button.
///
/// ```dart
/// AppButton(label: 'Sign In', onTap: _handleLogin, isLoading: auth.isLoading)
/// ```
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isLoading = false,
    this.icon,
    this.width = double.infinity,
    this.height = AppDimens.buttonHeight,
  });

  final String     label;
  final VoidCallback? onTap;
  final bool       isLoading;
  final IconData?  icon;
  final double     width;
  final double     height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width:  width,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor:        AppColors.navyBlue,
          foregroundColor:        AppColors.cream,
          disabledBackgroundColor: AppColors.navyBlue.withOpacity(0.55),
          disabledForegroundColor: AppColors.cream.withOpacity(0.6),
          elevation:   0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusButton),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22, height: 22,
                child: CircularProgressIndicator(
                  color:       Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(label, style: AppTextStyles.buttonText),
                  if (icon != null) ...[
                    const SizedBox(width: 8),
                    Icon(icon, size: 18),
                  ],
                ],
              ),
      ),
    );
  }
}

/// Outlined (secondary) button — same size contract as [AppButton].
///
/// ```dart
/// AppOutlinedButton(label: 'Create an Account', onTap: () => ...)
/// ```
class AppOutlinedButton extends StatelessWidget {
  const AppOutlinedButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.width = double.infinity,
    this.height = AppDimens.buttonHeight,
  });

  final String       label;
  final VoidCallback onTap;
  final IconData?    icon;
  final double       width;
  final double       height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width:  width,
      height: height,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navyBlue,
          side: BorderSide(
            color: AppColors.navyBlue.withOpacity(0.25),
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusButton),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: AppTextStyles.buttonText.copyWith(
              color: AppColors.navyBlue,
            )),
            if (icon != null) ...[
              const SizedBox(width: 8),
              Icon(icon, size: 18, color: AppColors.navyBlue),
            ],
          ],
        ),
      ),
    );
  }
}