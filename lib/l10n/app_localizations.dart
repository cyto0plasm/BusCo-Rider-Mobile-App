import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'BusCo'**
  String get appName;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get authWelcomeBack;

  /// No description provided for @authSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get authSignInSubtitle;

  /// No description provided for @authAccountLogin.
  ///
  /// In en, this message translates to:
  /// **'Account Login'**
  String get authAccountLogin;

  /// No description provided for @authCredentialsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your details below'**
  String get authCredentialsSubtitle;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get authEmailRequired;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get authPasswordRequired;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get authPasswordTooShort;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignIn;

  /// No description provided for @authNewToApp.
  ///
  /// In en, this message translates to:
  /// **'New to BusCo Rider?'**
  String get authNewToApp;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccount;

  /// No description provided for @authLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Logged in successfully'**
  String get authLoggedIn;

  /// No description provided for @authWelcomeUser.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}!'**
  String authWelcomeUser(Object name);

  /// No description provided for @authFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get authFullName;

  /// No description provided for @authPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get authPhoneNumber;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authConfirmPassword;

  /// No description provided for @authNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get authNameRequired;

  /// No description provided for @authNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 3 characters'**
  String get authNameTooShort;

  /// No description provided for @authPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number'**
  String get authPhoneRequired;

  /// No description provided for @authPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get authPhoneInvalid;

  /// No description provided for @authPasswordTooShortLong.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get authPasswordTooShortLong;

  /// No description provided for @authConfirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get authConfirmPasswordRequired;

  /// No description provided for @authPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authPasswordsDoNotMatch;

  /// No description provided for @authYourDetails.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get authYourDetails;

  /// No description provided for @authFillFieldsBelow.
  ///
  /// In en, this message translates to:
  /// **'Fill in the fields below'**
  String get authFillFieldsBelow;

  /// No description provided for @authCreateAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccountButton;

  /// No description provided for @authAlreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authAlreadyHaveAccount;

  /// No description provided for @authSignInLink.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignInLink;

  /// No description provided for @authJoinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join BusCo and start riding'**
  String get authJoinSubtitle;

  /// No description provided for @authResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get authResetPassword;

  /// No description provided for @authResetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a reset link to your email'**
  String get authResetPasswordSubtitle;

  /// No description provided for @authForgotYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get authForgotYourPassword;

  /// No description provided for @authResetPasswordCaption.
  ///
  /// In en, this message translates to:
  /// **'Enter the email linked to your account and we\'ll send you a reset link.'**
  String get authResetPasswordCaption;

  /// No description provided for @authResetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'Reset link sent! Check your inbox.'**
  String get authResetLinkSent;

  /// No description provided for @authSendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get authSendResetLink;

  /// No description provided for @authBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get authBackToSignIn;

  /// No description provided for @authRememberPassword.
  ///
  /// In en, this message translates to:
  /// **'Remember your password?'**
  String get authRememberPassword;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get navWallet;

  /// No description provided for @navTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get navTrips;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get navScan;

  /// No description provided for @transfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get transfers;

  /// No description provided for @sendMoney.
  ///
  /// In en, this message translates to:
  /// **'Send Money'**
  String get sendMoney;

  /// No description provided for @noTransfersYet.
  ///
  /// In en, this message translates to:
  /// **'No transfers yet'**
  String get noTransfersYet;

  /// No description provided for @recipientPhone.
  ///
  /// In en, this message translates to:
  /// **'Recipient\'s Phone Number'**
  String get recipientPhone;

  /// No description provided for @amountEgp.
  ///
  /// In en, this message translates to:
  /// **'Amount (EGP)'**
  String get amountEgp;

  /// No description provided for @enterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get enterValidAmount;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @transferSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Sent {amount} EGP successfully'**
  String transferSentSuccess(Object amount);

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon,'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening,'**
  String get homeGreetingEvening;

  /// No description provided for @homeWhereAreYou.
  ///
  /// In en, this message translates to:
  /// **'Where are you?'**
  String get homeWhereAreYou;

  /// No description provided for @homeNearbyStops.
  ///
  /// In en, this message translates to:
  /// **'NEARBY STOPS'**
  String get homeNearbyStops;

  /// No description provided for @locationDetecting.
  ///
  /// In en, this message translates to:
  /// **'Detecting location…'**
  String get locationDetecting;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable'**
  String get locationUnavailable;

  /// No description provided for @homeLookingForStops.
  ///
  /// In en, this message translates to:
  /// **'Looking for stops near you…'**
  String get homeLookingForStops;

  /// No description provided for @busNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get busNow;

  /// No description provided for @walletBalance.
  ///
  /// In en, this message translates to:
  /// **'Wallet Balance'**
  String get walletBalance;

  /// No description provided for @walletNoWalletLinked.
  ///
  /// In en, this message translates to:
  /// **'No wallet linked'**
  String get walletNoWalletLinked;

  /// No description provided for @walletTopUp.
  ///
  /// In en, this message translates to:
  /// **'Top Up'**
  String get walletTopUp;

  /// No description provided for @tripsToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Trips'**
  String get tripsToday;

  /// No description provided for @tripsSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get tripsSeeAll;

  /// No description provided for @tripsNoTripsToday.
  ///
  /// In en, this message translates to:
  /// **'No trips today yet.'**
  String get tripsNoTripsToday;

  /// No description provided for @favBusTitle.
  ///
  /// In en, this message translates to:
  /// **'Favourite Bus'**
  String get favBusTitle;

  /// No description provided for @favBusNone.
  ///
  /// In en, this message translates to:
  /// **'No favourite set yet'**
  String get favBusNone;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// No description provided for @profileAccountInfo.
  ///
  /// In en, this message translates to:
  /// **'Account Information'**
  String get profileAccountInfo;

  /// No description provided for @profileFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get profileFullName;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get profileEmail;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get profilePhone;

  /// No description provided for @profileTransitCard.
  ///
  /// In en, this message translates to:
  /// **'Transit Card'**
  String get profileTransitCard;

  /// No description provided for @profileNoCard.
  ///
  /// In en, this message translates to:
  /// **'No card assigned yet'**
  String get profileNoCard;

  /// No description provided for @profileIssued.
  ///
  /// In en, this message translates to:
  /// **'Issued {date}'**
  String profileIssued(Object date);

  /// No description provided for @profileWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get profileWallet;

  /// No description provided for @profileBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get profileBalance;

  /// No description provided for @profileBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get profileBlocked;

  /// No description provided for @profileActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get profileActive;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit {field}'**
  String profileEdit(Object field);

  /// No description provided for @profileSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get profileSaveChanges;

  /// No description provided for @profileTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a Photo'**
  String get profileTakePhoto;

  /// No description provided for @profileChooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get profileChooseGallery;

  /// No description provided for @tripHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip History'**
  String get tripHistoryTitle;

  /// No description provided for @tripAllLoaded.
  ///
  /// In en, this message translates to:
  /// **'All trips loaded'**
  String get tripAllLoaded;

  /// No description provided for @tripToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tripToday;

  /// No description provided for @tripYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get tripYesterday;

  /// No description provided for @tripDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tripDone;

  /// No description provided for @tripActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tripActive;

  /// No description provided for @tripNoTrips.
  ///
  /// In en, this message translates to:
  /// **'No trips yet'**
  String get tripNoTrips;

  /// No description provided for @tripNoTripsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your trip history will appear here'**
  String get tripNoTripsSubtitle;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get notificationsClearAll;

  /// No description provided for @notificationsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationsToday;

  /// No description provided for @notificationsEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationsEarlier;

  /// No description provided for @notificationsJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get notificationsJustNow;

  /// No description provided for @notificationsMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String notificationsMinutesAgo(Object count);

  /// No description provided for @notificationsHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String notificationsHoursAgo(Object count);

  /// No description provided for @notificationsDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String notificationsDaysAgo(Object count);

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmptySubtitle;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// No description provided for @recentTrips.
  ///
  /// In en, this message translates to:
  /// **'Recent trips'**
  String get recentTrips;

  /// No description provided for @transactionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} transactions'**
  String transactionsCount(Object count);

  /// No description provided for @availableBalance.
  ///
  /// In en, this message translates to:
  /// **'AVAILABLE BALANCE'**
  String get availableBalance;

  /// No description provided for @spentThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Spent this month'**
  String get spentThisMonth;

  /// No description provided for @tripsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Trips this month'**
  String get tripsThisMonth;

  /// No description provided for @tripSingular.
  ///
  /// In en, this message translates to:
  /// **'trip'**
  String get tripSingular;

  /// No description provided for @tripPlural.
  ///
  /// In en, this message translates to:
  /// **'trips'**
  String get tripPlural;

  /// No description provided for @topUp.
  ///
  /// In en, this message translates to:
  /// **'Top up'**
  String get topUp;

  /// No description provided for @tripNumber.
  ///
  /// In en, this message translates to:
  /// **'Trip #{id}'**
  String tripNumber(Object id);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @noTripsYet.
  ///
  /// In en, this message translates to:
  /// **'No trips yet'**
  String get noTripsYet;

  /// No description provided for @fareHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your fare history will appear here'**
  String get fareHistoryEmpty;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @tripTotalTrips.
  ///
  /// In en, this message translates to:
  /// **'Total trips'**
  String get tripTotalTrips;

  /// No description provided for @tripCompleted.
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get tripCompleted;

  /// No description provided for @tripTotalSpent.
  ///
  /// In en, this message translates to:
  /// **'Total spent'**
  String get tripTotalSpent;

  /// No description provided for @tripThisPeriod.
  ///
  /// In en, this message translates to:
  /// **'this period'**
  String get tripThisPeriod;

  /// No description provided for @km.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get km;

  /// No description provided for @walletTopUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Top up wallet'**
  String get walletTopUpTitle;

  /// No description provided for @walletCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get walletCurrentBalance;

  /// No description provided for @walletQuickAmounts.
  ///
  /// In en, this message translates to:
  /// **'Quick amounts'**
  String get walletQuickAmounts;

  /// No description provided for @walletEnterAmount.
  ///
  /// In en, this message translates to:
  /// **'Or enter amount'**
  String get walletEnterAmount;

  /// No description provided for @walletPayWith.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get walletPayWith;

  /// No description provided for @walletCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit / Debit card'**
  String get walletCardTitle;

  /// No description provided for @walletCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Visa, Mastercard via Paymob'**
  String get walletCardSubtitle;

  /// No description provided for @walletFawryTitle.
  ///
  /// In en, this message translates to:
  /// **'Fawry'**
  String get walletFawryTitle;

  /// No description provided for @walletFawrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pay at any Fawry outlet'**
  String get walletFawrySubtitle;

  /// No description provided for @walletSecureNote.
  ///
  /// In en, this message translates to:
  /// **'Secured by Paymob'**
  String get walletSecureNote;

  /// No description provided for @walletSelectAmount.
  ///
  /// In en, this message translates to:
  /// **'Select an amount'**
  String get walletSelectAmount;

  /// No description provided for @walletAmountHint.
  ///
  /// In en, this message translates to:
  /// **'0.00'**
  String get walletAmountHint;

  /// No description provided for @currencyPrefix.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currencyPrefix;

  /// No description provided for @walletPayAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay EGP {amount}'**
  String walletPayAmount(Object amount);

  /// No description provided for @tripDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip Details'**
  String get tripDetailsTitle;

  /// No description provided for @tripStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tripStatusCompleted;

  /// No description provided for @tripStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get tripStatusInProgress;

  /// No description provided for @tripFareCharged.
  ///
  /// In en, this message translates to:
  /// **'Fare Charged'**
  String get tripFareCharged;

  /// No description provided for @tripBoardedAt.
  ///
  /// In en, this message translates to:
  /// **'Boarded At'**
  String get tripBoardedAt;

  /// No description provided for @tripAlightedAt.
  ///
  /// In en, this message translates to:
  /// **'Alighted At'**
  String get tripAlightedAt;

  /// No description provided for @tripDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get tripDuration;

  /// No description provided for @tripDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get tripDistance;

  /// No description provided for @tripId.
  ///
  /// In en, this message translates to:
  /// **'Trip ID'**
  String get tripId;

  /// No description provided for @tripCardId.
  ///
  /// In en, this message translates to:
  /// **'Card ID'**
  String get tripCardId;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @profile_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Name, email & avatar'**
  String get profile_subtitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @font_size.
  ///
  /// In en, this message translates to:
  /// **'Font Size'**
  String get font_size;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @reset_password.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get reset_password;

  /// No description provided for @change_email.
  ///
  /// In en, this message translates to:
  /// **'Change Email'**
  String get change_email;

  /// No description provided for @sign_out.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get sign_out;

  /// No description provided for @delete_account.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get delete_account;

  /// No description provided for @legal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get legal;

  /// No description provided for @privacy_policy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacy_policy;

  /// No description provided for @terms_of_service.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get terms_of_service;

  /// No description provided for @sign_out_title.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get sign_out_title;

  /// No description provided for @sign_out_message.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get sign_out_message;

  /// No description provided for @delete_account_title.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get delete_account_title;

  /// No description provided for @delete_account_message.
  ///
  /// In en, this message translates to:
  /// **'This is permanent and cannot be undone. All your data will be deleted.'**
  String get delete_account_message;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @text_size.
  ///
  /// In en, this message translates to:
  /// **'Text Size'**
  String get text_size;

  /// No description provided for @text_size_desc.
  ///
  /// In en, this message translates to:
  /// **'Adjust how text appears across the app'**
  String get text_size_desc;

  /// No description provided for @preview_title.
  ///
  /// In en, this message translates to:
  /// **'Preview Title'**
  String get preview_title;

  /// No description provided for @preview_desc.
  ///
  /// In en, this message translates to:
  /// **'This is how your text will look in the app.'**
  String get preview_desc;

  /// No description provided for @quick_amounts.
  ///
  /// In en, this message translates to:
  /// **'QUICK AMOUNTS'**
  String get quick_amounts;

  /// No description provided for @enter_amount.
  ///
  /// In en, this message translates to:
  /// **'OR ENTER AMOUNT'**
  String get enter_amount;

  /// No description provided for @pay_with.
  ///
  /// In en, this message translates to:
  /// **'PAY WITH'**
  String get pay_with;

  /// No description provided for @credit_card.
  ///
  /// In en, this message translates to:
  /// **'Credit / Debit card'**
  String get credit_card;

  /// No description provided for @fawry.
  ///
  /// In en, this message translates to:
  /// **'Fawry'**
  String get fawry;

  /// No description provided for @secured_by.
  ///
  /// In en, this message translates to:
  /// **'Secured by Paymob'**
  String get secured_by;

  /// No description provided for @select_amount.
  ///
  /// In en, this message translates to:
  /// **'Select an amount'**
  String get select_amount;

  /// No description provided for @activeTripBanner.
  ///
  /// In en, this message translates to:
  /// **'You have an active trip in progress'**
  String get activeTripBanner;

  /// No description provided for @tripFinishCurrentFirst.
  ///
  /// In en, this message translates to:
  /// **'Please finish your current trip first'**
  String get tripFinishCurrentFirst;

  /// No description provided for @locationOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get locationOpenSettings;

  /// No description provided for @locationEnableGps.
  ///
  /// In en, this message translates to:
  /// **'Enable GPS'**
  String get locationEnableGps;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission required'**
  String get locationPermissionDenied;

  /// No description provided for @locationTimeout.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location'**
  String get locationTimeout;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
