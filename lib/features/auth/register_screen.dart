import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/core/localization/localization_ext.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/features/auth/auth_widgets.dart';
import 'package:rider_app/features/widgets/app_button.dart';
import 'package:rider_app/features/widgets/app_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey       = GlobalKey<FormState>();
  final _nameCtrl      = TextEditingController();
  final _emailCtrl     = TextEditingController();
  final _phoneCtrl     = TextEditingController();
  final _passwordCtrl  = TextEditingController();
  final _confirmCtrl   = TextEditingController();

  final _nameFocus     = FocusNode();
  final _emailFocus    = FocusNode();
  final _phoneFocus    = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus  = FocusNode();

  late final AnimationController _animCtrl;
  late final Animation<double>   _fadeAnim;
  late final Animation<Offset>   _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim  = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().register(
      name:     _nameCtrl.text.trim(),
      email:    _emailCtrl.text.trim(),
      phone:    _phoneCtrl.text.trim(),
      password: _passwordCtrl.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            Navigator.pushReplacementNamed(context, AppRoutes.home);
          }
        },
        builder: (context, state) {
          return FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: AuthScreenShell(
                showBackButton: true,
                topContent: AuthHeadline(
                  title:    context.l.authCreateAccount,
                  subtitle: context.l.authJoinSubtitle,
                ),
                card: AuthCard(
                  topPadding: 32,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.l.authYourDetails, style: AppTextStyles.pageTitle(context)),

                        SizedBox(height: 4.h),
                        Text(context.l.authFillFieldsBelow, style: AppTextStyles.caption(context)),
                        SizedBox(height: 24.h),

                        // ── Name ───────────────────────────────────────
                        AppTextField(
                          controller:      _nameCtrl,
                          focusNode:       _nameFocus,
                          nextFocusNode:   _emailFocus,
                          label:           context.l.authFullName,
                          icon:            Icons.person_outline_rounded,
                          textInputAction: TextInputAction.next,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return context.l.authNameRequired;
                            if (v.trim().length < 3)           return context.l.authNameTooShort;
                            return null;
                          },
                        ),
                        SizedBox(height: 14.h),

                        // ── Email ──────────────────────────────────────
                        AppTextField(
                          controller:      _emailCtrl,
                          focusNode:       _emailFocus,
                          nextFocusNode:   _phoneFocus,
                          label:           context.l.authEmail,
                          icon:            Icons.email_outlined,
                          keyboardType:    TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return context.l.authEmailRequired;
                            if (!v.contains('@'))              return context.l.authEmailInvalid;
                            return null;
                          },
                        ),
                        SizedBox(height: 14.h),

                        // ── Phone ──────────────────────────────────────
                        AppTextField(
                          controller:      _phoneCtrl,
                          focusNode:       _phoneFocus,
                          nextFocusNode:   _passwordFocus,
                          label:           context.l.authPhoneNumber,
                          icon:            Icons.phone_outlined,
                          keyboardType:    TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return context.l.authPhoneRequired;
                            if (v.trim().length < 10)          return context.l.authPhoneInvalid;
                            return null;
                          },
                        ),
                        SizedBox(height: 14.h),

                        // ── Password ───────────────────────────────────
                        AppPasswordField(
                          controller:      _passwordCtrl,
                          focusNode:       _passwordFocus,
                          nextFocusNode:   _confirmFocus,
                          label:           context.l.authPassword,
                          textInputAction: TextInputAction.next,
                          validator: (v) {
                            if (v == null || v.isEmpty) return context.l.authPasswordRequired;
                            if (v.length < 8)           return context.l.authPasswordTooShortLong;
                            return null;
                          },
                        ),
                        SizedBox(height: 14.h),

                        // ── Confirm Password ───────────────────────────
                        AppPasswordField(
                          controller:        _confirmCtrl,
                          focusNode:         _confirmFocus,
                          label:             context.l.authConfirmPassword,
                          textInputAction:   TextInputAction.done,
                          onEditingComplete: _submit,
                          validator: (v) {
                            if (v == null || v.isEmpty)  return context.l.authConfirmPasswordRequired;
                            if (v != _passwordCtrl.text) return context.l.authPasswordsDoNotMatch;
                            return null;
                          },
                        ),

                        // ── Error ──────────────────────────────────────
                        if (state is AuthError) ...[
                          SizedBox(height: 16.h),
                          AppErrorBanner(message: state.message),
                        ],

                        SizedBox(height: 28.h),

                        // ── Submit ─────────────────────────────────────
                        AppButton(
                          label:     context.l.authCreateAccount,
                          onTap:     _submit,
                          isLoading: state is AuthLoading,
                          icon:      Icons.arrow_forward_rounded,
                        ),

                        SizedBox(height: 20.h),

                        AuthDividerRow(label: context.l.authAlreadyHaveAccount),

                        SizedBox(height: 16.h),

                        AppOutlinedButton(
                          label: context.l.authSignIn,
                          onTap: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}