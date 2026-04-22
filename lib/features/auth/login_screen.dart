import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:rider_app/core/app_constants.dart';
import 'package:rider_app/core/helpers/routing_extensions.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/features/auth/auth_widgets.dart';
import 'package:rider_app/features/widgets/app_button.dart';
import 'package:rider_app/features/widgets/app_text_field.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/features/widgets/lang_switcher.dart';
import 'package:rider_app/core/localization/localization_ext.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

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
    _passwordCtrl.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    // ✅ Just call login — BlocConsumer listener handles the navigation
    context.read<AuthCubit>().login(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text.trim(),
        );
  
  }

  @override
@override
Widget build(BuildContext context) {
  return AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.navyBlue,
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            context.pushNamedAndRemoveUntil(
              AppRoutes.home,
              predicate: (_) => false,
            );
          }
        },
        builder: (context, state) {
          final keyboardH = MediaQuery.viewInsetsOf(context).bottom;

          return Stack(
            children: [
              AuthBackground(size: Size(1.sw, 1.sh)),

              SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: 1.sh),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          // ── Top Section ──────────────────────────
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppDimens.paddingH.w,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 40.h),

                                const Row(
                                  children: [AppLogoBadge()],
                                ),

                                SizedBox(height: 48.h),

                                AuthHeadline(
                                  title: context.l.welcomeBack,
                                  subtitle: context.l.signInSubtitle,
                                ),

                                SizedBox(height: 32.h),
                              ],
                            ),
                          ),

                          // ── Bottom Section (fills remaining) ─────
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: AppColors.cream,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(
                                      AppDimens.radiusCard.r),
                                ),
                              ),
                              padding: EdgeInsets.fromLTRB(
                                AppDimens.paddingH.w,
                                36.h,
                                AppDimens.paddingH.w,
                                24.h + keyboardH,
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.l.accountLogin,
                                      style: AppTextStyles.pageTitle,
                                    ),

                                    SizedBox(height: 4.h),

                                    Text(
                                      context.l.credentialsSubtitle,
                                      style: AppTextStyles.caption,
                                    ),

                                    SizedBox(height: 28.h),

                                    AppTextField(
                                      controller: _emailCtrl,
                                      focusNode: _emailFocus,
                                      nextFocusNode: _passwordFocus,
                                      label: context.l.email,
                                      icon: Icons.email_outlined,
                                      keyboardType:
                                          TextInputType.emailAddress,
                                      textInputAction:
                                          TextInputAction.next,
                                      validator: (v) {
                                        if (v == null || v.trim().isEmpty) {
                                          return 'Please enter your email';
                                        }
                                        if (!v.contains('@')) {
                                          return 'Enter a valid email';
                                        }
                                        return null;
                                      },
                                    ),

                                    SizedBox(height: 16.h),

                                    AppPasswordField(
                                      controller: _passwordCtrl,
                                      focusNode: _passwordFocus,
                                      textInputAction:
                                          TextInputAction.done,
                                      onEditingComplete: _submit,
                                      validator: (v) {
                                        if (v == null || v.isEmpty) {
                                          return 'Please enter your password';
                                        }
                                        if (v.length < 6) {
                                          return 'Password must be at least 6 characters';
                                        }
                                        return null;
                                      },
                                    ),

                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: () => Navigator.pushNamed(
                                          context,
                                          AppRoutes.resetPassword,
                                        ),
                                        style: TextButton.styleFrom(
                                          foregroundColor:
                                              AppColors.skyBlue,
                                        ),
                                        child: Text(
                                          context.l.forgotPassword,
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),

                                    if (state is AuthError) ...[
                                      AppErrorBanner(
                                          message: state.message),
                                      SizedBox(height: 12.h),
                                    ],

                                    AppButton(
                                      label: context.l.signIn,
                                      onTap: _submit,
                                      isLoading:
                                          state is AuthLoading,
                                      icon: Icons.arrow_forward_rounded,
                                    ),

                                    SizedBox(height: 20.h),

                                    AuthDividerRow(
                                        label: context.l.newToApp),

                                    SizedBox(height: 16.h),

                                    AppOutlinedButton(
                                      label: context.l.createAccount,
                                      onTap: () => Navigator.pushNamed(
                                        context,
                                        AppRoutes.register,
                                      ),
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
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}}