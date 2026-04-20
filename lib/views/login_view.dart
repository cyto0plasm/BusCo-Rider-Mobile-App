import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../core/app_constants.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> with SingleTickerProviderStateMixin {
  final _formKey         = GlobalKey<FormState>();
  final _identifierCtrl  = TextEditingController();
  final _passwordCtrl    = TextEditingController();
  final _identifierFocus = FocusNode();
  final _passwordFocus   = FocusNode();

  bool _passwordVisible = false;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fadeAnim  = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _identifierCtrl.dispose();
    _passwordCtrl.dispose();
    _identifierFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    Navigator.pushReplacementNamed(context, AppRoutes.home);
    // if (!_formKey.currentState!.validate()) return;
    // FocusScope.of(context).unfocus();
    // final auth    = context.read<AuthController>();
    // final success = await auth.login(
    //   _identifierCtrl.text.trim(),
    //   _passwordCtrl.text.trim(),
    // );
    // if (success && mounted) {
    //   Navigator.pushReplacementNamed(context, AppRoutes.home);
    // }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.navyBlue,
        body: Stack(
          children: [
            // ── Decorative background ──
            _Background(size: size),

            // ── Content ──
            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: SizedBox(
                      height: size.height -
                          MediaQuery.of(context).padding.top -
                          MediaQuery.of(context).padding.bottom,
                      child: Column(
                        children: [
                          // Top section — logo + headline
                          Expanded(
                            flex: 4,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 28),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 40),
                                  _LogoBadge(),
                                  const Spacer(),
                                  _Headline(),
                                  const SizedBox(height: 32),
                                ],
                              ),
                            ),
                          ),

                          // Bottom section — form card
                          Expanded(
                            flex: 6,
                            child: _FormCard(
                              formKey: _formKey,
                              identifierCtrl: _identifierCtrl,
                              passwordCtrl: _passwordCtrl,
                              identifierFocus: _identifierFocus,
                              passwordFocus: _passwordFocus,
                              passwordVisible: _passwordVisible,
                              onTogglePassword: () =>
                                  setState(() => _passwordVisible = !_passwordVisible),
                              onLogin: _handleLogin,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Background Decoration ────────────────────────────────────────────────────
class _Background extends StatelessWidget {
  final Size size;
  const _Background({required this.size});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Top-right arc
        Positioned(
          top: -size.width * 0.35,
          right: -size.width * 0.2,
          child: Container(
            width:  size.width * 0.75,
            height: size.width * 0.75,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.skyBlue.withOpacity(0.30),
                  AppColors.skyBlue.withOpacity(0.0),
                ],
              ),
            ),
          ),
        ),
        // Bottom-left arc
        Positioned(
          bottom: size.height * 0.28,
          left: -size.width * 0.25,
          child: Container(
            width:  size.width * 0.6,
            height: size.width * 0.6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.lightBlue.withOpacity(0.18),
                  AppColors.lightBlue.withOpacity(0.0),
                ],
              ),
            ),
          ),
        ),
        // Subtle diagonal line accent
        Positioned(
          top: size.height * 0.12,
          left: 0, right: 0,
          child: Divider(
            color: Colors.white.withOpacity(0.05),
            thickness: 0.5,
            indent: 28, endIndent: 28,
          ),
        ),
      ],
    );
  }
}

