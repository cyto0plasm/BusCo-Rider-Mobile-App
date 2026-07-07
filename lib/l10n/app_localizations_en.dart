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
  String get authWelcomeBack => 'Welcome Back';

  @override
  String get authSignInSubtitle => 'Sign in to continue';

  @override
  String get authAccountLogin => 'Account Login';

  @override
  String get authCredentialsSubtitle => 'Enter your details below';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authEmailRequired => 'Please enter your email';

  @override
  String get authEmailInvalid => 'Enter a valid email';

  @override
  String get authPasswordRequired => 'Please enter your password';

  @override
  String get authPasswordTooShort => 'Password must be at least 6 characters';

  @override
  String get authSignIn => 'Sign In';

  @override
  String get authNewToApp => 'New to BusCo Rider?';

  @override
  String get authCreateAccount => 'Create Account';

  @override
  String get authLoggedIn => 'Logged in successfully';

  @override
  String authWelcomeUser(Object name) {
    return 'Welcome back, $name!';
  }

  @override
  String get authFullName => 'Full Name';

  @override
  String get authPhoneNumber => 'Phone Number';

  @override
  String get authConfirmPassword => 'Confirm Password';

  @override
  String get authNameRequired => 'Please enter your name';

  @override
  String get authNameTooShort => 'Name must be at least 3 characters';

  @override
  String get authPhoneRequired => 'Please enter your phone number';

  @override
  String get authPhoneInvalid => 'Enter a valid phone number';

  @override
  String get authPasswordTooShortLong =>
      'Password must be at least 8 characters';

  @override
  String get authConfirmPasswordRequired => 'Please confirm your password';

  @override
  String get authPasswordsDoNotMatch => 'Passwords do not match';

  @override
  String get authYourDetails => 'Your details';

  @override
  String get authFillFieldsBelow => 'Fill in the fields below';

  @override
  String get authCreateAccountButton => 'Create Account';

  @override
  String get authAlreadyHaveAccount => 'Already have an account?';

  @override
  String get authSignInLink => 'Sign In';

  @override
  String get authJoinSubtitle => 'Join BusCo and start riding';

  @override
  String get authResetPassword => 'Reset Password';

  @override
  String get authResetPasswordSubtitle =>
      'We\'ll send a reset link to your email';

  @override
  String get authForgotYourPassword => 'Forgot your password?';

  @override
  String get authResetPasswordCaption =>
      'Enter the email linked to your account and we\'ll send you a reset link.';

  @override
  String get authResetLinkSent => 'Reset link sent! Check your inbox.';

  @override
  String get authSendResetLink => 'Send Reset Link';

  @override
  String get authBackToSignIn => 'Back to Sign In';

  @override
  String get authRememberPassword => 'Remember your password?';

  @override
  String get navHome => 'Home';

  @override
  String get navWallet => 'Wallet';

  @override
  String get navTrips => 'Trips';

  @override
  String get navProfile => 'Profile';

  @override
  String get navScan => 'Scan';

  @override
  String get transfers => 'Transfers';

  @override
  String get sendMoney => 'Send Money';

  @override
  String get noTransfersYet => 'No transfers yet';

  @override
  String get recipientPhone => 'Recipient\'s Phone Number';

  @override
  String get amountEgp => 'Amount (EGP)';

  @override
  String get enterValidAmount => 'Enter a valid amount';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get send => 'Send';

  @override
  String transferSentSuccess(Object amount) {
    return 'Sent $amount EGP successfully';
  }

  @override
  String get homeGreetingMorning => 'Good morning,';

  @override
  String get homeGreetingAfternoon => 'Good afternoon,';

  @override
  String get homeGreetingEvening => 'Good evening,';

  @override
  String get homeWhereAreYou => 'Where are you?';

  @override
  String get homeNearbyStops => 'NEARBY STOPS';

  @override
  String get locationDetecting => 'Detecting location…';

  @override
  String get locationUnavailable => 'Location unavailable';

  @override
  String get homeLookingForStops => 'Looking for stops near you…';

  @override
  String get busNow => 'Now';

  @override
  String get walletBalance => 'Wallet Balance';

  @override
  String get walletNoWalletLinked => 'No wallet linked';

  @override
  String get walletTopUp => 'Top Up';

  @override
  String get tripsToday => 'Today\'s Trips';

  @override
  String get tripsSeeAll => 'See all';

  @override
  String get tripsNoTripsToday => 'No trips today yet.';

  @override
  String get favBusTitle => 'Favourite Bus';

  @override
  String get favBusNone => 'No favourite set yet';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profileAccountInfo => 'Account Information';

  @override
  String get profileFullName => 'Full Name';

  @override
  String get profileEmail => 'Email Address';

  @override
  String get profilePhone => 'Phone Number';

  @override
  String get profileTransitCard => 'Transit Card';

  @override
  String get profileNoCard => 'No card assigned yet';

  @override
  String profileIssued(Object date) {
    return 'Issued $date';
  }

  @override
  String get profileWallet => 'Wallet';

  @override
  String get profileBalance => 'Balance';

  @override
  String get profileBlocked => 'Blocked';

  @override
  String get profileActive => 'Active';

  @override
  String profileEdit(Object field) {
    return 'Edit $field';
  }

  @override
  String get profileSaveChanges => 'Save Changes';

  @override
  String get profileTakePhoto => 'Take a Photo';

  @override
  String get profileChooseGallery => 'Choose from Gallery';

  @override
  String get tripHistoryTitle => 'Trip History';

  @override
  String get tripAllLoaded => 'All trips loaded';

  @override
  String get tripToday => 'Today';

  @override
  String get tripYesterday => 'Yesterday';

  @override
  String get tripDone => 'Done';

  @override
  String get tripActive => 'Active';

  @override
  String get tripNoTrips => 'No trips yet';

  @override
  String get tripNoTripsSubtitle => 'Your trip history will appear here';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsClearAll => 'Clear all';

  @override
  String get notificationsToday => 'Today';

  @override
  String get notificationsEarlier => 'Earlier';

  @override
  String get notificationsJustNow => 'Just now';

  @override
  String notificationsMinutesAgo(Object count) {
    return '${count}m ago';
  }

  @override
  String notificationsHoursAgo(Object count) {
    return '${count}h ago';
  }

  @override
  String notificationsDaysAgo(Object count) {
    return '${count}d ago';
  }

  @override
  String get notificationsEmptyTitle => 'All caught up';

  @override
  String get notificationsEmptySubtitle => 'No notifications yet';

  @override
  String get wallet => 'Wallet';

  @override
  String get recentTrips => 'Recent trips';

  @override
  String transactionsCount(Object count) {
    return '$count transactions';
  }

  @override
  String get availableBalance => 'AVAILABLE BALANCE';

  @override
  String get spentThisMonth => 'Spent this month';

  @override
  String get tripsThisMonth => 'Trips this month';

  @override
  String get tripSingular => 'trip';

  @override
  String get tripPlural => 'trips';

  @override
  String get topUp => 'Top up';

  @override
  String tripNumber(Object id) {
    return 'Trip #$id';
  }

  @override
  String get done => 'Done';

  @override
  String get active => 'Active';

  @override
  String get noTripsYet => 'No trips yet';

  @override
  String get fareHistoryEmpty => 'Your fare history will appear here';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get tryAgain => 'Try again';

  @override
  String get refresh => 'Refresh';

  @override
  String get tripTotalTrips => 'Total trips';

  @override
  String get tripCompleted => 'completed';

  @override
  String get tripTotalSpent => 'Total spent';

  @override
  String get tripThisPeriod => 'this period';

  @override
  String get km => 'km';

  @override
  String get walletTopUpTitle => 'Top up wallet';

  @override
  String get walletCurrentBalance => 'Current balance';

  @override
  String get walletQuickAmounts => 'Quick amounts';

  @override
  String get walletEnterAmount => 'Or enter amount';

  @override
  String get walletPayWith => 'Pay with';

  @override
  String get walletCardTitle => 'Credit / Debit card';

  @override
  String get walletCardSubtitle => 'Visa, Mastercard via Paymob';

  @override
  String get walletFawryTitle => 'Fawry';

  @override
  String get walletFawrySubtitle => 'Pay at any Fawry outlet';

  @override
  String get walletSecureNote => 'Secured by Paymob';

  @override
  String get walletSelectAmount => 'Select an amount';

  @override
  String get walletAmountHint => '0.00';

  @override
  String get currencyPrefix => 'EGP';

  @override
  String walletPayAmount(Object amount) {
    return 'Pay EGP $amount';
  }

  @override
  String get tripDetailsTitle => 'Trip Details';

  @override
  String get tripStatusCompleted => 'Completed';

  @override
  String get tripStatusInProgress => 'In Progress';

  @override
  String get tripFareCharged => 'Fare Charged';

  @override
  String get tripBoardedAt => 'Boarded At';

  @override
  String get tripAlightedAt => 'Alighted At';

  @override
  String get tripDuration => 'Duration';

  @override
  String get tripDistance => 'Distance';

  @override
  String get tripId => 'Trip ID';

  @override
  String get tripCardId => 'Card ID';

  @override
  String get settings => 'Settings';

  @override
  String get preferences => 'Preferences';

  @override
  String get profile => 'Profile';

  @override
  String get profile_subtitle => 'Name, email & avatar';

  @override
  String get language => 'Language';

  @override
  String get appearance => 'Appearance';

  @override
  String get notifications => 'Notifications';

  @override
  String get font_size => 'Font Size';

  @override
  String get account => 'Account';

  @override
  String get reset_password => 'Reset Password';

  @override
  String get change_email => 'Change Email';

  @override
  String get sign_out => 'Sign Out';

  @override
  String get delete_account => 'Delete Account';

  @override
  String get legal => 'Legal';

  @override
  String get privacy_policy => 'Privacy Policy';

  @override
  String get terms_of_service => 'Terms of Service';

  @override
  String get sign_out_title => 'Sign Out';

  @override
  String get sign_out_message => 'Are you sure you want to sign out?';

  @override
  String get delete_account_title => 'Delete Account';

  @override
  String get delete_account_message =>
      'This is permanent and cannot be undone. All your data will be deleted.';

  @override
  String get cancel => 'Cancel';

  @override
  String get apply => 'Apply';

  @override
  String get text_size => 'Text Size';

  @override
  String get text_size_desc => 'Adjust how text appears across the app';

  @override
  String get preview_title => 'Preview Title';

  @override
  String get preview_desc => 'This is how your text will look in the app.';

  @override
  String get quick_amounts => 'QUICK AMOUNTS';

  @override
  String get enter_amount => 'OR ENTER AMOUNT';

  @override
  String get pay_with => 'PAY WITH';

  @override
  String get credit_card => 'Credit / Debit card';

  @override
  String get fawry => 'Fawry';

  @override
  String get secured_by => 'Secured by Paymob';

  @override
  String get select_amount => 'Select an amount';

  @override
  String get activeTripBanner => 'You have an active trip in progress';

  @override
  String get tripFinishCurrentFirst => 'Please finish your current trip first';

  @override
  String get locationOpenSettings => 'Open settings';

  @override
  String get locationEnableGps => 'Enable GPS';

  @override
  String get locationPermissionDenied => 'Location permission required';

  @override
  String get locationTimeout => 'Couldn\'t get your location';
}
