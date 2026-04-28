// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'BusCo';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get signInSubtitle => 'Sign in to continue';

  @override
  String get accountLogin => 'Account Login';

  @override
  String get credentialsSubtitle => 'Enter your details below';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get emailRequired => 'Please enter your email';

  @override
  String get emailInvalid => 'Enter a valid email';

  @override
  String get passwordRequired => 'Please enter your password';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get signIn => 'Sign In';

  @override
  String get newToApp => 'New to BusCo Rider?';

  @override
  String get createAccount => 'Create Account';

  @override
  String get loggedIn => 'Logged in successfully';

  @override
  String welcomeUser(Object name) {
    return 'Welcome back, $name!';
  }

  @override
  String get fullName => 'Full Name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get nameRequired => 'Please enter your name';

  @override
  String get nameTooShort => 'Name must be at least 3 characters';

  @override
  String get phoneRequired => 'Please enter your phone number';

  @override
  String get phoneInvalid => 'Enter a valid phone number';

  @override
  String get passwordTooShortLong => 'Password must be at least 8 characters';

  @override
  String get confirmPasswordRequired => 'Please confirm your password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get yourDetails => 'Your details';

  @override
  String get fillFieldsBelow => 'Fill in the fields below';

  @override
  String get createAccountButton => 'Create Account';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get signInLink => 'Sign In';

  @override
  String get joinSubtitle => 'Join BusCo and start riding';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get resetPasswordSubtitle => 'We\'ll send a reset link to your email';

  @override
  String get forgotYourPassword => 'Forgot your password?';

  @override
  String get resetPasswordCaption =>
      'Enter the email linked to your account and we\'ll send you a reset link.';

  @override
  String get resetLinkSent => 'Reset link sent! Check your inbox.';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get backToSignIn => 'Back to Sign In';

  @override
  String get rememberPassword => 'Remember your password?';
}
