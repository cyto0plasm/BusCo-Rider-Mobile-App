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

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen>
    with SingleTickerProviderStateMixin {
  final _formKey   = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _emailFocus = FocusNode();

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
    _emailCtrl.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().sendResetEmail(
      email: _emailCtrl.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final sent      = state is AuthEmailSent;
          final isLoading = state is AuthLoading;

          return FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: AuthScreenShell(
                showBackButton: true,
                topContent: AuthHeadline(
                  title:    context.l.authResetPassword,
                  subtitle: context.l.authResetPasswordSubtitle,
                ),
                card: AuthCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                       

                        // ── Success state ──────────────────────────────
                        if (sent) ...[
                          AppSuccessBanner(message: context.l.authResetLinkSent),
                          SizedBox(height: 24.h),
                          AppTextField(
                            controller: _emailCtrl,
                            label:      context.l.authEmail,
                            icon:       Icons.email_outlined,
                            enabled:    false,
                          ),
                        ] else ...[

                        // ── Email field ────────────────────────────────
                          AppTextField(
                            controller:      _emailCtrl,
                            focusNode:       _emailFocus,
                            label:           context.l.authEmail,
                            icon:            Icons.email_outlined,
                            keyboardType:    TextInputType.emailAddress,
                            textInputAction: TextInputAction.done,
                            onEditingComplete: _submit,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return context.l.authEmailRequired;
                              if (!v.contains('@'))              return context.l.authEmailInvalid;
                              return null;
                            },
                          ),
                        ],

                        // ── Error ──────────────────────────────────────
                        if (state is AuthError) ...[
                          SizedBox(height: 16.h),
                          AppErrorBanner(message: state.message),
                        ],

                        SizedBox(height: 30.h),

                        // ── Primary button ─────────────────────────────
                        if (sent)
                          AppOutlinedButton(
                            label: context.l.authBackToSignIn,
                            icon:  Icons.arrow_back_rounded,
                            onTap: () => Navigator.pushNamedAndRemoveUntil(
                              context,
                              AppRoutes.login,
                              (_) => false,
                            ),
                          )
                        else
                          AppButton(
                            label:     context.l.authSendResetLink,
                            onTap:     _submit,
                            isLoading: isLoading,
                            icon:      Icons.send_rounded,
                          ),

                        // ── Back to sign in (before sent) ──────────────
                        if (!sent) ...[
                          SizedBox(height: 20.h),
                          AuthDividerRow(label: context.l.authRememberPassword),
                          SizedBox(height: 16.h),
                          AppOutlinedButton(
                            label: context.l.authBackToSignIn,
                            onTap: () => Navigator.pop(context),
                          ),
                        ],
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