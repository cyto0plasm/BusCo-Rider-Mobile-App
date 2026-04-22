import 'package:flutter/material.dart';
import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/core/localization/localization_ext.dart';
  import 'package:rider_app/core/ui_constants.dart';
/// A fully reusable, styled text field for all auth screens.
///
/// Usage:
/// ```dart
/// AppTextField(
///   controller: _emailCtrl,
///   focusNode: _emailFocus,
///   label: 'Email',
///   icon: Icons.email_outlined,
///   keyboardType: TextInputType.emailAddress,
///   validator: (v) => v!.isEmpty ? 'Required' : null,
/// )
/// ```
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.focusNode,
    this.nextFocusNode,
    this.obscure = false,
    this.textInputAction = TextInputAction.next,
    this.keyboardType,
    this.onEditingComplete,
    this.suffixIcon,
    this.validator,
    this.enabled = true,
    this.hint,
  });

  final TextEditingController controller;
  final FocusNode?             focusNode;
  final FocusNode?             nextFocusNode;
  final String                 label;
  final String?                hint;
  final IconData               icon;
  final bool                   obscure;
  final TextInputAction        textInputAction;
  final TextInputType?         keyboardType;
  final VoidCallback?          onEditingComplete;
  final Widget?                suffixIcon;
  final String? Function(String?)? validator;
  final bool                   enabled;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller:          controller,
      focusNode:           focusNode,
      obscureText:         obscure,
      textInputAction:     textInputAction,
      keyboardType:        keyboardType,
      enabled:             enabled,
      onEditingComplete: onEditingComplete ??
          (nextFocusNode != null
              ? () => FocusScope.of(context).requestFocus(nextFocusNode)
              : () => FocusScope.of(context).unfocus()),
      validator: validator,
      style: const TextStyle(
        color:      AppColors.navyBlue,
        fontSize:   15,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText:  label,
        hintText:   hint,
        labelStyle: AppTextStyles.label,
        hintStyle: TextStyle(
          color:    AppColors.hintText,
          fontSize: 14,
        ),
        floatingLabelStyle: const TextStyle(
          color:      AppColors.skyBlue,
          fontSize:   13,
          fontWeight: FontWeight.w600,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Icon(icon, color: AppColors.skyBlue, size: 20),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 52),
        suffixIcon: suffixIcon != null
            ? Padding(
                padding: const EdgeInsets.only(right: 14),
                child: suffixIcon,
              )
            : null,
        filled:         true,
        fillColor:      AppColors.inputBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          borderSide: BorderSide(
            color: AppColors.lightBlue.withOpacity(0.35),
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          borderSide: BorderSide(
            color: AppColors.lightBlue.withOpacity(0.35),
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          borderSide: const BorderSide(color: AppColors.skyBlue, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          borderSide: BorderSide(
            color: AppColors.lightBlue.withOpacity(0.15),
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          borderSide: const BorderSide(color: AppColors.danger, width: 2),
        ),
        errorStyle: const TextStyle(
          color:      AppColors.danger,
          fontSize:   12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Password variant of [AppTextField] — manages its own visibility toggle.
class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    required this.controller,
    this.focusNode,
    this.nextFocusNode,
    this.label,
    this.textInputAction = TextInputAction.done,
    this.onEditingComplete,
    this.validator,
  });

  final TextEditingController      controller;
  final FocusNode?                 focusNode;
  final FocusNode?                 nextFocusNode;
  final String?                    label;
  final TextInputAction            textInputAction;
  final VoidCallback?              onEditingComplete;
  final String? Function(String?)? validator;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller:       widget.controller,
      focusNode:        widget.focusNode,
      nextFocusNode:    widget.nextFocusNode,
      label:             widget.label ?? context.l.password,
      icon:             Icons.lock_outline_rounded,
      obscure:          !_visible,
      textInputAction:  widget.textInputAction,
      onEditingComplete: widget.onEditingComplete,
      validator:        widget.validator,
      suffixIcon: GestureDetector(
        onTap: () => setState(() => _visible = !_visible),
        child: Icon(
          _visible
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
          color: AppColors.navyBlue.withOpacity(0.4),
          size: 20,
        ),
      ),
    );
  }
}