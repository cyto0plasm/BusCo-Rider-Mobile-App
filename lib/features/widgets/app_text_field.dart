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
  final FocusNode? focusNode;
  final FocusNode? nextFocusNode;
  final String label;
  final String? hint;
  final IconData icon;
  final bool obscure;
  final TextInputAction textInputAction;
  final TextInputType? keyboardType;
  final VoidCallback? onEditingComplete;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscure,
      textInputAction: textInputAction,
      keyboardType: keyboardType,
      enabled: enabled,
      validator: validator,

      onFieldSubmitted: (_) {
        if (onEditingComplete != null) {
          onEditingComplete!();
        } else if (nextFocusNode != null) {
          FocusScope.of(context).requestFocus(nextFocusNode);
        } else {
          FocusScope.of(context).unfocus();
        }
      },

      style: TextStyle(
        color: colors.onSurface,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),

      decoration: InputDecoration(
        labelText: label,
        hintText: hint,

        labelStyle: TextStyle(color: colors.onSurface.withValues(alpha: 0.7)),
        hintStyle: TextStyle(color: colors.onSurface.withValues(alpha: 0.4)),

        floatingLabelStyle: TextStyle(
          color: colors.primary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),

        prefixIcon: Icon(icon, color: colors.primary, size: 20),

        suffixIcon: suffixIcon,

        filled: true,
        fillColor: colors.surface,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: colors.primary.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: colors.primary.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: colors.primary,
            width: 2,
          ),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: colors.error,
            width: 1.5,
          ),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: colors.error,
            width: 2,
          ),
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

  final TextEditingController controller;
  final FocusNode? focusNode;
  final FocusNode? nextFocusNode;
  final String? label;
  final TextInputAction textInputAction;
  final VoidCallback? onEditingComplete;
  final String? Function(String?)? validator;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppTextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      nextFocusNode: widget.nextFocusNode,
      label: widget.label ?? context.l.authPassword,
      icon: Icons.lock_outline_rounded,
      obscure: !_visible,
      textInputAction: widget.textInputAction,
      onEditingComplete: widget.onEditingComplete,
      validator: widget.validator,
      suffixIcon: GestureDetector(
        onTap: () => setState(() => _visible = !_visible),
        child: Icon(
          _visible
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
          color: colors.onSurface.withValues(alpha: 0.5),
          size: 20,
        ),
      ),
    );
  }
}