// ─── Logo Badge ───────────────────────────────────────────────────────────────
class _LogoBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: AppColors.lightBlue,
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                color: AppColors.lightBlue.withOpacity(0.4),
                blurRadius: 16, offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.directions_bus_rounded,
            color: AppColors.navyBlue,
            size: 26,
          ),
        ),
        const SizedBox(width: 12),
        const Text(
          'RideWave',
          style: TextStyle(
            color: AppColors.cream,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

// ─── Headline ─────────────────────────────────────────────────────────────────
class _Headline extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Welcome back',
          style: TextStyle(
            color: AppColors.cream,
            fontSize: 32,
            fontWeight: FontWeight.w700,
            height: 1.15,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Sign in to your account to continue',
          style: TextStyle(
            color: AppColors.lightBlue.withOpacity(0.75),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

// ─── Form Card ────────────────────────────────────────────────────────────────
class _FormCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController identifierCtrl;
  final TextEditingController passwordCtrl;
  final FocusNode identifierFocus;
  final FocusNode passwordFocus;
  final bool passwordVisible;
  final VoidCallback onTogglePassword;
  final VoidCallback onLogin;

  const _FormCard({
    required this.formKey,
    required this.identifierCtrl,
    required this.passwordCtrl,
    required this.identifierFocus,
    required this.passwordFocus,
    required this.passwordVisible,
    required this.onTogglePassword,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.fromLTRB(28, 36, 28, 24),
      child: Form(
        key: formKey,
        child: Consumer<AuthController>(
          builder: (context, auth, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section label
                const Text(
                  'Account Login',
                  style: TextStyle(
                    color: AppColors.navyBlue,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Enter your credentials below',
                  style: TextStyle(
                    color: AppColors.navyBlue.withOpacity(0.45),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 28),

                // ── Identifier field ──
                _LoginField(
                  controller: identifierCtrl,
                  focusNode: identifierFocus,
                  label: 'Phone or Email',
                  icon: Icons.person_outline_rounded,
                  textInputAction: TextInputAction.next,
                  keyboardType: TextInputType.emailAddress,
                  onEditingComplete: () => FocusScope.of(context).requestFocus(passwordFocus),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Please enter your phone or email';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ── Password field ──
                _LoginField(
                  controller: passwordCtrl,
                  focusNode: passwordFocus,
                  label: 'Password',
                  icon: Icons.lock_outline_rounded,
                  obscure: !passwordVisible,
                  textInputAction: TextInputAction.done,
                  onEditingComplete: onLogin,
                  suffixIcon: GestureDetector(
                    onTap: onTogglePassword,
                    child: Icon(
                      passwordVisible
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.navyBlue.withOpacity(0.4),
                      size: 20,
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Please enter your password';
                    if (v.length < 6) return 'Password must be at least 6 characters';
                    return null;
                  },
                ),

                // ── Forgot password ──
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.skyBlue,
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    ),
                    child: const Text(
                      'Forgot password?',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                // ── Auth error banner ──
                if (auth.errorMessage != null) ...[
                  const SizedBox(height: 4),
                  _ErrorBanner(message: auth.errorMessage!),
                  const SizedBox(height: 12),
                ],

                const Spacer(),

                // ── Sign In button ──
                _SignInButton(isLoading: auth.isLoading, onTap: onLogin),
                const SizedBox(height: 20),

                // ── Divider ──
                Row(children: [
                  Expanded(child: Divider(color: AppColors.navyBlue.withOpacity(0.12))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      'New to RideWave?',
                      style: TextStyle(
                        color: AppColors.navyBlue.withOpacity(0.4),
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: AppColors.navyBlue.withOpacity(0.12))),
                ]),
                const SizedBox(height: 16),

                // ── Register button ──
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.navyBlue,
                      side: BorderSide(color: AppColors.navyBlue.withOpacity(0.25), width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text(
                      'Create an Account',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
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

// ─── Login Field ──────────────────────────────────────────────────────────────
class _LoginField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final IconData icon;
  final bool obscure;
  final TextInputAction textInputAction;
  final TextInputType? keyboardType;
  final VoidCallback? onEditingComplete;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;

  const _LoginField({
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.icon,
    this.obscure = false,
    required this.textInputAction,
    this.keyboardType,
    this.onEditingComplete,
    this.suffixIcon,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscure,
      textInputAction: textInputAction,
      keyboardType: keyboardType,
      onEditingComplete: onEditingComplete,
      validator: validator,
      style: const TextStyle(
        color: AppColors.navyBlue,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: AppColors.navyBlue.withOpacity(0.5),
          fontSize: 14,
        ),
        floatingLabelStyle: const TextStyle(
          color: AppColors.skyBlue,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Icon(icon, color: AppColors.skyBlue, size: 20),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 52),
        suffixIcon: suffixIcon != null
            ? Padding(padding: const EdgeInsets.only(right: 14), child: suffixIcon)
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.lightBlue.withOpacity(0.35), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.lightBlue.withOpacity(0.35), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.skyBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.danger, width: 2),
        ),
        errorStyle: const TextStyle(
          color: AppColors.danger,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ─── Error Banner ─────────────────────────────────────────────────────────────
class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.danger.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.danger.withOpacity(0.25), width: 1),
      ),
      child: Row(children: [
        const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              color: AppColors.danger,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ]),
    );
  }
}

// ─── Sign In Button ───────────────────────────────────────────────────────────
class _SignInButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onTap;
  const _SignInButton({required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: isLoading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.navyBlue,
          foregroundColor: AppColors.cream,
          disabledBackgroundColor: AppColors.navyBlue.withOpacity(0.6),
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22, height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Sign In',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.2),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
      ),
    );
  }
}
