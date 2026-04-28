// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'باصكو';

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
  String welcomeUser(Object name) {
    return 'أهلاً بعودتك، $name!';
  }

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get nameRequired => 'الاسم مطلوب';

  @override
  String get nameTooShort => 'يجب أن يكون الاسم 3 أحرف على الأقل';

  @override
  String get phoneRequired => 'رقم الهاتف مطلوب';

  @override
  String get phoneInvalid => 'أدخل رقم هاتف صحيح';

  @override
  String get passwordTooShortLong => 'يجب أن تكون كلمة المرور 8 أحرف على الأقل';

  @override
  String get confirmPasswordRequired => 'يرجى تأكيد كلمة المرور';

  @override
  String get passwordsDoNotMatch => 'كلمات المرور غير متطابقة';

  @override
  String get yourDetails => 'بياناتك';

  @override
  String get fillFieldsBelow => 'أدخل البيانات في الحقول أدناه';

  @override
  String get createAccountButton => 'إنشاء الحساب';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get signInLink => 'تسجيل الدخول';

  @override
  String get joinSubtitle => 'انضم إلى باصكو وابدأ رحلتك';

  @override
  String get resetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get resetPasswordSubtitle => 'سنرسل رابط إعادة التعيين إلى بريدك';

  @override
  String get forgotYourPassword => 'نسيت كلمة المرور؟';

  @override
  String get resetPasswordCaption =>
      'أدخل البريد الإلكتروني المرتبط بحسابك وسنرسل لك رابط إعادة التعيين.';

  @override
  String get resetLinkSent => 'تم إرسال الرابط! تحقق من بريدك الوارد.';

  @override
  String get sendResetLink => 'إرسال رابط إعادة التعيين';

  @override
  String get backToSignIn => 'العودة لتسجيل الدخول';

  @override
  String get rememberPassword => 'تتذكر كلمة المرور؟';
}
