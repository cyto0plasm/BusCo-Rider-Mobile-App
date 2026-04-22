// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'باصكو رايدر';

  @override
  String get welcomeBack => 'مرحباً بعودتك';

  @override
  String get signInSubtitle => 'سجّل دخولك للمتابعة';

  @override
  String get accountLogin => 'تسجيل الدخول';

  @override
  String get credentialsSubtitle => 'أدخل بياناتك أدناه';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get emailRequired => 'البريد الإلكتروني مطلوب';

  @override
  String get emailInvalid => 'أدخل بريداً إلكترونياً صحيحاً';

  @override
  String get passwordRequired => 'كلمة المرور مطلوبة';

  @override
  String get passwordTooShort => 'يجب أن تكون 6 أحرف على الأقل';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get newToApp => 'جديد على باصكو رايدر؟';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get loggedIn => 'تم تسجيل الدخول بنجاح';

  @override
  String welcomeUser(String name) {
    return 'أهلاً بعودتك، $name!';
  }
}
