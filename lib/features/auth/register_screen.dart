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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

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
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      password: _passwordCtrl.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.navyBlue,
        resizeToAvoidBottomInset: true,
        body: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is AuthSuccess) {
              Navigator.pushReplacementNamed(context, AppRoutes.home);
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading;
            final error = state is AuthError ? state.message : null;
            final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

            return Stack(
              children: [
                AuthBackground(size: Size(1.sw, 1.sh)),
                SafeArea(
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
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
                                child: Column(
                                  children: [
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
                                                      10.r,
                                                    ),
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
                                            title: 'Create account',
                                            subtitle:
                                                'Join RideWave and start riding',
                                          ),
                                          SizedBox(height: 24.h),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: AppColors.cream,
                                          borderRadius: BorderRadius.vertical(
                                            top: Radius.circular(
                                              AppDimens.radiusCard.r,
                                            ),
                                          ),
                                        ),
                                        padding: EdgeInsets.fromLTRB(
                                          AppDimens.paddingH.w,
                                          32.h,
                                          AppDimens.paddingH.w,
                                          24.h + bottomInset,
                                        ),
                                        child: Form(
                                          key: _formKey,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Your details',
                                                style: AppTextStyles.pageTitle,
                                              ),
                                              SizedBox(height: 4.h),
                                              Text(
                                                'Fill in the fields below',
                                                style: AppTextStyles.caption,
                                              ),
                                              SizedBox(height: 24.h),
                                              AppTextField(
                                                controller: _nameCtrl,
                                                focusNode: _nameFocus,
                                                nextFocusNode: _emailFocus,
                                                label: 'Full Name',
                                                icon:
                                                    Icons.person_outline_rounded,
                                                textInputAction:
                                                    TextInputAction.next,
                                                validator: (v) {
                                                  if (v == null ||
                                                      v.trim().isEmpty) {
                                                    return 'Please enter your name';
                                                  }
                                                  if (v.trim().length < 3) {
                                                    return 'Name must be at least 3 characters';
                                                  }
                                                  return null;
                                                },
                                              ),
                                              SizedBox(height: 14.h),
                                              AppTextField(
                                                controller: _emailCtrl,
                                                focusNode: _emailFocus,
                                                nextFocusNode: _phoneFocus,
                                                label: 'Email',
                                                icon: Icons.email_outlined,
                                                keyboardType:
                                                    TextInputType.emailAddress,
                                                textInputAction:
                                                    TextInputAction.next,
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
                                              SizedBox(height: 14.h),
                                              AppTextField(
                                                controller: _phoneCtrl,
                                                focusNode: _phoneFocus,
                                                nextFocusNode: _passwordFocus,
                                                label: 'Phone Number',
                                                icon: Icons.phone_outlined,
                                                keyboardType: TextInputType.phone,
                                                textInputAction:
                                                    TextInputAction.next,
                                                validator: (v) {
                                                  if (v == null ||
                                                      v.trim().isEmpty) {
                                                    return 'Please enter your phone number';
                                                  }
                                                  if (v.trim().length < 10) {
                                                    return 'Enter a valid phone number';
                                                  }
                                                  return null;
                                                },
                                              ),
                                              SizedBox(height: 14.h),
                                              AppPasswordField(
                                                controller: _passwordCtrl,
                                                focusNode: _passwordFocus,
                                                nextFocusNode: _confirmFocus,
                                                label: 'Password',
                                                textInputAction:
                                                    TextInputAction.next,
                                                validator: (v) {
                                                  if (v == null || v.isEmpty) {
                                                    return 'Please enter a password';
                                                  }
                                                  if (v.length < 8) {
                                                    return 'Password must be at least 8 characters';
                                                  }
                                                  return null;
                                                },
                                              ),
                                              SizedBox(height: 14.h),
                                              AppPasswordField(
                                                controller: _confirmCtrl,
                                                focusNode: _confirmFocus,
                                                label: 'Confirm Password',
                                                textInputAction:
                                                    TextInputAction.done,
                                                onEditingComplete: _submit,
                                                validator: (v) {
                                                  if (v == null ||
                                                      v.isEmpty) {
                                                    return 'Please confirm your password';
                                                  }
                                                  if (v != _passwordCtrl.text) {
                                                    return 'Passwords do not match';
                                                  }
                                                  return null;
                                                },
                                              ),
                                              if (error != null) ...[
                                                SizedBox(height: 16.h),
                                                AppErrorBanner(message: error),
                                              ],
                                              SizedBox(height: 28.h),
                                              AppButton(
                                                label: 'Create Account',
                                                onTap: _submit,
                                                isLoading: isLoading,
                                                icon:
                                                    Icons.arrow_forward_rounded,
                                              ),
                                              SizedBox(height: 20.h),
                                              const AuthDividerRow(
                                                label:
                                                    'Already have an account?',
                                              ),
                                              SizedBox(height: 16.h),
                                              AppOutlinedButton(
                                                label: 'Sign In',
                                                onTap: () =>
                                                    Navigator.pop(context),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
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