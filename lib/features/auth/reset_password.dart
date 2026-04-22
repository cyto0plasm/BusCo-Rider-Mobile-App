import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/features/auth/auth_widgets.dart';
import 'package:rider_app/features/widgets/app_button.dart';
import 'package:rider_app/features/widgets/app_text_field.dart';

import '../../../core/app_constants.dart';
import 'package:rider_app/core/ui_constants.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _emailFocus = FocusNode();

  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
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
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.navyBlue,
        resizeToAvoidBottomInset: true,
        body: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            final isLoading = state is AuthLoading;
            final error = state is AuthError ? state.message : null;
            final sent = state is AuthEmailSent;

            return Stack(
              children: [
                AuthBackground(size: Size(1.sw, 1.sh)),
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: FadeTransition(
                              opacity: _fadeAnim,
                              child: SlideTransition(
                                position: _slideAnim,
                                child: Column(
                                  children: [
                                    // ── Top ─────────────────────
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: AppDimens.paddingH.w,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(height: 40.h),
                                          Row(
                                            children: [
                                              GestureDetector(
                                                onTap: () =>
                                                    Navigator.pop(context),
                                                child: Container(
                                                  width: 38.r,
                                                  height: 38.r,
                                                  decoration: BoxDecoration(
                                                    color: Colors.white
                                                        .withOpacity(0.12),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10.r),
                                                  ),
                                                  child: const Icon(
                                                    Icons.arrow_back_rounded,
                                                    color: AppColors.cream,
                                                    size: 20,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 14.w),
                                              const AppLogoBadge(),
                                            ],
                                          ),
                                          SizedBox(height: 24.h),
                                          const AuthHeadline(
                                            title: 'Reset password',
                                            subtitle:
                                                "We'll send a reset link to your email",
                                          ),
                                          SizedBox(height: 24.h),
                                        ],
                                      ),
                                    ),

                                    // ── Bottom ───────────────────
                                    Expanded(
                                      child: Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: AppColors.cream,
                                          borderRadius:
                                              BorderRadius.vertical(
                                            top: Radius.circular(
                                                AppDimens.radiusCard.r),
                                          ),
                                        ),
                                        padding: EdgeInsets.fromLTRB(
                                          AppDimens.paddingH.w,
                                          36.h,
                                          AppDimens.paddingH.w,
                                          24.h + bottomInset,
                                        ),
                                        child: Form(
                                          key: _formKey,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Forgot your password?',
                                                style:
                                                    AppTextStyles.pageTitle,
                                              ),
                                              SizedBox(height: 4.h),
                                              Text(
                                                'Enter the email linked to your account and we\'ll send you a reset link.',
                                                style:
                                                    AppTextStyles.caption,
                                              ),
                                              SizedBox(height: 32.h),

                                              if (sent) ...[
                                                AppSuccessBanner(
                                                  message:
                                                      'Reset link sent! Check your inbox.',
                                                ),
                                                SizedBox(height: 24.h),
                                                AppTextField(
                                                  controller: _emailCtrl,
                                                  label: 'Email',
                                                  icon: Icons.email_outlined,
                                                  enabled: false,
                                                ),
                                              ] else ...[
                                                AppTextField(
                                                  controller: _emailCtrl,
                                                  focusNode: _emailFocus,
                                                  label: 'Email',
                                                  icon:
                                                      Icons.email_outlined,
                                                  keyboardType:
                                                      TextInputType
                                                          .emailAddress,
                                                  textInputAction:
                                                      TextInputAction.done,
                                                  onEditingComplete: _submit,
                                                  validator: (v) {
                                                    if (v == null ||
                                                        v.trim().isEmpty) {
                                                      return 'Please enter your email';
                                                    }
                                                    if (!v.contains('@')) {
                                                      return 'Enter a valid email';
                                                    }
                                                    return null;
                                                  },
                                                ),
                                              ],

                                              if (error != null) ...[
                                                SizedBox(height: 16.h),
                                                AppErrorBanner(
                                                    message: error),
                                              ],

                                              SizedBox(height: 30.h),

                                              sent
                                                  ? AppOutlinedButton(
                                                      label:
                                                          'Back to Sign In',
                                                      icon: Icons
                                                          .arrow_back_rounded,
                                                      onTap: () =>
                                                          Navigator.pushNamedAndRemoveUntil(
                                                        context,
                                                        AppRoutes.login,
                                                        (_) => false,
                                                      ),
                                                    )
                                                  : AppButton(
                                                      label:
                                                          'Send Reset Link',
                                                      onTap: _submit,
                                                      isLoading:
                                                          isLoading,
                                                      icon: Icons
                                                          .send_rounded,
                                                    ),

                                              SizedBox(height: 20.h),

                                              if (!sent) ...[
                                                const AuthDividerRow(
                                                  label:
                                                      'Remember your password?',
                                                ),
                                                SizedBox(height: 16.h),
                                                AppOutlinedButton(
                                                  label:
                                                      'Back to Sign In',
                                                  onTap: () =>
                                                      Navigator.pop(
                                                          context),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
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
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}