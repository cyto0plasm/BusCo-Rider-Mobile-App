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
  String get authWelcomeBack => 'مرحباً بعودتك';

  @override
  String get authSignInSubtitle => 'سجّل دخولك للمتابعة';

  @override
  String get authAccountLogin => 'تسجيل الدخول';

  @override
  String get authCredentialsSubtitle => 'أدخل بياناتك أدناه';

  @override
  String get authEmail => 'البريد الإلكتروني';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get authEmailRequired => 'البريد الإلكتروني مطلوب';

  @override
  String get authEmailInvalid => 'أدخل بريداً إلكترونياً صحيحاً';

  @override
  String get authPasswordRequired => 'كلمة المرور مطلوبة';

  @override
  String get authPasswordTooShort => 'يجب أن تكون 6 أحرف على الأقل';

  @override
  String get authSignIn => 'تسجيل الدخول';

  @override
  String get authNewToApp => 'جديد على باصكو رايدر؟';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authLoggedIn => 'تم تسجيل الدخول بنجاح';

  @override
  String authWelcomeUser(Object name) {
    return 'أهلاً بعودتك، $name!';
  }

  @override
  String get authFullName => 'الاسم الكامل';

  @override
  String get authPhoneNumber => 'رقم الهاتف';

  @override
  String get authConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get authNameRequired => 'الاسم مطلوب';

  @override
  String get authNameTooShort => 'يجب أن يكون الاسم 3 أحرف على الأقل';

  @override
  String get authPhoneRequired => 'رقم الهاتف مطلوب';

  @override
  String get authPhoneInvalid => 'أدخل رقم هاتف صحيح';

  @override
  String get authPasswordTooShortLong =>
      'يجب أن تكون كلمة المرور 8 أحرف على الأقل';

  @override
  String get authConfirmPasswordRequired => 'يرجى تأكيد كلمة المرور';

  @override
  String get authPasswordsDoNotMatch => 'كلمات المرور غير متطابقة';

  @override
  String get authYourDetails => 'بياناتك';

  @override
  String get authFillFieldsBelow => 'أدخل البيانات في الحقول أدناه';

  @override
  String get authCreateAccountButton => 'إنشاء الحساب';

  @override
  String get authAlreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get authSignInLink => 'تسجيل الدخول';

  @override
  String get authJoinSubtitle => 'انضم إلى باصكو وابدأ رحلتك';

  @override
  String get authResetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get authResetPasswordSubtitle => 'سنرسل رابط إعادة التعيين إلى بريدك';

  @override
  String get authForgotYourPassword => 'نسيت كلمة المرور؟';

  @override
  String get authResetPasswordCaption =>
      'أدخل البريد الإلكتروني المرتبط بحسابك وسنرسل لك رابط إعادة التعيين.';

  @override
  String get authResetLinkSent => 'تم إرسال الرابط! تحقق من بريدك الوارد.';

  @override
  String get authSendResetLink => 'إرسال رابط إعادة التعيين';

  @override
  String get authBackToSignIn => 'العودة لتسجيل الدخول';

  @override
  String get authRememberPassword => 'تتذكر كلمة المرور؟';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navWallet => 'المحفظة';

  @override
  String get navTrips => 'الرحلات';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get navScan => 'مسح';

  @override
  String get transfers => 'التحويلات';

  @override
  String get sendMoney => 'إرسال أموال';

  @override
  String get noTransfersYet => 'لا توجد تحويلات بعد';

  @override
  String get recipientPhone => 'رقم هاتف المستلم';

  @override
  String get amountEgp => 'المبلغ (ج.م)';

  @override
  String get enterValidAmount => 'أدخل مبلغاً صحيحاً';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get send => 'إرسال';

  @override
  String transferSentSuccess(Object amount) {
    return 'تم إرسال $amount ج.م بنجاح';
  }

  @override
  String get homeGreetingMorning => 'صباح الخير،';

  @override
  String get homeGreetingAfternoon => 'مساء الخير،';

  @override
  String get homeGreetingEvening => 'مساء الخير،';

  @override
  String get homeWhereAreYou => 'أين أنت؟';

  @override
  String get homeNearbyStops => 'المواقف القريبة';

  @override
  String get locationDetecting => 'جاري تحديد موقعك…';

  @override
  String get locationUnavailable => 'الموقع غير متاح';

  @override
  String get homeLookingForStops => 'جارٍ البحث عن مواقف قريبة…';

  @override
  String get busNow => 'الآن';

  @override
  String get walletBalance => 'رصيد المحفظة';

  @override
  String get walletNoWalletLinked => 'لا توجد محفظة مرتبطة';

  @override
  String get walletTopUp => 'شحن';

  @override
  String get tripsToday => 'رحلات اليوم';

  @override
  String get tripsSeeAll => 'عرض الكل';

  @override
  String get tripsNoTripsToday => 'لا توجد رحلات اليوم حتى الآن.';

  @override
  String get favBusTitle => 'الحافلة المفضلة';

  @override
  String get favBusNone => 'لم يتم تحديد حافلة مفضلة';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get profileSettings => 'الإعدادات';

  @override
  String get profileAccountInfo => 'معلومات الحساب';

  @override
  String get profileFullName => 'الاسم الكامل';

  @override
  String get profileEmail => 'البريد الإلكتروني';

  @override
  String get profilePhone => 'رقم الهاتف';

  @override
  String get profileTransitCard => 'بطاقة النقل';

  @override
  String get profileNoCard => 'لا توجد بطاقة مضافة';

  @override
  String profileIssued(Object date) {
    return 'تم الإصدار $date';
  }

  @override
  String get profileWallet => 'المحفظة';

  @override
  String get profileBalance => 'الرصيد';

  @override
  String get profileBlocked => 'موقوفة';

  @override
  String get profileActive => 'نشطة';

  @override
  String profileEdit(Object field) {
    return 'تعديل $field';
  }

  @override
  String get profileSaveChanges => 'حفظ التغييرات';

  @override
  String get profileTakePhoto => 'التقاط صورة';

  @override
  String get profileChooseGallery => 'اختيار من المعرض';

  @override
  String get tripHistoryTitle => 'سجل الرحلات';

  @override
  String get tripAllLoaded => 'تم تحميل جميع الرحلات';

  @override
  String get tripToday => 'اليوم';

  @override
  String get tripYesterday => 'أمس';

  @override
  String get tripDone => 'مكتملة';

  @override
  String get tripActive => 'نشطة';

  @override
  String get tripNoTrips => 'لا توجد رحلات بعد';

  @override
  String get tripNoTripsSubtitle => 'سيظهر سجل رحلاتك هنا';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsClearAll => 'مسح الكل';

  @override
  String get notificationsToday => 'اليوم';

  @override
  String get notificationsEarlier => 'الأقدم';

  @override
  String get notificationsJustNow => 'الآن';

  @override
  String notificationsMinutesAgo(Object count) {
    return 'منذ $count دقيقة';
  }

  @override
  String notificationsHoursAgo(Object count) {
    return 'منذ $count ساعة';
  }

  @override
  String notificationsDaysAgo(Object count) {
    return 'منذ $count يوم';
  }

  @override
  String get notificationsEmptyTitle => 'لا يوجد جديد';

  @override
  String get notificationsEmptySubtitle => 'لا توجد إشعارات حالياً';

  @override
  String get wallet => 'المحفظة';

  @override
  String get recentTrips => 'الرحلات الأخيرة';

  @override
  String transactionsCount(Object count) {
    return '$count معاملة';
  }

  @override
  String get availableBalance => 'الرصيد المتاح';

  @override
  String get spentThisMonth => 'المصروف هذا الشهر';

  @override
  String get tripsThisMonth => 'الرحلات هذا الشهر';

  @override
  String get tripSingular => 'رحلة';

  @override
  String get tripPlural => 'رحلات';

  @override
  String get topUp => 'شحن الرصيد';

  @override
  String tripNumber(Object id) {
    return 'الرحلة #$id';
  }

  @override
  String get done => 'مكتملة';

  @override
  String get active => 'نشطة';

  @override
  String get noTripsYet => 'لا توجد رحلات بعد';

  @override
  String get fareHistoryEmpty => 'سجل المدفوعات سيظهر هنا';

  @override
  String get somethingWentWrong => 'حدث خطأ ما';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get refresh => 'تحديث';

  @override
  String get tripTotalTrips => 'إجمالي الرحلات';

  @override
  String get tripCompleted => 'مكتملة';

  @override
  String get tripTotalSpent => 'إجمالي المصروفات';

  @override
  String get tripThisPeriod => 'خلال هذه الفترة';

  @override
  String get km => 'كم';

  @override
  String get walletTopUpTitle => 'شحن المحفظة';

  @override
  String get walletCurrentBalance => 'الرصيد الحالي';

  @override
  String get walletQuickAmounts => 'مبالغ سريعة';

  @override
  String get walletEnterAmount => 'أدخل المبلغ';

  @override
  String get walletPayWith => 'الدفع بواسطة';

  @override
  String get walletCardTitle => 'بطاقة ائتمان / خصم';

  @override
  String get walletCardSubtitle => 'فيزا، ماستركارد عبر Paymob';

  @override
  String get walletFawryTitle => 'فوري';

  @override
  String get walletFawrySubtitle => 'ادفع في أي منفذ فوري';

  @override
  String get walletSecureNote => 'مدفوعات آمنة عبر Paymob';

  @override
  String get walletSelectAmount => 'اختر مبلغ';

  @override
  String get walletAmountHint => '0.00';

  @override
  String get currencyPrefix => 'ج.م';

  @override
  String walletPayAmount(Object amount) {
    return 'ادفع $amount ج.م';
  }

  @override
  String get tripDetailsTitle => 'تفاصيل الرحلة';

  @override
  String get tripStatusCompleted => 'مكتملة';

  @override
  String get tripStatusInProgress => 'جارية';

  @override
  String get tripFareCharged => 'الأجرة';

  @override
  String get tripBoardedAt => 'وقت الصعود';

  @override
  String get tripAlightedAt => 'وقت النزول';

  @override
  String get tripDuration => 'المدة';

  @override
  String get tripDistance => 'المسافة';

  @override
  String get tripId => 'رقم الرحلة';

  @override
  String get tripCardId => 'رقم البطاقة';

  @override
  String get settings => 'الإعدادات';

  @override
  String get preferences => 'التفضيلات';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get profile_subtitle => 'الاسم والبريد والصورة';

  @override
  String get language => 'اللغة';

  @override
  String get appearance => 'المظهر';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get font_size => 'حجم الخط';

  @override
  String get account => 'الحساب';

  @override
  String get reset_password => 'إعادة تعيين كلمة المرور';

  @override
  String get change_email => 'تغيير البريد الإلكتروني';

  @override
  String get sign_out => 'تسجيل الخروج';

  @override
  String get delete_account => 'حذف الحساب';

  @override
  String get legal => 'قانوني';

  @override
  String get privacy_policy => 'سياسة الخصوصية';

  @override
  String get terms_of_service => 'شروط الاستخدام';

  @override
  String get sign_out_title => 'تسجيل الخروج';

  @override
  String get sign_out_message => 'هل أنت متأكد أنك تريد تسجيل الخروج؟';

  @override
  String get delete_account_title => 'حذف الحساب';

  @override
  String get delete_account_message =>
      'هذا الإجراء نهائي ولا يمكن التراجع عنه. سيتم حذف جميع بياناتك.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get apply => 'تطبيق';

  @override
  String get text_size => 'حجم النص';

  @override
  String get text_size_desc => 'تحكم في شكل النص داخل التطبيق';

  @override
  String get preview_title => 'عنوان تجريبي';

  @override
  String get preview_desc => 'هذا شكل النص داخل التطبيق.';

  @override
  String get quick_amounts => 'المبالغ السريعة';

  @override
  String get enter_amount => 'أو أدخل مبلغ';

  @override
  String get pay_with => 'الدفع بواسطة';

  @override
  String get credit_card => 'بطاقة ائتمان / خصم';

  @override
  String get fawry => 'فوري';

  @override
  String get secured_by => 'مؤمن بواسطة Paymob';

  @override
  String get select_amount => 'اختر مبلغ';

  @override
  String get activeTripBanner => 'لديك رحلة نشطة قيد التنفيذ';

  @override
  String get tripFinishCurrentFirst => 'من فضلك أنهِ الرحلة الحالية أولاً';

  @override
  String get locationOpenSettings => 'اعدادات';

  @override
  String get locationEnableGps => 'تفعيل الموقع';

  @override
  String get locationPermissionDenied => 'إذن الموقع مطلوب';

  @override
  String get locationTimeout => 'تعذّر تحديد موقعك';
}
