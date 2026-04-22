// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'BusCo Rider';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get signInSubtitle => 'Sign in to your account to continue';

  @override
  String get accountLogin => 'Account Login';

  @override
  String get credentialsSubtitle => 'Enter your credentials below';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get emailRequired => 'Please enter your email';

  @override
  String get emailInvalid => 'Enter a valid email address';

  @override
  String get passwordRequired => 'Please enter your password';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get signIn => 'Sign In';

  @override
  String get newToApp => 'New to BusCo Rider?';

  @override
  String get createAccount => 'Create an Account';

  @override
  String get loggedIn => 'Logged in successfully';

  @override
  String welcomeUser(String name) {
    return 'Welcome back, $name!';
  }
}
