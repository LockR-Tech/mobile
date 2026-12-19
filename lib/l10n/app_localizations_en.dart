// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonLogout => 'Log out';

  @override
  String get commonLoggingOut => 'Logging out...';

  @override
  String get commonLoggedOut => 'Logged out';

  @override
  String get commonLogoutConfirm =>
      'Are you sure you want to log out of your account?';

  @override
  String get commonNotifications => 'Notifications';

  @override
  String get commonTransactions => 'Transactions';

  @override
  String get commonPayment => 'Payment';

  @override
  String get commonWebsite => 'Website';

  @override
  String get commonTermsOfUse => 'Terms of service';

  @override
  String get commonPrivacyPolicy => 'Privacy policy';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageEnglish => 'English';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSubtitle => 'Manage your account';

  @override
  String get profileLoading => 'Loading profile...';

  @override
  String get profileLoadFailed => 'Couldn\'t load your profile';

  @override
  String get profileLoadFailedDot => 'Couldn\'t load your profile.';

  @override
  String profileRefreshFailed(Object error) {
    return 'Couldn\'t refresh your profile: $error';
  }

  @override
  String get profileSectionAccount => 'Account';

  @override
  String get profilePersonalInfo => 'Personal information';

  @override
  String get profileRefundAccount => 'Refund bank account';

  @override
  String get profileLoyalty => 'Reward points';

  @override
  String get profileLoyaltySubtitle => 'Points, membership tier and history';

  @override
  String get profileFaceReRegister => 'Re-register face';

  @override
  String get profileFaceRegister => 'Register face';

  @override
  String get profileSecurity => 'Security';

  @override
  String get profileVouchers => 'Offers & gifts';

  @override
  String get profileSectionManage => 'Manage';

  @override
  String get profileRefunds => 'Refunds';

  @override
  String get profileMyReports => 'My reports';

  @override
  String get profileBleTest => 'Test opening a compartment via Bluetooth';

  @override
  String get profileSectionSettings => 'Settings';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileLanguageSheetSubtitle =>
      'Choose the display language for the app';

  @override
  String get profileLanguageViDescription => 'Display in Vietnamese';

  @override
  String get profileLanguageEnDescription => 'Display in English';

  @override
  String get profileTheme => 'Appearance';

  @override
  String get profileLocation => 'Location';

  @override
  String get profileLocationSubtitle =>
      'Location access to find lockers near you';

  @override
  String get profileSectionSupport => 'Support';

  @override
  String get profileAssistant => 'Lock.R AI assistant';

  @override
  String get profileAssistantSubtitle => 'Smart Q&A and support 24/7';

  @override
  String get profileQuickHelp => 'Quick help';

  @override
  String get profileQuickHelpSubtitle => 'How-to guides & FAQ';

  @override
  String get profileContact => 'Contact';

  @override
  String get profileTerms => 'Terms of service';

  @override
  String get profileHelpSendTitle => 'Send a parcel';

  @override
  String get profileHelpSendBody =>
      'Choose a store → tap an empty compartment → Send parcel → pay → use the PIN or the \"Open locker\" button to drop off the parcel.';

  @override
  String get profileHelpRentTitle => 'Rent a storage locker';

  @override
  String get profileHelpRentBody =>
      'Choose an empty compartment → Rent locker → choose the hours → pay → the PIN works as many times as you need until it expires.';

  @override
  String get profileHelpCantOpenTitle => 'Compartment won\'t open?';

  @override
  String get profileHelpCantOpenBody =>
      'Go to Locker orders → open the order → \"Report faulty compartment\". The maintenance team will handle it and you will be notified.';

  @override
  String get profileHelpPaymentBody =>
      'All orders are paid by SePay bank transfer (VietQR): scan the code or tap \"Pay with banking app\" to open your banking app with the details filled in. Review past payments under Transactions.';

  @override
  String get profileContactTitle => 'Contact support';

  @override
  String get profileContactEmail => 'Support email';

  @override
  String get profileContactHours => 'Support hours';

  @override
  String get profileContactHoursValue => '08:00 – 22:00 daily';

  @override
  String get profileThemeSheetSubtitle => 'Choose the app\'s color theme';

  @override
  String get profileThemeLight => 'Light';

  @override
  String get profileThemeLightDescription => 'White background';

  @override
  String get profileThemeDark => 'Dark';

  @override
  String get profileThemeDarkDescription => 'Dark background';

  @override
  String get profileThemeSystem => 'System default';

  @override
  String get profileThemeSystemDescription => 'Follows your device settings';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonSave => 'Save';

  @override
  String get commonLater => 'Later';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonFullName => 'Full name';

  @override
  String get commonFullNameHint => 'John Smith';

  @override
  String get commonPhoneNumber => 'Phone number';

  @override
  String get commonPassword => 'Password';

  @override
  String get commonPhoneShort => 'Phone';

  @override
  String get authLogin => 'Log in';

  @override
  String get authRegister => 'Sign up';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authRegisterSuccess => 'Signed up successfully!';

  @override
  String get authRegisterSuccessPleaseLogin =>
      'Signed up successfully! Please log in.';

  @override
  String get authEnterIdentifierAndPassword =>
      'Enter your email/phone and password';

  @override
  String get authPleaseAcceptTerms =>
      'Please accept the Terms of service and Privacy policy';

  @override
  String get authTagline => 'Smart lockers • 24/7 pick-up & drop-off';

  @override
  String get authEmailOrPhone => 'Email / Phone number';

  @override
  String get authLoginWithOtp => 'Log in with OTP';

  @override
  String get authForgotPasswordQuestion => 'Forgot password?';

  @override
  String get authEnterFullName => 'Please enter your full name';

  @override
  String get authEnterEmail => 'Please enter your email';

  @override
  String get authInvalidEmail => 'Invalid email';

  @override
  String get authEnterPhone => 'Please enter your phone number';

  @override
  String get authEnterPassword => 'Please enter your password';

  @override
  String get authPasswordMin6 => 'Password must be at least 6 characters';

  @override
  String get authAgreePrefix => 'I have read and agree to the ';

  @override
  String get authOrContinueWith => 'Or continue with';

  @override
  String get authNoAccount => 'Don\'t have an account? ';

  @override
  String get authHaveAccount => 'Already have an account? ';

  @override
  String get authRegisterNow => 'Sign up now';

  @override
  String get authEnterValidEmailForOtp =>
      'Please enter a valid email to receive the OTP';

  @override
  String get authEnterOtp => 'Enter OTP code';

  @override
  String authOtpSentTo(Object email) {
    return 'The OTP code has been sent to $email';
  }

  @override
  String authOtpSendingTo(Object email) {
    return 'Sending the OTP code to $email...';
  }

  @override
  String get authOtp6Digits => 'OTP code (6 digits)';

  @override
  String get authPasswordHint => 'Enter password';

  @override
  String get authFaceLogin => 'Face login';

  @override
  String get authRegisterFailedRetry => 'Sign-up failed. Please try again.';

  @override
  String get authFaceMismatch =>
      'Face doesn\'t match or hasn\'t been registered';

  @override
  String get authFaceAiBusy => 'The AI system is busy or the photo is invalid';

  @override
  String get authLoginFailedRetry => 'Login failed. Please try again.';

  @override
  String get authNoTokenFromServer =>
      'No authentication token was received from the server.';

  @override
  String get authFaceRegisterFailed => 'Face registration failed';

  @override
  String get authEmailNotRegistered =>
      'This email isn\'t registered. Please check it again.';

  @override
  String get authOtpInvalidOrExpired =>
      'The OTP code is invalid or has expired.';

  @override
  String get authPasswordsDontMatch => 'The passwords don\'t match.';

  @override
  String get authResetPasswordFailed =>
      'Couldn\'t reset the password. Please try again.';

  @override
  String get authEmailTaken =>
      'This email is already registered. Please use another email.';

  @override
  String get authPhoneTaken =>
      'This phone number is already registered. Please use another number.';

  @override
  String get authEmailOrPhoneTaken =>
      'The email or phone number is already registered.';

  @override
  String get authRegisterServerError =>
      'Server error while signing up. Please try again.';

  @override
  String get authOtpServerTokenError =>
      'The OTP code is correct but the authentication system had an internal error (no token returned). Please try again in a few minutes.';

  @override
  String get authOtpVerifyFailed =>
      'Couldn\'t verify the OTP. Please try again.';

  @override
  String get authResetPasswordSuccess =>
      'Password reset successfully. Please log in with your new password.';

  @override
  String get authEnterValidEmail => 'Please enter a valid email.';

  @override
  String get authOtpMustBe6Digits => 'The OTP code has 6 digits.';

  @override
  String get authNewPasswordMin6 =>
      'The new password must be at least 6 characters.';

  @override
  String get authForgotPasswordTitle => 'Forgot password';

  @override
  String get authEnterOtpAndNewPassword => 'Enter the OTP code & new password';

  @override
  String get authResetPassword => 'Reset password';

  @override
  String authResetOtpSentTo(Object email) {
    return 'A 6-digit OTP code has been sent to\n$email (expires in 5 minutes).';
  }

  @override
  String get authResetEnterEmail =>
      'Enter the email registered with your account.\nWe\'ll send an OTP code to reset your password.';

  @override
  String get authSendOtp => 'Send OTP code';

  @override
  String get authResendOtp => 'Resend OTP code';

  @override
  String get authOtpCode => 'OTP code';

  @override
  String get authNewPassword => 'New password';

  @override
  String get authConfirmNewPassword => 'Confirm new password';

  @override
  String get authPhoneLogin => 'Log in with phone number';

  @override
  String authSmsSentTo(Object phone) {
    return 'A 6-digit code has been sent by SMS to $phone.';
  }

  @override
  String get authYourNumber => 'your number';

  @override
  String get authPhoneAutoCreateAccount =>
      'No account yet? One is created automatically when you confirm the code.';

  @override
  String get authPhoneFormatHint =>
      'You can enter a local (0xxx) or international (+84xxx) number.';

  @override
  String get authChangePhone => 'Change phone number';

  @override
  String authResendCodeIn(Object seconds) {
    return 'Resend code (${seconds}s)';
  }

  @override
  String get authResendCode => 'Resend code';

  @override
  String get authProfileSaved => 'Account details saved';

  @override
  String get authProfileSaveFailed =>
      'Couldn\'t save your details. Please try again.';

  @override
  String get authCompleteRegistration => 'Complete sign-up';

  @override
  String get authCompleteRegistrationBody =>
      'Tell us your name so it can be shown on your orders and when you contact support.';

  @override
  String get authEmailOptional => 'Email (optional)';

  @override
  String get authBiometricReason => 'Authenticate to open Lock.R';

  @override
  String get authSplashTagline => '24/7 smart locker system';

  @override
  String get authBiometricRequired =>
      'Biometric authentication is required to continue';

  @override
  String get authBiometricButton => 'Authenticate with fingerprint / Face ID';

  @override
  String get authLogoutUsePassword => 'Log out and use password';

  @override
  String get authGoogleLoginFailed => 'Google login failed';

  @override
  String get authFacebookLoginFailed => 'Facebook login failed';

  @override
  String get authOtp6DigitsShort => 'The OTP code has 6 digits';

  @override
  String get authOtpConfirmFailed =>
      'Couldn\'t confirm the OTP code. Please try again.';

  @override
  String get authOtpVerification => 'OTP verification';

  @override
  String get authCaptureFaceFirst => 'Please capture a face sample first';

  @override
  String get authPhoneLoginDisabled =>
      'Phone login isn\'t enabled. Please log in with your email.';

  @override
  String get authOtpSendFailed =>
      'Couldn\'t send the OTP code. Please try again.';

  @override
  String get authInvalidPhone =>
      'Invalid phone number. Please check it again (e.g. 0912345678).';

  @override
  String get authTooManyRequests =>
      'You\'ve requested a code too many times. Please try again in a few minutes.';

  @override
  String get authSmsQuotaExceeded =>
      'The system has run out of SMS messages for today. Please try again later or log in with your email.';

  @override
  String get authOtpWrong => 'Incorrect OTP code. Please check it again.';

  @override
  String get authEnterOtpCode => 'Please enter the OTP code.';

  @override
  String get authOtpExpired =>
      'The OTP code has expired. Please tap \"Resend code\".';

  @override
  String get authAppNotVerified =>
      'The app isn\'t verified to send OTP codes. Please update the app or log in with your email.';

  @override
  String get authRecaptchaFailed =>
      'reCAPTCHA verification failed. Please try again.';

  @override
  String get authSitePhoneNotAllowed =>
      'This website isn\'t allowed to log in by phone. Please log in with your email.';

  @override
  String get authNoNetwork =>
      'No network connection. Please check your Internet and try again.';

  @override
  String get authAccountDisabled =>
      'This account has been locked. Please contact support.';

  @override
  String get authVerificationCancelled =>
      'Verification was cancelled. Please try again.';

  @override
  String get authGooglePopupBlocked =>
      'The browser blocked the Google sign-in window. Allow pop-ups and try again.';

  @override
  String get authGoogleLoginDisabled =>
      'Google login isn\'t enabled. Please log in with your email.';

  @override
  String get authSiteGoogleNotAllowed =>
      'This website isn\'t allowed to log in with Google. Please log in with your email.';

  @override
  String get authGoogleEmailOtherProvider =>
      'This Google email is linked to a different login method. Please log in the way you did before.';

  @override
  String get authSessionVerifyFailed =>
      'Couldn\'t verify your login session. Please try again.';

  @override
  String get commonCancelAlt => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonDone => 'Done';

  @override
  String get commonGotIt => 'Got it';

  @override
  String get commonOpenSettings => 'Open Settings';

  @override
  String get commonSearchHint => 'Search...';

  @override
  String get commonSeeAll => 'SEE ALL';

  @override
  String get commonLoginRequiredFeature =>
      'You need to log in to use this feature';

  @override
  String get commonLoginTitleCase => 'Log In';

  @override
  String get commonRegisterTitleCase => 'Sign Up';

  @override
  String get commonBrandEyebrow => 'LOCK.R • SMART LOCKER SYSTEM';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get commonUndetermined => 'Undetermined';

  @override
  String get commonError => 'Error';

  @override
  String get commonSuccess => 'Successful';

  @override
  String get commonFailed => 'Failed';

  @override
  String get commonPending => 'Pending';

  @override
  String deadlineAt(Object time, Object date) {
    return '$time on $date';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navLockers => 'Lockers';

  @override
  String get navAssistant => 'AI assistant';

  @override
  String get navOrders => 'Orders';

  @override
  String get navProfile => 'Profile';

  @override
  String get routerMissingDestination => 'Destination coordinates are missing.';

  @override
  String get routerDestination => 'Destination';

  @override
  String get backPressAgainToExit => 'Press back again to exit';

  @override
  String get paymentMethodUnsupported =>
      'This payment method is no longer supported. Please pay by SePay bank transfer (VietQR).';

  @override
  String get qrExpired => 'The QR code or session has expired.';

  @override
  String get qrAlreadyUsed => 'The QR code has already been used.';

  @override
  String get errorTimeout => 'Connection timed out. Please try again.';

  @override
  String get errorCannotConnect =>
      'Can\'t connect to the server. Check your network connection.';

  @override
  String get errorRequestCancelled => 'The request was cancelled.';

  @override
  String get errorUnknown => 'An unknown error occurred.';

  @override
  String get errorNoResponse => 'No response from the server.';

  @override
  String get errorSessionExpired =>
      'Your session has expired. Please log in again.';

  @override
  String get errorForbidden => 'You don\'t have permission to do this.';

  @override
  String get errorSystemBusy =>
      'The system is busy or under maintenance. Please try again in a few minutes.';

  @override
  String get errorServer => 'Server error. Please try again later.';

  @override
  String get errorNotSupportedYet =>
      'The server doesn\'t support this feature yet. Please try again later.';

  @override
  String get errorGenericRetry => 'Something went wrong. Please try again.';

  @override
  String bleOpenedBox(Object box) {
    return 'Opened compartment $box';
  }

  @override
  String get bleNotFound =>
      'Locker not found via Bluetooth. Stand close to the locker (within 2 m) and try again.';

  @override
  String get bleNotFoundLocationOff =>
      'Locker not found via Bluetooth. Stand close to the locker and try again — phones on Android 11 or older need Location (GPS) turned on to scan for Bluetooth.';

  @override
  String get bleConnectFailed =>
      'Couldn\'t connect to the locker via Bluetooth. Try again in a few seconds.';

  @override
  String get bleNoService =>
      'The locker hasn\'t enabled Bluetooth opening (the controller needs an update).';

  @override
  String get bleMtuTooSmall =>
      'Your phone couldn\'t send the whole opening code over Bluetooth in one go. Turn Bluetooth off and on, then try again.';

  @override
  String get bleWriteFailed =>
      'Couldn\'t send the opening code to the locker. Try again in a few seconds.';

  @override
  String get bleDisconnected =>
      'The Bluetooth connection to the locker dropped before a result came back. Check whether the compartment opened, then try again.';

  @override
  String get bleTimeout =>
      'The locker didn\'t respond. Check whether the compartment opened, then try again.';

  @override
  String get bleOff => 'Your phone\'s Bluetooth is off.';

  @override
  String get blePermissionDenied =>
      'The app doesn\'t have Bluetooth permission.';

  @override
  String get bleUnsupported =>
      'This device doesn\'t support Bluetooth (only available in the Android/iOS app).';

  @override
  String get bleBadCode => 'The locker rejected the opening code.';

  @override
  String get bleExpired =>
      'The opening code has expired. Tap open again to get a new code.';

  @override
  String get bleReplayed =>
      'This code has already been used. Tap open again to get a new code.';

  @override
  String get bleWrongLocker => 'You\'re connected to the wrong locker.';

  @override
  String get bleNoKey =>
      'The locker hasn\'t downloaded its verification key from the server yet (it needs to be online once).';

  @override
  String get bleNotConfigured =>
      'The locker isn\'t registered in the system yet.';

  @override
  String get bleInvalidSlot =>
      'This compartment has no electric lock connected to the controller.';

  @override
  String get bleHardwareError =>
      'The locker accepted the code but the compartment\'s lock didn\'t respond. Contact a technician.';

  @override
  String bleOpenFailed(Object suffix) {
    return 'Couldn\'t open the compartment$suffix.';
  }

  @override
  String bleVeryClose(Object distance) {
    return 'Very close (~${distance}m)';
  }

  @override
  String bleNear(Object distance) {
    return 'Near the locker (~${distance}m)';
  }

  @override
  String bleAway(Object distance) {
    return '~${distance}m from the locker';
  }

  @override
  String get notifEnableTitle => 'Turn on notifications';

  @override
  String get notifEnableBody =>
      'Notifications are turned off, so you won\'t receive delivery status updates. Go to Settings to turn notifications back on for the app.';

  @override
  String get notifNew => 'New notification';

  @override
  String get biometricOpenApp => 'Authenticate to open the app';

  @override
  String get enumLockerToLocker => 'Locker-to-locker delivery';

  @override
  String get enumHomeToLocker => 'Home-to-locker delivery';

  @override
  String get enumPendingProcessing => 'Pending';

  @override
  String get enumAwaitingCourier => 'Awaiting courier';

  @override
  String get enumAwaitingPickup => 'Awaiting pickup';

  @override
  String get enumActive => 'Active';

  @override
  String get enumCompleted => 'Completed';

  @override
  String get enumLockedByBalance => 'Locked due to balance';

  @override
  String get enumCancelled => 'Cancelled';

  @override
  String get enumPending => 'Pending';

  @override
  String get enumAwaitingDropoffConfirm => 'Awaiting drop-off confirmation';

  @override
  String get enumInTransit => 'In transit';

  @override
  String get enumInUse => 'In use';

  @override
  String get enumOverdue => 'Overdue';

  @override
  String get enumConsolidating => 'Consolidating';

  @override
  String get enumPickedUp => 'Picked up';

  @override
  String get enumAwaitingDropoff => 'Awaiting drop-off';

  @override
  String get enumAwaitingPayment => 'Awaiting payment';

  @override
  String get enumUnpaid => 'Unpaid';

  @override
  String get enumPaid => 'Paid';

  @override
  String get enumPartiallyPaid => 'Partially paid';

  @override
  String get enumAwaitingRefund => 'Awaiting refund';

  @override
  String get enumRefunded => 'Refunded';

  @override
  String get enumTopUp => 'Top-up';

  @override
  String get enumRentalFee => 'Locker rental fee';

  @override
  String get enumShippingFee => 'Shipping fee';

  @override
  String get enumOverdueFee => 'Overdue fee';

  @override
  String get enumRefund => 'Refund';

  @override
  String get enumWalletTopUp => 'Wallet top-up';

  @override
  String get enumWithdraw => 'Withdrawal';

  @override
  String get enumShippingService => 'Shipping service';

  @override
  String get enumPersonalRental => 'Personal locker rental';

  @override
  String get enumReady => 'Available';

  @override
  String get enumReserved => 'Reserved';

  @override
  String get enumLockedBalanceShort => 'Locked (balance)';

  @override
  String get enumFaulty => 'Faulty';

  @override
  String get enumPendingCheck => 'Pending check';

  @override
  String get enumMaintenance => 'Maintenance';

  @override
  String get enumInitializing => 'Initializing';

  @override
  String get enumLocked => 'Locked';

  @override
  String get enumUnlocked => 'Unlocked';

  @override
  String get enumOpen => 'Open';

  @override
  String get enumClosed => 'Closed';

  @override
  String get enumOpening => 'Opening...';

  @override
  String get enumClosing => 'Closing...';

  @override
  String get enumOffline => 'Offline';

  @override
  String get enumFood => 'Food';

  @override
  String get enumOther => 'Other';

  @override
  String get unitMinute => 'minute';

  @override
  String get unitHour => 'hour';

  @override
  String get unitDay => 'day';

  @override
  String get unitWeek => 'week';

  @override
  String get unitMonth => 'month';

  @override
  String minutesShort(Object minutes) {
    return '$minutes min';
  }

  @override
  String get qrSendingOpen => 'Sending the open command...';

  @override
  String get qrOpenedTest => 'Compartment opened (locker test)';

  @override
  String get qrNotOpened => 'Couldn\'t open the compartment';

  @override
  String qrLockerBox(Object locker, Object box) {
    return 'Locker #$locker · compartment #$box';
  }

  @override
  String get qrNotLockrCode =>
      'This isn\'t a Lock.R QR code. Scan the code on the locker screen or the sticker on a compartment.';

  @override
  String get boxStickerChecking =>
      'Looking for your order in this compartment...';

  @override
  String boxStickerOpenQuestion(Object box) {
    return 'Open $box?';
  }

  @override
  String boxStickerOrderAt(Object order, Object locker) {
    return 'Order $order · $locker';
  }

  @override
  String get boxStickerDropNote =>
      'Opens the compartment so you can place your items. Only open it when you are at the locker.';

  @override
  String get boxStickerRentalNote =>
      'Opens the compartment to take or store items; your rental continues. Only open it when you are at the locker.';

  @override
  String get boxStickerPickupNote =>
      'Opening confirms the pickup and completes the order. Only open it when you are at the locker.';

  @override
  String get boxStickerOpenAction => 'Open';

  @override
  String boxStickerOpened(Object box) {
    return 'Opened $box';
  }

  @override
  String get boxStickerDropNext =>
      'Place your items and close the door. Then open the order and confirm the drop-off.';

  @override
  String boxStickerOtherBox(Object orderBox, Object scannedBox) {
    return 'Your order at this locker is in $orderBox, not $scannedBox. Scan the sticker on the right compartment.';
  }

  @override
  String get boxStickerAnotherBox => 'another compartment';

  @override
  String boxStickerNoOrder(Object box, Object locker) {
    return 'You have no order that can open $box at $locker.';
  }

  @override
  String get boxStickerViewOrders => 'View orders';

  @override
  String get qrConfirmingKiosk => 'Confirming kiosk login...';

  @override
  String qrAtLocker(Object name) {
    return ' at $name';
  }

  @override
  String qrKioskLoggedIn(Object where) {
    return 'Logged in on the kiosk$where';
  }

  @override
  String get qrKioskLoginFailedTitle => 'Couldn\'t log in on the kiosk';

  @override
  String get qrKioskLoginFailed =>
      'Couldn\'t confirm the kiosk login. Please try again.';

  @override
  String get qrScan => 'Scan QR code';

  @override
  String get qrLoginToScan => 'You need to log in to scan QR codes';

  @override
  String get qrAimHint =>
      'Scan the code on the kiosk screen to log in, or the sticker on a compartment to open your order\'s compartment. You\'ll always be asked first.';

  @override
  String get qrEnterManually => 'Enter code manually';

  @override
  String get qrCameraPermission =>
      'The app doesn\'t have camera permission. Grant it in your device settings or enter the code manually.';

  @override
  String get qrCameraUnsupported =>
      'This device can\'t scan codes with the camera. Please enter the code manually.';

  @override
  String get qrCameraFailed =>
      'Couldn\'t open the camera. Try again or enter the code manually.';

  @override
  String get qrKioskLoginQuestion => 'Log in on the kiosk?';

  @override
  String get qrKioskLoginBody =>
      'Your Lock.R account will be logged in on the kiosk showing this code. Only confirm if you\'re standing in front of that kiosk.';

  @override
  String get qrKioskConfirmCode => 'Confirmation code on the kiosk';

  @override
  String get qrKioskLogin => 'Log in on kiosk';

  @override
  String get qrWrongCode =>
      'Incorrect code. Check the session code and confirmation code shown on the kiosk.';

  @override
  String get qrEnterKioskCode => 'Enter kiosk login code';

  @override
  String get qrEnterKioskCodeHint =>
      'Enter the session code and confirmation code shown below the QR code on the kiosk screen.';

  @override
  String get qrSessionCode => 'Session code';

  @override
  String get qrConfirmCode => 'Confirmation code';

  @override
  String get mapNoLocation =>
      'Couldn\'t get your location — showing the locker only.';

  @override
  String get mapFindingRoute => 'Finding a route...';

  @override
  String mapRemaining(Object distance) {
    return '$distance left';
  }

  @override
  String get mapStopNavigation => 'Stop navigation';

  @override
  String get mapStartNavigation => 'Start navigation';

  @override
  String get mapGetMyLocation => 'Get your location';

  @override
  String get mapFindingAddress => 'Finding this address...';

  @override
  String get mapApproximateByAddress =>
      'Approximate location, based on the address.';

  @override
  String get mapAddressNotFound =>
      'Couldn\'t find this address on the map. Check your connection and try again.';

  @override
  String get mapRouteFailed =>
      'Couldn\'t draw a route. Check your connection and try again.';

  @override
  String get mapCompassFollow => 'Rotate map with phone heading';

  @override
  String get mapCompassNorth => 'Lock North up';

  @override
  String get mapArrived => 'You have arrived near the destination';

  @override
  String get mediaBadResponse =>
      'The image server returned invalid data, please try again';

  @override
  String get mediaUploadCancelled => 'Image upload cancelled';

  @override
  String get mediaCannotConnect =>
      'Couldn\'t reach the server, check your network and try again';

  @override
  String get mediaPurposeForbidden =>
      'You don\'t have permission to upload this type of image';

  @override
  String get mediaNoUploadPermission =>
      'Couldn\'t get upload permission, please try again';

  @override
  String get mediaUploadNetwork =>
      'Couldn\'t upload the image, check your network and try again';

  @override
  String get mediaSessionExpired =>
      'The upload session has expired, please try again';

  @override
  String get mediaTooLarge => 'The image is too large, please choose another';

  @override
  String get mediaFormatUnsupported =>
      'Unsupported image format (use JPG, PNG, WEBP, HEIC)';

  @override
  String get mediaServerOverloaded =>
      'The image server is overloaded, please try again in a few minutes';

  @override
  String get mediaUploadFailedRetry => 'Image upload failed, please try again';

  @override
  String get mediaStorageDisabled =>
      'Image storage is temporarily disabled. Please submit without photos or try again later.';

  @override
  String get mediaPurposeInvalid => 'Invalid image type';

  @override
  String get mediaSignatureInvalid =>
      'The uploaded image is invalid, please take it again';

  @override
  String get mediaOwnerMismatch =>
      'The image doesn\'t belong to your account, please upload again';

  @override
  String get mediaAttachmentLimit =>
      'The ticket has reached the maximum number of photos';

  @override
  String get mediaAttachmentStageInvalid =>
      'Invalid photo type for this ticket';

  @override
  String get mediaReportNotInProgress => 'The ticket isn\'t in progress';

  @override
  String get mediaReportResolved =>
      'The ticket is resolved, photos can\'t be added';

  @override
  String get mediaReportNotAssigned =>
      'You aren\'t the technician assigned to this ticket';

  @override
  String get mediaReportNotOwned => 'You didn\'t submit this ticket';

  @override
  String get mediaDeleteForbidden =>
      'You don\'t have permission to delete this photo';

  @override
  String get mediaResolutionPhotoRequired =>
      'At least 1 acceptance photo is needed before resolving the ticket';

  @override
  String get mediaAlreadyAttached =>
      'This photo is already attached to the ticket';

  @override
  String mediaTooLargeMax(Object mb) {
    return 'The image is too large (max $mb MB), please choose another';
  }

  @override
  String get photoAdd => 'Add photo';

  @override
  String photoMax(Object count) {
    return 'Up to $count photos';
  }

  @override
  String get photoTakeCamera => 'Take a photo with the camera';

  @override
  String photoPickGalleryMax(Object count) {
    return 'Choose from gallery (up to $count)';
  }

  @override
  String get photoPickGallery => 'Choose from gallery';

  @override
  String get photoCameraDenied =>
      'Couldn\'t open the camera. Grant camera permission in settings.';

  @override
  String get photoGalleryDenied =>
      'Couldn\'t open the photo gallery. Grant photo permission in settings.';

  @override
  String get photoUploadFailed => 'Image upload failed';

  @override
  String photoNumber(Object number) {
    return 'Photo $number';
  }

  @override
  String get attachmentReport => 'On-site photos (reporter)';

  @override
  String get attachmentInspection => 'Technician confirmation photos';

  @override
  String get attachmentProgress => 'Repair progress photos';

  @override
  String get attachmentResolution => 'Acceptance photos';

  @override
  String get attachmentPhoto => 'Photo';

  @override
  String attachmentCount(Object count) {
    return '($count photos):';
  }

  @override
  String get attachmentNone => 'No photos yet';

  @override
  String attachmentLocation(Object lat, Object lng) {
    return 'Location $lat, $lng';
  }

  @override
  String get attachmentLoadFailed => 'Couldn\'t load the image';

  @override
  String get paymentSuccess => 'Payment successful';

  @override
  String get paymentFailed => 'Payment failed';

  @override
  String get paymentSuccessExclaim => 'Payment successful!';

  @override
  String get paymentPreparingPin => 'Preparing the compartment PIN...';

  @override
  String get paymentTapToContinue => 'Tap to continue';

  @override
  String get locationPick => 'Choose location';

  @override
  String get locationSearchAddress => 'Search for an address...';

  @override
  String get locationConfirm => 'Confirm location';

  @override
  String get commonYou => 'Guest';

  @override
  String get commonSeeAllLower => 'See all';

  @override
  String get commonDirections => 'Directions';

  @override
  String get commonAddress => 'Address';

  @override
  String get commonDistance => 'Distance';

  @override
  String get commonStatus => 'Status';

  @override
  String get commonLocation => 'Location';

  @override
  String get commonSize => 'Size';

  @override
  String get commonBack => 'Back';

  @override
  String get commonNoAddress => 'No address yet';

  @override
  String get commonFavorites => 'Favorites';

  @override
  String get commonOffers => 'Offers';

  @override
  String get commonReportIssue => 'Report an issue';

  @override
  String get commonReports => 'Reports';

  @override
  String get commonStatusActive => 'Active';

  @override
  String get commonStatusSuspended => 'Suspended';

  @override
  String get lockerPausedNoTechnician =>
      'No assigned technician — not taking orders';

  @override
  String get lockerPausedNoOrders => 'Not taking orders';

  @override
  String get commonDisconnected => 'Disconnected';

  @override
  String get commonOnline => 'Online';

  @override
  String get commonInUseShort => 'In use';

  @override
  String get commonReservedShort => 'Reserved';

  @override
  String get commonBroken => 'Broken';

  @override
  String get commonEmpty => 'Empty';

  @override
  String get commonExpired => 'Expired';

  @override
  String get commonHistory => 'History';

  @override
  String get commonAvailable => 'Available';

  @override
  String commonCopiedValue(Object value) {
    return 'Copied: $value';
  }

  @override
  String get commonStartDate => 'Start';

  @override
  String get commonEndDate => 'End';

  @override
  String get commonHowToUse => 'How to use';

  @override
  String get commonTapToCopy => 'Tap to copy the code';

  @override
  String get commonUnlimitedTime => 'No time limit';

  @override
  String get commonExchange => 'Redeem';

  @override
  String get commonSaved => 'Saved';

  @override
  String get commonLoadFailedData => 'Couldn\'t load data';

  @override
  String boxNumberLabel(Object number) {
    return 'Compartment $number';
  }

  @override
  String boxRowCol(Object row, Object col) {
    return 'Compartment row $row, column $col';
  }

  @override
  String rowCol(Object row, Object col) {
    return 'Row $row, column $col';
  }

  @override
  String boxHash(Object number) {
    return 'Box #$number';
  }

  @override
  String orderHash(Object id) {
    return 'Order #$id';
  }

  @override
  String get homeSendByDrone => 'Send by drone';

  @override
  String get homeDropPoints => 'Drop-off points';

  @override
  String get homeRentLocker => 'Rent a locker';

  @override
  String get homeLockerOrders => 'Locker orders';

  @override
  String get homeUtilities => 'Utilities';

  @override
  String get homeDroneDelivery => 'Drone delivery';

  @override
  String get homeActiveOrders => 'Orders in progress';

  @override
  String get homePickupDeadline => 'Pickup deadline';

  @override
  String get stepCreateOrder => 'Order created';

  @override
  String get stepFlightTeamAccepted => 'Flight team accepted';

  @override
  String get stepFlying => 'In flight';

  @override
  String get stepDropReported => 'Drop reported';

  @override
  String get stepIntoLocker => 'In pickup locker';

  @override
  String get stepDropIntoLocker => 'Placed in locker';

  @override
  String get stepStoring => 'Stored';

  @override
  String get stepInLocker => 'In locker';

  @override
  String get stepTransit => 'In transit';

  @override
  String get stepAwaitingPickup => 'Awaiting pickup';

  @override
  String get homeUtilitiesServices => 'Utilities & services';

  @override
  String get homeSendDrone => 'Send drone';

  @override
  String get homeKioskLocations => 'Kiosk locations';

  @override
  String get homeNoLockerLocations => 'No locker locations yet';

  @override
  String get homeOngoingOffers => 'Ongoing offers';

  @override
  String get storeDefaultName => 'Store';

  @override
  String get storeFavoritesLoadFailed => 'Couldn\'t load your favorites.';

  @override
  String get storeFavoritesSubtitle => 'Drop-off points you saved';

  @override
  String get storeFavoritesLoading => 'Loading favorites...';

  @override
  String get storeNoFavorites => 'No favorite stores yet';

  @override
  String get storeNoFavoritesHint =>
      'Tap the heart icon on a store to save it here.';

  @override
  String get storeExplore => 'Explore stores';

  @override
  String get storeAddedFavorite => 'Added to favorites';

  @override
  String get storeRemovedFavorite => 'Removed from favorites';

  @override
  String get storeFavoriteSaveFailed => 'Couldn\'t save your favorites.';

  @override
  String get storeEnableLocation => 'Please turn on location services.';

  @override
  String get storeNeedLocation =>
      'Location permission is needed to find stores near you.';

  @override
  String get storeNoCurrentLocation => 'Couldn\'t get your current location.';

  @override
  String get storeListLoadFailed => 'Couldn\'t load the store list.';

  @override
  String get storeListSubtitle => 'Explore locker points & partners';

  @override
  String get storeSearchHint => 'Search by name or address';

  @override
  String get storeListLoading => 'Loading locker points...';

  @override
  String get storeNone => 'No stores';

  @override
  String get storeRatingsLoadFailed => 'Couldn\'t load ratings.';

  @override
  String get storeInfoLoadFailed => 'Couldn\'t load store information.';

  @override
  String get storeNoLocation => 'This store has no location yet.';

  @override
  String get storeDetailTitle => 'Drop-off point details';

  @override
  String get storeDetailSubtitle => 'Locker point & partner';

  @override
  String get storeInfoLoading => 'Loading information...';

  @override
  String storeRatingCount(Object count) {
    return '  ·  $count reviews';
  }

  @override
  String get storeViewLockers => 'View lockers';

  @override
  String get storeCustomerReviews => 'Customer reviews';

  @override
  String get storeNoReviews => 'No reviews yet';

  @override
  String get storeTemporarilyClosed => 'Temporarily closed';

  @override
  String get storeCustomer => 'Customer';

  @override
  String get storeOpen => 'Open';

  @override
  String storeDistanceFromYou(Object km) {
    return '$km km away';
  }

  @override
  String lockerHash(Object id) {
    return 'Locker #$id';
  }

  @override
  String get lockerLockerTitle => 'Lockers';

  @override
  String get lockerPhysicalLocation => 'Physical locker location';

  @override
  String get lockerListLoading => 'Loading lockers...';

  @override
  String get lockerDroneCellHint =>
      'Tap an empty drone compartment (purple) to send a parcel by drone to another locker.';

  @override
  String get lockerViewOnMap => 'View location on map';

  @override
  String get lockerKioskPoint => 'KIOSK LOCATION';

  @override
  String lockerCount(Object count) {
    return '$count lockers';
  }

  @override
  String get lockerTapToSeeFree => 'Tap a locker to see free compartments';

  @override
  String get lockerDefaultName => 'Locker';

  @override
  String get lockerOfflineCantBook =>
      'The locker is disconnected from the server, so compartments can\'t be booked right now.';

  @override
  String get lockerUnderMaintenance =>
      'The locker is under technical maintenance and isn\'t accepting orders.';

  @override
  String get lockerSuspended => 'The locker is temporarily out of service.';

  @override
  String lockerFreeOfTotal(Object available, Object total) {
    return '$available/$total free';
  }

  @override
  String get lockerNoCellsConfigured =>
      'This locker has no compartments configured yet';

  @override
  String get lockerBoxPendingCheck => 'is waiting for a technician to check it';

  @override
  String get lockerBoxBroken => 'is out of order';

  @override
  String lockerBoxUnavailable(Object box, Object state) {
    return '$box $state. Please choose another compartment.';
  }

  @override
  String lockerBoxUnavailableReason(Object box, Object state, Object reason) {
    return '$box $state: $reason. Please choose another compartment.';
  }

  @override
  String get lockerScreen7 => '7\" screen';

  @override
  String get lockerFaultBroken => 'Fault / Broken';

  @override
  String get lockerDoorOpen => 'Door open';

  @override
  String get lockerDoorClosed => 'Door closed';

  @override
  String get lockerScreen => 'Screen';

  @override
  String get lockerKioskScreen => 'Kiosk screen';

  @override
  String get lockerKioskHelp =>
      'At the kiosk screen you can enter your order PIN to open a compartment, or log in by scanning the kiosk\'s QR code with the scan button on the app\'s home page.';

  @override
  String get lockerKioskOffline =>
      'The locker is disconnected from the server: the screen may not respond and new compartments can\'t be booked.';

  @override
  String get lockerReportKioskIssue => 'Report a kiosk screen issue';

  @override
  String get lockerBrokenUpper => 'BROKEN';

  @override
  String get lockerPendingCheckUpper => 'PENDING CHECK';

  @override
  String get lockerPendingCheck => 'Pending check';

  @override
  String get lockerCleaning => 'Cleaning';

  @override
  String get lockerDroneReceive => 'Drone receiving';

  @override
  String get lockerReady => 'Ready';

  @override
  String get sizeSmall => 'Small (S)';

  @override
  String get sizeMedium => 'Medium (M)';

  @override
  String get sizeLarge => 'Large (L)';

  @override
  String get sizeXlSuitcase => 'Large suitcase (XL)';

  @override
  String get lockerEmptySuitcaseBox => 'Empty suitcase compartment';

  @override
  String get lockerEmptyBox => 'Empty compartment';

  @override
  String get lockerWhatToDo =>
      'What would you like to do with this compartment?';

  @override
  String get lockerRentSubtitle => 'By the hour or day';

  @override
  String get lockerSendParcel => 'Send parcel';

  @override
  String get lockerSendSubtitle => 'C2C transfer';

  @override
  String get lockerReportBoxIssue =>
      'Problem with this compartment? Report it now';

  @override
  String get lockerNoLockers => 'No lockers yet';

  @override
  String get lockerStoreNoActiveLockers =>
      'This store has no active lockers yet.';

  @override
  String get lockerCabinetIdRequired => 'Cabinet ID is required';

  @override
  String get lockerLocationIdRequired => 'Location ID is required';

  @override
  String get lockerOfflinePickOther =>
      'The locker is disconnected, so compartments can\'t be booked. Please choose another locker or try again later.';

  @override
  String get lockerMaintenancePickOther =>
      'The locker is under maintenance and isn\'t accepting orders. Please choose another locker.';

  @override
  String get lockerSuspendedCantBook =>
      'The locker is temporarily out of service, so compartments can\'t be booked.';

  @override
  String get groupSmall => 'Small (S)';

  @override
  String get groupMedium => 'Medium (M)';

  @override
  String get groupLarge => 'Large (L)';

  @override
  String get groupStandard => 'Standard';

  @override
  String get groupXl => 'Suitcase (XL)';

  @override
  String get groupDrone => 'Drone';

  @override
  String get cellTypeDroneRoof => 'Drone (roof)';

  @override
  String get cellTypeSuitcase => 'Suitcase (XL)';

  @override
  String get cellTypeStandard => 'Standard';

  @override
  String get cellOutOfService => 'Out of service';

  @override
  String get lockerSizeSmallDesc => 'Small, fits handbags and wallets';

  @override
  String get lockerSizeMediumDesc => 'Medium, fits backpacks';

  @override
  String get lockerSizeLargeDesc => 'Large, fits suitcases';

  @override
  String get lockerStatusAvailable => 'Available';

  @override
  String get lockerStatusInUse => 'In use';

  @override
  String get lockerStatusReserved => 'Reserved';

  @override
  String get lockerStatusMaintenance => 'Under maintenance';

  @override
  String get lockerStatusOutOfService => 'Out of service';

  @override
  String get lockerAlreadyRented => 'This locker is already rented.';

  @override
  String get lockerInsufficientBalance => 'Insufficient balance.';

  @override
  String get lockerFixedRentFailed => 'Fixed locker rental failed.';

  @override
  String get lockerOpenCommandSent => 'Open command sent.';

  @override
  String get lockerCloseCommandSent => 'Close command sent.';

  @override
  String get lockerDetailSubtitle => 'Lock.R locker location details';

  @override
  String get lockerNoCoordinates =>
      'This locker has no coordinates yet, so the map and directions can\'t be shown.';

  @override
  String get lockerBookService => 'Book a service';

  @override
  String get lockerViewLayout => 'View compartment layout';

  @override
  String get lockerMapTitle => 'Locker map';

  @override
  String get lockerMapSubtitle => 'Find the nearest Lock.R locker';

  @override
  String get lockerMapLoading => 'Loading map...';

  @override
  String get lockerNoneYet => 'There are no lockers yet!';

  @override
  String get lockerGettingLocation => 'Getting your location...';

  @override
  String get lockerUseMyLocation => 'Use your location';

  @override
  String get lockerMapLoadFailed =>
      'Couldn\'t load the map. The coordinates may be invalid.';

  @override
  String lockerInvalidCoordsHidden(Object count) {
    return '$count locations with invalid coordinates were hidden.';
  }

  @override
  String get lockerLocating => 'Locating...';

  @override
  String get lockerAddressFailed =>
      'Couldn\'t determine the address, please try again';

  @override
  String lockerAddressFailedError(Object error) {
    return 'Couldn\'t determine the address, please try again: $error';
  }

  @override
  String get lockerLocationServiceOff =>
      'Location services are off. Please turn on GPS.';

  @override
  String get lockerLocationDenied => 'Location permission was denied.';

  @override
  String get lockerLocationDeniedForever =>
      'Location permission was permanently denied. Turn it back on in settings.';

  @override
  String get lockerOtherKiosk => 'Other kiosks';

  @override
  String lockerCountShort(Object count) {
    return '$count lockers';
  }

  @override
  String get commonAll => 'All';

  @override
  String get lockerLocationList => 'Locations';

  @override
  String get lockerLoginToSeeLocations => 'Log in to see available locations';

  @override
  String get lockerLoginRequiredLocations =>
      'You need to log in to see the location list';

  @override
  String get lockerPickLocation => 'Choose a location to see details';

  @override
  String get lockerSearchLocation => 'Search locations...';

  @override
  String get lockerNoLocations => 'There are no locations yet!';

  @override
  String get lockerNotFoundHere => 'No lockers found at this location';

  @override
  String get lockerTryOtherLocation =>
      'Try another location or view all available locations.';

  @override
  String get lockerViewAllLocations => 'View all locations';

  @override
  String get lockerLoadingFreeCells => 'Loading free compartments...';

  @override
  String lockerCellsLoadFailed(Object error) {
    return 'Couldn\'t load compartments: $error';
  }

  @override
  String get lockerFreeCells => 'Free compartments';

  @override
  String get lockerConnectionUnknown => 'Connection unknown';

  @override
  String get lockerMostUsed => 'Most used';

  @override
  String get promoUnlimited => 'Unlimited';

  @override
  String get promoExpired => 'Expired';

  @override
  String promoDaysLeft(Object days) {
    return '$days days left';
  }

  @override
  String promoHoursLeft(Object hours) {
    return '$hours hours left';
  }

  @override
  String promoMinutesLeft(Object minutes) {
    return '$minutes minutes left';
  }

  @override
  String promoMinOrder(Object amount) {
    return 'Minimum order $amount';
  }

  @override
  String get promoSystemWide => 'System-wide';

  @override
  String promoAppliesAt(Object name) {
    return 'Applies at: $name';
  }

  @override
  String get promoSubtitle => 'Explore offers available today';

  @override
  String get promoLoading => 'Loading promotions...';

  @override
  String get promoNoneActive => 'No active offers yet';

  @override
  String get promoExpiringSoon => 'Expiring soon';

  @override
  String promoSavedToMine(Object code) {
    return 'Saved code $code to \"My offers\"';
  }

  @override
  String get promoSaveNotSupported =>
      'The server doesn\'t support saving codes yet. Please try again later.';

  @override
  String get promoSaveFailed =>
      'Couldn\'t save the code — check that you\'re logged in and try again';

  @override
  String promoCopiedCode(Object code) {
    return 'Copied code: $code';
  }

  @override
  String promoDiscountPercent(Object percent) {
    return '$percent% off';
  }

  @override
  String promoDiscountAmount(Object amount) {
    return '$amount off';
  }

  @override
  String get promoDetailTitle => 'Offer details';

  @override
  String get promoOfferExpired => 'Offer expired';

  @override
  String get promoCodeLabel => 'Promo code';

  @override
  String get promoDiscountLevel => 'Discount';

  @override
  String get promoScope => 'Scope';

  @override
  String get promoMaxDiscount => 'Max discount';

  @override
  String get promoMinOrderLabel => 'Minimum order';

  @override
  String get promoActive => 'Active';

  @override
  String get promoExpiredCantUse =>
      'This offer has expired and can\'t be used.';

  @override
  String get promoStep1Any =>
      'Go to Rent locker, Send parcel or Send drone and choose a locker';

  @override
  String promoStep1At(Object locker) {
    return 'Go to Rent locker, Send parcel or Send drone at $locker (drone orders: the take-off drone locker)';
  }

  @override
  String get promoStep2 =>
      'In \"Discount code\", tap \"Choose a discount code\" and pick this code from the list';

  @override
  String get promoStep3 =>
      'The discount is deducted from the total if the order qualifies (minimum order, eligible locker)';

  @override
  String get promoLoadFailed => 'Couldn\'t load offers';

  @override
  String get promoAtThisLocker => 'Offers at this locker';

  @override
  String get voucherMine => 'My offers';

  @override
  String get voucherMineSubtitle => 'Your discount codes & gifts';

  @override
  String get voucherExchangeTab => 'Redeem points';

  @override
  String get voucherLoginToSee => 'You need to log in to see your saved offers';

  @override
  String get voucherLoading => 'Loading offers...';

  @override
  String get voucherNone => 'You don\'t have any offers yet';

  @override
  String get voucherExploreAndSave => 'Explore offers and save codes';

  @override
  String get voucherGift => 'Gift';

  @override
  String get voucherGiftUpper => 'GIFT';

  @override
  String get voucherDiscountUpper => 'DISCOUNT';

  @override
  String get voucherUsed => 'Used';

  @override
  String get voucherUsedLong => 'Used';

  @override
  String get voucherCopied => 'Voucher code copied';

  @override
  String get voucherCode => 'Voucher code';

  @override
  String get voucherOffer => 'Offer';

  @override
  String get voucherCampaign => 'Campaign';

  @override
  String get voucherValidUntil => 'Valid until';

  @override
  String get voucherExpiredCantUse =>
      'This voucher has expired and can\'t be used.';

  @override
  String get voucherAlreadyUsed => 'This voucher has already been used.';

  @override
  String get voucherStepCopy => 'Copy the voucher code above';

  @override
  String get voucherStepBookAny =>
      'Go to a booking page (Rent locker / Send parcel / Send drone)';

  @override
  String voucherStepBookAt(Object locker) {
    return 'Book a service at $locker (drone orders: the take-off drone locker)';
  }

  @override
  String get voucherStepEnter =>
      'Enter the code in \"Discount code\" and tap Apply';

  @override
  String get voucherStepDeducted =>
      'The discount will be deducted from the total';

  @override
  String get voucherExchangeNotSupported =>
      'The server doesn\'t support redeeming points yet. Please try again later.';

  @override
  String get voucherExchangeLoadFailed =>
      'Couldn\'t load the points rewards. Please try again.';

  @override
  String get voucherExchangeFailed =>
      'Couldn\'t redeem the voucher. Please try again.';

  @override
  String get voucherWalletNotSupported =>
      'The server doesn\'t support saved offers yet. Please try again later.';

  @override
  String get voucherMineLoadFailed =>
      'Couldn\'t load your offers. Please try again.';

  @override
  String pointsCount(Object points) {
    return '$points points';
  }

  @override
  String voucherMaxSuffix(Object amount) {
    return ' (up to $amount)';
  }

  @override
  String get voucherExchangeLoading => 'Loading point vouchers...';

  @override
  String get voucherExchangeNone => 'No vouchers to redeem with points yet';

  @override
  String get voucherExchangeQuestion => 'Redeem voucher?';

  @override
  String voucherExchangeConfirm(Object points, Object reward, Object code) {
    return 'Use $points to redeem the voucher \"$reward\". It will appear under Available; use code $code when placing an order.';
  }

  @override
  String voucherExchanged(Object code) {
    return 'Redeemed voucher $code — see it under Available';
  }

  @override
  String get voucherYourPoints => 'Your points';

  @override
  String voucherPointRate(Object amount) {
    return '1 point = $amount · redeem for order discount vouchers';
  }

  @override
  String get voucherOwned => 'Owned';

  @override
  String voucherMissingPoints(Object points) {
    return '$points short';
  }

  @override
  String voucherOrderFrom(Object amount) {
    return 'Orders from $amount';
  }

  @override
  String get commonDetails => 'Details';

  @override
  String get commonNotYet => 'Not yet';

  @override
  String get commonNote => 'Note';

  @override
  String get commonReload => 'Reload';

  @override
  String get commonService => 'Service';

  @override
  String get commonDiscount => 'Discount';

  @override
  String get commonVoucher => 'Voucher';

  @override
  String get commonAmount => 'Amount';

  @override
  String get commonLocker => 'Locker';

  @override
  String get commonBox => 'Compartment';

  @override
  String get commonToday => 'Today';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get commonUnknownDate => 'Unknown date';

  @override
  String dateDayMonthYear(Object day, Object month, Object year) {
    return '$day/$month/$year';
  }

  @override
  String hoursValue(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String pricePerHour(Object price) {
    return '$price/hour';
  }

  @override
  String photosMore(Object count) {
    return '+$count photos';
  }

  @override
  String get boxThisLower => 'this compartment';

  @override
  String boxNumberLower(Object number) {
    return 'compartment $number';
  }

  @override
  String get boxThis => 'This compartment';

  @override
  String get ordIncomingNotSupported =>
      'The server doesn\'t support Incoming parcels yet. Please try again later.';

  @override
  String get ordNotFoundInList => 'The order wasn\'t found in your list.';

  @override
  String get ordEmptyRecent => 'No orders in the last 7 days.';

  @override
  String get ordEmptyActive => 'No orders are currently in use.';

  @override
  String get ordEmptyCompleted => 'No completed orders yet.';

  @override
  String get ordEmptyRental => 'No locker rentals yet.';

  @override
  String get ordEmptySend => 'No parcel orders yet.';

  @override
  String get ordEmptyCanceled => 'No cancelled orders.';

  @override
  String get ordEmptyHint =>
      'Create a Send parcel or Rent locker order from the home screen.';

  @override
  String get ordCancelQuestion => 'Cancel order?';

  @override
  String ordCancelBody(Object code) {
    return 'Order $code will be cancelled, the opening code will stop working and the held compartment will be released.';
  }

  @override
  String get ordCancelPaidNote =>
      ' Paid amounts aren\'t refunded automatically — after cancelling, open the order again and choose \"Request a refund\".';

  @override
  String get ordKeepOrder => 'Keep order';

  @override
  String get ordCancelOrderAlt => 'Cancel order';

  @override
  String get ordExtendRental => 'Extend rental';

  @override
  String ordAddHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Add $hours hours',
      one: 'Add 1 hour',
    );
    return '$_temp0';
  }

  @override
  String ordMaxHoursPerExtension(Object hours) {
    return 'Up to $hours hours per extension';
  }

  @override
  String get ordExtend => 'Extend';

  @override
  String ordExtended(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Extended by $hours hours',
      one: 'Extended by 1 hour',
    );
    return '$_temp0';
  }

  @override
  String get ordReportFaultyBox => 'Report faulty compartment';

  @override
  String get ordDescribeIssueHint =>
      'Describe the issue (won\'t open, door stuck...)';

  @override
  String ordOnsitePhotosOptional(Object max) {
    return 'On-site photos (optional, up to $max)';
  }

  @override
  String get ordPhotosHelp =>
      'Photos help the maintenance team resolve it faster.';

  @override
  String get ordDescribeOrAttach =>
      'Please describe the issue or attach a photo.';

  @override
  String get ordUploadingPhotos => 'Uploading photos...';

  @override
  String get ordSendReport => 'Send report';

  @override
  String get ordBoxFaultDefault =>
      'The compartment has a problem (see attached photos)';

  @override
  String ordReportSentFor(Object box) {
    return 'Report sent for $box — the maintenance team will handle it';
  }

  @override
  String get ordPickupAtKiosk => 'Pick up at the kiosk';

  @override
  String get ordPickupAtKioskBody =>
      'Use this code at the kiosk to open the compartment, take your items out, then close the door before confirming the end of the rental. You can also open it directly in the app if you\'re near the locker.';

  @override
  String ordOpenBoxOnPhone(Object box) {
    return 'Open $box on your phone (GPS/QR)';
  }

  @override
  String get ordPickedUpAndClosed => 'Items taken and locker closed';

  @override
  String get ordRentalEnded => 'Rental ended';

  @override
  String get ordNoLockerInfo => 'The order has no locker information.';

  @override
  String get ordLockerNoLocation =>
      'The locker has no location for directions.';

  @override
  String ordExtensionPaymentFor(Object id) {
    return 'Rental extension payment for order #$id';
  }

  @override
  String get ordPaidSuccessfully => 'Your order has been paid successfully.';

  @override
  String get ordPaymentNotCompleted =>
      'The transaction wasn\'t completed or was cancelled. Please try again.';

  @override
  String get ordAwaitingPaymentPull =>
      'Waiting for payment confirmation — pull down to refresh in a few minutes.';

  @override
  String get ordAwaitingPaymentConfirmPickup =>
      'Waiting for payment confirmation — tap \"Confirm pickup\" again once the order shows Paid.';

  @override
  String get ordConfirmPickup => 'Confirm pickup';

  @override
  String get ordConfirmPickupBody =>
      'Do you confirm you\'ve received all items from this order? This will close and complete the order.';

  @override
  String get ordPickedUpComplete => 'Picked up — Complete';

  @override
  String get ordCompletedTitle => 'Order completed!';

  @override
  String get ordPaidAndPickedUp =>
      'You\'ve paid and picked up your items. The order is complete.';

  @override
  String get ordReceivedComplete => 'Items received — order complete';

  @override
  String get ordPaidNotCompletedTitle => 'Paid — order not completed';

  @override
  String ordPaidNotCompletedBody(Object reason) {
    return 'The payment was recorded but the order couldn\'t be completed: $reason\nYou can try \"Confirm pickup\" again or file a complaint in the order details.';
  }

  @override
  String get ordNoOvertimeFeeDue => 'This order has no overtime fee to pay';

  @override
  String get ordLockrLocker => 'Lock.R locker';

  @override
  String get ordOverdue => 'Overdue';

  @override
  String get ordOverdueFee => 'Overdue fee';

  @override
  String get ordAwaitingPaymentOpenBox =>
      'Waiting for payment confirmation — open the compartment once the order shows Paid.';

  @override
  String get ordOvertimePaidOpening =>
      'Overtime fee paid — preparing to open the compartment';

  @override
  String ordSendingOpenCommand(Object box) {
    return 'Sending the command to open $box...';
  }

  @override
  String ordBoxOpened(Object box) {
    return '$box is open — please use it and close the door.';
  }

  @override
  String ordBoxOpenFailed(Object box, Object detail) {
    return 'Couldn\'t open $box$detail';
  }

  @override
  String get ordNoBoxPinInfo =>
      'The order has no compartment/PIN information to open the locker.';

  @override
  String get ordOverdueRentalNotice =>
      'The rental is overdue. The overtime fee has been recorded — please open the compartment, take your items and close the locker to finish.';

  @override
  String get ordChangePinQuestion => 'Change PIN?';

  @override
  String get ordChangePinReceiver =>
      'The current PIN will stop working. The new code is emailed only to the recipient — you won\'t see it.';

  @override
  String get ordChangePinNow =>
      'The current PIN will stop working immediately and be replaced with a new one.';

  @override
  String get ordChangeCode => 'Change code';

  @override
  String get ordPinChangedSeeDetail =>
      'PIN changed — see the new code in the order details.';

  @override
  String get ordPinChangedSentToReceiver =>
      'Code changed — the new code was emailed to the recipient.';

  @override
  String ordPinChangedNew(Object pin) {
    return 'New PIN: $pin';
  }

  @override
  String get ordPinChangeNotSupported =>
      'The server doesn\'t support changing the PIN yet.';

  @override
  String ordReceiverEmailSaved(Object email) {
    return 'Saved recipient email $email. Lock.R will notify the recipient once the order is paid.';
  }

  @override
  String ordPickupCodeSentTo(Object email) {
    return 'Sent the locker code to $email.';
  }

  @override
  String ordOrderInfoResentTo(Object email) {
    return 'Resent the order details to $email.';
  }

  @override
  String get ordEmailCodeNotSupported =>
      'The server doesn\'t support sending codes by email yet.';

  @override
  String get ordNewOrderCreated => 'New order created — see it in the list';

  @override
  String get ordDropoffConfirmed => 'Drop-off confirmed';

  @override
  String get ordConfirmPickedUpQuestion =>
      'Confirm you\'ve picked up your items?';

  @override
  String get ordConfirmPickedUpBody =>
      'The order will be completed and the compartment released. Only confirm once you\'ve taken your items out.';

  @override
  String get ordPickedUp => 'Picked up';

  @override
  String ordBoxHasTicket(Object id) {
    return 'This compartment already has ticket RPT-$id being handled by a technician.';
  }

  @override
  String get ordCancelled => 'Order cancelled';

  @override
  String get ordMyOrdersSubtitle => 'Manage your orders';

  @override
  String get ordTabRecent => 'Recent';

  @override
  String get ordTabInUse => 'In use';

  @override
  String get ordTabCompleted => 'Completed';

  @override
  String get ordTabCancelled => 'Cancelled';

  @override
  String get ordTabAwaitingPickup => 'To pick up';

  @override
  String get ordListLoading => 'Loading orders...';

  @override
  String get ordNoOrdersYet => 'No orders yet';

  @override
  String get ordNoMatchingOrders => 'No matching orders';

  @override
  String get ordIncomingLoading => 'Loading incoming parcels...';

  @override
  String get ordNoIncoming => 'No incoming parcels';

  @override
  String get ordNoIncomingHint =>
      'When someone sends a parcel to your phone number, it will appear here.';

  @override
  String get ordNoIncomingMatch =>
      'No incoming parcels match the selected filter.';

  @override
  String get ordMyOrders => 'My orders';

  @override
  String get ordIncoming => 'Incoming';

  @override
  String ordPickupDeadlineValue(Object time) {
    return 'Pick up by: $time';
  }

  @override
  String get ordLockerNameUnknown => 'Locker name unavailable';

  @override
  String get ordPayAndPickup => 'Pay & pick up';

  @override
  String get ordAwaitingTechnician => 'Awaiting technician';

  @override
  String get ordReview => 'Review';

  @override
  String get ordDropIntoLocker => 'Drop off in locker';

  @override
  String get ordPickupNow => 'Pick up now';

  @override
  String get ordOvertimePausedNoTime =>
      'Overtime fee paused — waiting for a technician, no payment needed yet';

  @override
  String ordOvertimePausedSince(Object time) {
    return 'Overtime fee paused since $time — no payment needed yet';
  }

  @override
  String ordStorageExpiredTapPay(Object hours) {
    return 'Overdue $hours — items go to the counter, see Collect at the counter';
  }

  @override
  String get ordOverdueMayCharge => 'Order overdue — fees may apply';

  @override
  String ordRelocatedTitle(Object box) {
    return 'Safely moved to compartment $box';
  }

  @override
  String ordRelocatedSubtitle(Object oldBox) {
    return 'A technician moved your items from the old compartment (#$oldBox) to a new one due to an issue. The new PIN is ready.';
  }

  @override
  String ordCheckedNoIssueTitle(Object box) {
    return 'Technician checked: $box has no issue';
  }

  @override
  String get ordCheckedNoIssueSubtitle =>
      'The compartment works normally; pick up with your PIN as usual. See the technician\'s response in the ticket.';

  @override
  String ordResolvedTitle(Object box) {
    return '$box has been checked & fixed by a technician';
  }

  @override
  String get ordResolvedSubtitle =>
      'Your belongings in the compartment are kept safe.';

  @override
  String ordReportedTitle(Object box) {
    return '$box has been reported';
  }

  @override
  String get ordReportedCancelHint =>
      'Please cancel this order and book another compartment (or contact a technician).';

  @override
  String get ordReportedBlocked =>
      'Your items are still safe in the compartment. A technician is on it — the overtime fee is paused, no payment needed yet.';

  @override
  String get ordReportedCanOpen =>
      'A technician will check the compartment. You can still open it with your PIN — the overtime fee is paused from the time of the report.';

  @override
  String ordReasonValue(Object reason) {
    return 'Reason: $reason';
  }

  @override
  String get ordViewRelocation => 'View relocation details & technician photos';

  @override
  String get ordViewRecord => 'View record & evidence photos';

  @override
  String get ordPayOvertimeFee => 'Pay overtime fee';

  @override
  String get ordOriginalDeadline => 'Original return deadline';

  @override
  String get ordOverdueDuration => 'Time overdue';

  @override
  String get ordOvertimeRate => 'Overtime rate';

  @override
  String get ordCapRule => 'Fee cap rule';

  @override
  String ordCapMax(Object amount) {
    return 'Max $amount';
  }

  @override
  String ordCapPercent(Object percent) {
    return '$percent% of order';
  }

  @override
  String get ordOvertimeFee => 'Overtime fee';

  @override
  String get ordAmountDue => 'Amount due:';

  @override
  String ordPayAmount(Object amount) {
    return 'Pay $amount';
  }

  @override
  String get ordOpenBoxPickup => 'Open compartment to pick up';

  @override
  String get ordBoxReleased => 'Compartment released';

  @override
  String get ordBoxNotAssigned => 'No compartment assigned';

  @override
  String get ordPinCancelledSecurity => '•••••• (Cancelled for security)';

  @override
  String get ordTechInCharge => 'Assigned technician';

  @override
  String get ordRelocationRecordUpper => 'SAFE COMPARTMENT RELOCATION RECORD';

  @override
  String get ordRelocationRecordSubtitle =>
      'Your items were moved to a new compartment because the old one had a technical issue';

  @override
  String get ordOriginalBoxUpper => 'ORIGINAL COMPARTMENT';

  @override
  String ordBoxNumberHash(Object number) {
    return 'Compartment #$number';
  }

  @override
  String get ordTechnicalIssue => 'Technical issue';

  @override
  String get ordNewBoxUpper => 'NEW COMPARTMENT';

  @override
  String get ordHoldingSafely => 'Holding items safely';

  @override
  String get ordOldBoxCheckedAt => 'Old compartment checked at';

  @override
  String get ordMovedAt => 'Moved to new compartment at';

  @override
  String get ordOriginalBoxPin => 'Original compartment PIN';

  @override
  String get ordPinDisabled => 'Disabled (old code expired)';

  @override
  String ordNewBoxPin(Object box) {
    return 'New compartment PIN (#$box)';
  }

  @override
  String ordPinActive(Object pin) {
    return '$pin (Active)';
  }

  @override
  String ordTechPhotos(Object count) {
    return 'Technician photos of the check & relocation ($count photos):';
  }

  @override
  String get ordViewFullRecord =>
      'View the full technician incident record & log ➔';

  @override
  String ordOrderDetailHash(Object id) {
    return 'Order details #$id';
  }

  @override
  String ordServiceHash(Object id) {
    return 'Service #$id';
  }

  @override
  String get ordReviewDroneJourney => 'Review drone journey';

  @override
  String get ordTrackDrone => 'Track drone delivery';

  @override
  String ordPayAndCompletePickup(Object amount) {
    return 'Pay ($amount) & complete pickup';
  }

  @override
  String ordOpenBoxToPickup(Object box) {
    return 'Open $box to pick up';
  }

  @override
  String get ordReorder => 'Reorder';

  @override
  String ordOpenBoxToDrop(Object box) {
    return 'Open $box to drop off';
  }

  @override
  String get ordIDroppedOff => 'I\'ve dropped off the items';

  @override
  String ordPayOvertimeAndOpen(Object amount) {
    return 'Pay overtime fee ($amount) & open';
  }

  @override
  String get ordIPickedUpComplete => 'I\'ve picked up — complete';

  @override
  String ordOpenBoxToReturn(Object box) {
    return 'Open $box to return the locker & pick up';
  }

  @override
  String get ordEndRentalPickup => 'End rental & pick up';

  @override
  String get ordChangePin => 'Change PIN';

  @override
  String get ordAddReceiverEmail => 'Add recipient email';

  @override
  String get ordChangeReceiverEmail => 'Change recipient email';

  @override
  String get ordResendToReceiver => 'Resend details to recipient';

  @override
  String get ordCancelOrder => 'Cancel order';

  @override
  String get ordDirectionsToLocker => 'Directions to locker';

  @override
  String get ordRequestRefund => 'Request a refund';

  @override
  String ordStorageExpiredPay(Object hours) {
    return 'The storage period expired $hours, so the items can no longer be collected at the locker. A technician brings them to the counter; open Collect at the counter to see the status and map and pay what is still owed.';
  }

  @override
  String ordStorageExpiredCheck(Object hours) {
    return 'The storage period expired $hours, so the items can no longer be collected at the locker. A technician brings them to the counter; open Collect at the counter to see the status and map, and wait for the ready notice before going.';
  }

  @override
  String get ordOverduePaidOpen =>
      'The overtime fee for this overdue order is paid. Please open the compartment, take your items and return the locker.';

  @override
  String ordOverdueNeedPay(Object policy) {
    return 'The pickup is overdue — pay the overtime fee to open the locker. $policy';
  }

  @override
  String get ordOverdueHandedOver =>
      'The pickup deadline has passed and the recipient has not collected the parcel yet. The overdue fee is accruing: the recipient pays it in the app to open the compartment, or you tap Pay the overdue fee for the receiver.';

  @override
  String ordUnpaidHold(Object minutes) {
    return 'This order is unpaid. Please pay within $minutes minutes to hold the locker, or tap \"Cancel order\" below to release the compartment now.';
  }

  @override
  String get ordPlace => 'Place';

  @override
  String get ordNewBox => 'New compartment';

  @override
  String ordNewBoxValue(Object box) {
    return 'Compartment $box (Safe)';
  }

  @override
  String get ordOriginalBox => 'Original compartment';

  @override
  String ordOriginalBoxValue(Object box) {
    return 'Compartment $box (Had an issue)';
  }

  @override
  String get ordOldBoxOpenedAt => 'Old compartment opened at';

  @override
  String get ordBoxMovedAt => 'Compartment moved at';

  @override
  String get ordOriginalPin => 'Original PIN';

  @override
  String get ordOrderDate => 'Order date';

  @override
  String get ordRentalDuration => 'Rental duration';

  @override
  String get ordInitialDuration => 'Initial duration';

  @override
  String get ordExtendedDuration => 'Extended time';

  @override
  String get ordTotalRentalDuration => 'Total rental duration';

  @override
  String get ordTotalStorageDuration => 'Total storage time';

  @override
  String get ordOriginalDeadlineShort => 'Original deadline';

  @override
  String get ordCapRuleShort => 'Fee cap';

  @override
  String get ordOvertimeFeeEstimate => 'Estimated overtime fee';

  @override
  String get ordPenaltyStatus => 'Penalty status';

  @override
  String get ordDueToOpen => 'Due to open';

  @override
  String get ordRecipient => 'Recipient';

  @override
  String get ordRecipientEmail => 'Recipient email';

  @override
  String get ordDelegatedAt => 'Delegated at';

  @override
  String get ordExpectedPickup => 'Expected pickup';

  @override
  String get ordDeliveryAddress => 'Delivery address';

  @override
  String get ordFromLocker => 'Sent from locker';

  @override
  String get ordFlightDistance => 'Flight distance';

  @override
  String get ordBasePrice => 'Base price';

  @override
  String get ordExtraFees => 'Extra fees';

  @override
  String get ordPointsUsed => 'Points used';

  @override
  String get ordTotal => 'Total';

  @override
  String get ordRemaining => 'Remaining';

  @override
  String get ordPaidAt => 'Paid at';

  @override
  String get ordParcel => 'Parcel';

  @override
  String get ordDeliveryIncident => 'Delivery incident';

  @override
  String get ordPaused => 'Paused';

  @override
  String get ordPausedAt => 'Paused at';

  @override
  String get ordDeliveryIncomplete => 'Delivery not completed';

  @override
  String get ordRecordedAt => 'Recorded at';

  @override
  String get ordParcelReturned => 'Parcel returned to you';

  @override
  String ordNewBoxPinUpper(Object box) {
    return 'PIN for the NEW compartment (#$box):';
  }

  @override
  String get ordOldPinDisabledNote =>
      '🔒 The old compartment PIN has been disabled. Only use the code above to open the new compartment.';

  @override
  String get ordPickupCodeForTech =>
      'Pickup code — read it to the technician when they arrive';

  @override
  String get ordTimeline => 'Timeline';

  @override
  String get payMethodWallet => 'Lock.R wallet';

  @override
  String get payMethodSepay => 'Bank transfer (SePay)';

  @override
  String get payMethodCash => 'Cash';

  @override
  String get ordPaymentMethod => 'Payment method';

  @override
  String get ordTransactionId => 'Transaction ID';

  @override
  String get ordPaymentTime => 'Payment time';

  @override
  String get ordTransferred => 'Transferred';

  @override
  String get ordRejected => 'Rejected';

  @override
  String get ordAwaitingTransfer => 'Awaiting transfer';

  @override
  String ordRefundHash(Object id) {
    return 'Refund #$id';
  }

  @override
  String get ordRefundAmount => 'Refund amount';

  @override
  String get ordReceivingAccount => 'Receiving account';

  @override
  String get ordCompletedAt => 'Completed at';

  @override
  String get ordRequestedAt => 'Requested at';

  @override
  String get ordSeeRefunds => 'See details under Refunds';

  @override
  String get ordExtensionPayment => 'Rental extension payment';

  @override
  String ordAttemptN(Object n) {
    return 'Attempt $n';
  }

  @override
  String get ordInterventionRecord => 'Intervention & asset protection record:';

  @override
  String ordBoxIncidentTitle(Object code) {
    return 'Compartment incident - Order #$code';
  }

  @override
  String get ordViewTechEvidence => 'View details & technician evidence photos';

  @override
  String get ordInfoRelocated =>
      'ℹ️ Your items have been moved to a new compartment. Please check the new opening code in the app.';

  @override
  String get ordInfoSealedHub =>
      'ℹ️ Your items were sealed safely and taken to the Hub. Staff will contact you to rearrange.';

  @override
  String get ordInfoHandedOver =>
      'ℹ️ Your items were handed over in person. If you have questions, please contact customer support.';

  @override
  String get ordEmailWithCode =>
      'Lock.R will resend the locker code, pickup place and deadline to this email. Edit the email if the recipient didn\'t get the message.';

  @override
  String get ordEmailOrderInfo =>
      'The parcel isn\'t in the locker yet: Lock.R will resend the upcoming-order email (without a code). The locker code is sent once you drop the parcel off.';

  @override
  String get ordEmailSaveOnly =>
      'The order is unpaid. Lock.R will notify the recipient at this email once it\'s paid, and send the locker code when you drop the parcel off.';

  @override
  String get ordEnterRecipientEmail => 'Enter the recipient\'s email';

  @override
  String get ordSaveEmail => 'Save email';

  @override
  String get ordSendEmail => 'Send email';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonCopyTapHint => 'Tap to copy';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonFullNameShort => 'Full name';

  @override
  String get commonSubtotal => 'Subtotal';

  @override
  String get commonDiscountCode => 'Discount code';

  @override
  String get commonRewardPoints => 'Reward points';

  @override
  String get commonChooseLocker => 'Choose locker';

  @override
  String get commonBoxType => 'Compartment type';

  @override
  String get commonSelectedLocker => 'Selected locker';

  @override
  String get commonNoFreeBoxes => 'Full';

  @override
  String commonFreeBoxes(Object count) {
    return '$count free';
  }

  @override
  String get commonStayToPay => 'Stay and pay';

  @override
  String get commonCancelAndExit => 'Cancel order & exit';

  @override
  String get commonPaymentEyebrow => 'LOCK.R • PAYMENT';

  @override
  String commonOrderCode(Object code) {
    return 'Order $code';
  }

  @override
  String commonScanQrPayHold(Object minutes) {
    return 'Scan the QR code above and transfer within $minutes minutes to hold the compartment — the drop-off code will appear automatically after payment.';
  }

  @override
  String commonScanQrPayHoldRent(Object minutes) {
    return 'Scan the QR code above and transfer within $minutes minutes to hold the compartment — the opening code will appear automatically after payment.';
  }

  @override
  String get commonPaySuccessPinReady =>
      'Payment successful! Your compartment PIN is ready.';

  @override
  String daysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String pricePerDay(Object price) {
    return '$price/day';
  }

  @override
  String get sizeSmallShort => 'Small';

  @override
  String get sizeMediumShort => 'Medium';

  @override
  String get sizeLargeShort => 'Large';

  @override
  String get boxOfOrder => 'the order\'s compartment';

  @override
  String get sendBoxOpened =>
      'The compartment is open — put the parcel in, close the door and tap confirm.';

  @override
  String get sendBoxOpenFailed => 'Couldn\'t open the compartment';

  @override
  String get sendDroppedShare =>
      'Parcel dropped off. Send the pickup code to the recipient with the Share button below.';

  @override
  String get sendEnterRecipientEmail =>
      'Enter the recipient\'s email so Lock.R can send the locker code';

  @override
  String get sendEnterRecipientPhone => 'Enter the recipient\'s phone number';

  @override
  String get sendPhone10Digits =>
      'The phone number has 10 digits and starts with 0';

  @override
  String get sendCancelCreateQuestion => 'Cancel this order?';

  @override
  String sendCancelCreateBody(Object minutes) {
    return 'The order isn\'t paid yet. If you leave now or don\'t pay within $minutes minutes, the order will be cancelled and the compartment released.';
  }

  @override
  String get sendCancelledReleased =>
      'Order cancelled and compartment released.';

  @override
  String get sendTitle => 'Send via locker';

  @override
  String get sendSubtitle => 'Send items quickly & easily';

  @override
  String get sendCreateAndGetPin => 'Create send order';

  @override
  String get sendLoadingLockers => 'Loading lockers...';

  @override
  String get sendIntro =>
      '2-step parcel send: (1) Open the compartment once to drop off your parcel & confirm → (2) Lock.R issues a fresh pickup OTP via email/app to the recipient; afterwards you can only view order details.';

  @override
  String get sendCellTypesNote =>
      'Parcels can use standard or suitcase (XL) compartments. Suitcase compartments have their own, higher sending fee; storage beyond the included hours is charged at the rental rate of the compartment type (suitcase compartments at the suitcase rate). Make sure your parcel fits before creating the order.';

  @override
  String sendXlFeeAndRate(String fee, String price) {
    return 'Sending fee $fee · extra hours $price/h';
  }

  @override
  String get sendRecipientPhoneHint => 'Recipient\'s phone number';

  @override
  String get sendRecipientNameHint => 'Recipient\'s name (optional)';

  @override
  String get sendRecipientEmailHint => 'Recipient\'s email';

  @override
  String get sendEmailInfo =>
      'Lock.R emails the recipient after payment and automatically sends the pickup OTP once you confirm dropping the parcel off. You can resend the email from order details.';

  @override
  String get sendRecipientMessage => 'Message for the recipient';

  @override
  String get sendMessageHint => 'E.g. Fragile, handle with care (optional)';

  @override
  String sendBoxSize(Object size) {
    return '$size compartment';
  }

  @override
  String get sendSelectedBox => 'Selected compartment';

  @override
  String sendFeePerParcel(Object price) {
    return '$price/parcel';
  }

  @override
  String get sendBoxTaken =>
      'This compartment was just booked — choose another';

  @override
  String get sendStep1Title => 'Step 1 — Drop off the parcel';

  @override
  String sendStep1Body(Object box) {
    return 'Go to the locker, enter the PIN below to open $box, put the parcel in and close the door.';
  }

  @override
  String get sendStep2Title => 'Step 2 — Dropped off & handed over';

  @override
  String get sendPinSentToRecipient =>
      'A fresh pickup OTP has been sent to the recipient\'s email and Incoming Orders tab (OTP hidden from sender).';

  @override
  String get sendSharePinWithRecipient =>
      'A fresh pickup OTP has been sent automatically to the recipient\'s email (OTP hidden from sender).';

  @override
  String get sendPaySuccessHandedOver =>
      'Payment successful! Open the compartment once to drop off, then confirm.';

  @override
  String get sendRecipientEntersPin =>
      'The recipient enters the PIN at the locker to pick up';

  @override
  String get sendEnterPinToDrop =>
      'One-time drop-off PIN (enter at the locker to put parcel in; confirming generates a fresh OTP for the recipient)';

  @override
  String get sendLockrAccount => 'Lock.R account';

  @override
  String get sendHasAccount => 'Yes — OTP sent to app & email after drop-off';

  @override
  String get sendNoAccount => 'No — OTP sent via email after drop-off';

  @override
  String sendPickupBefore(Object deadline, Object remaining, Object policy) {
    return 'The recipient must pick up before $deadline ($remaining). $policy';
  }

  @override
  String get sendDropInstructions =>
      'Open the compartment once with the button below or enter the PIN at the locker, put the parcel in, close the door and confirm. You can also confirm on the locker screen.';

  @override
  String get sendOpenToDrop => 'Open compartment to drop off';

  @override
  String get sendIDropped => 'I\'ve dropped off the parcel';

  @override
  String get sendStepDrop => 'Drop off';

  @override
  String get sendStepRecipientPicks => 'Recipient picks up';

  @override
  String get sendClosedCompletedTitle =>
      'The recipient has picked up the parcel';

  @override
  String get sendClosedCompletedBody =>
      'This order is complete — the compartment is free again and its code no longer works.';

  @override
  String get sendClosedCanceledTitle => 'Order cancelled';

  @override
  String get sendClosedCanceledBody =>
      'This order can no longer be used: no opening, no drop-off confirmation. Create a new order to send again.';

  @override
  String get sendClosedExpiredTitle => 'Pickup deadline passed';

  @override
  String get sendClosedExpiredBody =>
      'The recipient didn\'t pick up in time, so the parcel is being taken to the counter. See how to collect it in My orders.';

  @override
  String get sendConfirmAfterOpen =>
      'This button turns on once the compartment has been opened with the drop-off code (button above or PIN at the locker).';

  @override
  String get orderClosedOtherTitle => 'Order closed';

  @override
  String orderClosedOtherBody(Object status) {
    return 'Current status: $status. See the details in My orders.';
  }

  @override
  String get rentClosedCompletedTitle => 'Rental ended';

  @override
  String get rentClosedCompletedBody =>
      'The compartment is free again and its Access PIN no longer works.';

  @override
  String get rentClosedCanceledTitle => 'Rental cancelled';

  @override
  String get rentClosedCanceledBody =>
      'The Access PIN no longer works. Create a new order to rent again.';

  @override
  String get rentClosedExpiredTitle => 'Rental overdue';

  @override
  String get rentClosedExpiredBody =>
      'Your items are being taken to the counter. See how to collect them in My orders.';

  @override
  String get rentPaymentWaiting =>
      'Waiting for payment confirmation, please wait a moment';

  @override
  String get rentOpenedStart => 'Compartment opened — your rental has started!';

  @override
  String get rentOpenSimulated =>
      'Couldn\'t open the real compartment (simulated: drop-off confirmed & rental started)';

  @override
  String get rentCancelQuestion => 'Cancel this rental?';

  @override
  String rentCancelBody(Object minutes) {
    return 'The rental isn\'t paid yet. If you leave now or don\'t pay within $minutes minutes, the order will be cancelled and the compartment released.';
  }

  @override
  String get rentCancelledReleased =>
      'Rental cancelled and compartment released.';

  @override
  String get rentTitle => 'Rent a storage locker';

  @override
  String get rentSubtitle => 'Choose a locker & rental time';

  @override
  String get rentNow => 'Rent now';

  @override
  String get rentLoadingInfo => 'Loading locker information...';

  @override
  String get rentIntro =>
      'Rent a compartment to store your things by the hour or day. The Access PIN can be used as many times as you need during the rental.';

  @override
  String get rentDuration => 'Rental duration';

  @override
  String get rentOptionalHint => 'Optional...';

  @override
  String rentDiscountValue(Object amount) {
    return 'Discount: -$amount';
  }

  @override
  String rentPointsValue(Object value) {
    return 'Reward points: $value';
  }

  @override
  String get rentByHour => 'By hour';

  @override
  String get rentByDay => 'By day';

  @override
  String get rentMinusDay => '1 day less';

  @override
  String rentDaysHours(Object days, Object hours) {
    return '$days days · $hours hours';
  }

  @override
  String get rentPlusDay => '1 more day';

  @override
  String get rentRunning => 'Rental in progress';

  @override
  String rentPinUntil(Object time) {
    return 'The Access PIN opens the compartment as many times as needed until $time.';
  }

  @override
  String get rentPinMultiUse =>
      'The Access PIN can be reused during the rental';

  @override
  String rentExpiresAt(Object deadline, Object remaining, Object policy) {
    return 'Rental ends: $deadline ($remaining). $policy';
  }

  @override
  String get rentHeldDropOff => 'Compartment held — drop off your items';

  @override
  String rentEnterPinToOpen(Object box) {
    return 'Enter the Access PIN to open $box or use the button below to start the rental.';
  }

  @override
  String get rentOpenToDrop => 'Open compartment to drop off';

  @override
  String get rentExtensionUnpaid =>
      'There\'s an unpaid extension fee — pay it before ending the rental.';

  @override
  String get rentDoneSeeOrders => 'Done — see it in My orders';

  @override
  String get cellAvailable => 'Free';

  @override
  String get cellReservedHeld => 'Held';

  @override
  String get cellOccupied => 'Occupied';

  @override
  String get cellAwaitingTechCheck => 'Awaiting technician check';

  @override
  String get cellCleaning => 'Cleaning';

  @override
  String get stAwaitingDropoff => 'Awaiting drop-off';

  @override
  String get stAwaitingDispatch => 'Awaiting dispatch';

  @override
  String get stAccepted => 'Accepted';

  @override
  String get stLaunching => 'Launching';

  @override
  String get stDropReported => 'Drop reported';

  @override
  String get stPickupAssigned => 'Technician on the way to collect';

  @override
  String get stPickedUpByTech => 'Collected by technician';

  @override
  String get stFailed => 'Delivery failed';

  @override
  String get stDeparted => 'Drone departed';

  @override
  String get stEnRoute => 'Drone in flight';

  @override
  String get stApproaching => 'Drone approaching';

  @override
  String get stArrived => 'Drone arrived';

  @override
  String get stReadyForPickup => 'Ready for pickup';

  @override
  String get stStoring => 'In locker';

  @override
  String get stCollected => 'Collected';

  @override
  String get stProcessing => 'Processing';

  @override
  String get stReadyToReturn => 'Ready to return';

  @override
  String get stNew => 'New';

  @override
  String get stDone => 'Done';

  @override
  String get stNotConfirmed => 'Not confirmed';

  @override
  String get typeLaundry => 'Laundry';

  @override
  String get typeStorage => 'Storage';

  @override
  String get typeParcel => 'Parcel pickup';

  @override
  String incidentSince(Object time) {
    return ' since $time';
  }

  @override
  String incidentReportedCanOpen(Object since) {
    return 'You reported a compartment issue — a technician will come to check it. You can still open the compartment with your PIN to take your items; the overtime fee is paused$since.';
  }

  @override
  String incidentBlocked(Object since) {
    return 'The compartment is waiting for a technician. Your items are still safe inside and the overtime fee is paused$since — no payment or extension needed. Lock.R will let you know when you can pick up.';
  }

  @override
  String durDaysHours(Object days, Object hours) {
    return '${days}d ${hours}h';
  }

  @override
  String durHoursMinutes(Object hours, Object minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get durUnderMinute => 'under 1 minute';

  @override
  String timeRemaining(Object time) {
    return '$time left';
  }

  @override
  String timeOverdueBy(Object time) {
    return 'Overdue by $time';
  }

  @override
  String get credEnterPinAtLocker =>
      'Enter the PIN on the locker screen to open the compartment';

  @override
  String get credPinCopied => 'PIN copied';

  @override
  String credAt(Object name) {
    return 'At: $name';
  }

  @override
  String unlockOpenBox(Object box) {
    return 'Open $box';
  }

  @override
  String get unlockOverdueRental =>
      'The rental is overdue. The overtime fee has been recorded — please take your items and close the locker to finish returning it.';

  @override
  String get unlockEndsRental =>
      'Opening the compartment will end the rental and release it. Please take all your items.';

  @override
  String get extrasNotEligible => 'This order isn\'t eligible for this code';

  @override
  String get extrasCodeInvalid => 'Invalid or expired code';

  @override
  String extrasCodeApplied(Object code) {
    return 'Applied code \"$code\"';
  }

  @override
  String get extrasChooseCode => 'Choose a discount code';

  @override
  String get extrasNoCodes => 'No discount codes yet.';

  @override
  String get extrasNoCodesHere =>
      'No discount codes available for this locker.';

  @override
  String get tierBronze => 'Bronze';

  @override
  String get tierSilver => 'Silver';

  @override
  String get tierGold => 'Gold';

  @override
  String get tierPlatinum => 'Platinum';

  @override
  String tierNextPoints(Object points, Object tier) {
    return '$points points to $tier';
  }

  @override
  String tierYouHavePoints(Object points) {
    return 'You have $points points';
  }

  @override
  String tierRank(Object tier) {
    return '$tier tier';
  }

  @override
  String get tierHighest => 'top tier';

  @override
  String get payStatusPaid => 'Paid';

  @override
  String get payStatusPending => 'Awaiting payment';

  @override
  String get payStatusFailed => 'Payment error';

  @override
  String get payStatusNone => 'No payment yet';

  @override
  String rulesRentRange(Object min, Object max) {
    return 'Rent from $min to $max.';
  }

  @override
  String rulesEvery24h(Object price) {
    return 'Each 24 hours costs $price.';
  }

  @override
  String rulesDailyCapFrom(Object hours, Object price) {
    return 'Renting $hours hours or more in a day is charged the daily rate of $price.';
  }

  @override
  String rulesRentalOvertime(Object rate) {
    return 'Overtime is charged at $rate until you pick up or extend.';
  }

  @override
  String get rulesNoOvertimeFee => 'No overtime fee.';

  @override
  String rulesPercentOfOrder(Object percent) {
    return '$percent% of the order value';
  }

  @override
  String rulesCapSuffix(Object caps) {
    return ' (up to $caps)';
  }

  @override
  String get rulesAnd => ' and ';

  @override
  String rulesOvertimeFee(Object rate, Object cap) {
    return 'Overtime fee $rate$cap.';
  }

  @override
  String rulesSendPickup(Object hours, Object policy) {
    return 'The recipient has $hours hours to pick up after you drop off the parcel. $policy';
  }

  @override
  String rulesDronePickup(Object hours, Object policy) {
    return 'The order is stored for $hours hours after the drone drops it into the compartment. The exact deadline is announced as soon as it arrives. $policy';
  }

  @override
  String rulesDroneStoredUntil(Object hours, Object deadline) {
    return 'The order is stored for $hours hours; please pick it up before $deadline.';
  }

  @override
  String rulesLoyaltyEarn(Object percent, Object value) {
    return 'Earn $percent% of what you pay as points (1 point = $value), added when the order is completed.';
  }

  @override
  String get rulesRedeemDisabled => 'Paying with points isn\'t available yet.';

  @override
  String rulesRedeemMin(Object points) {
    return ' (from $points points)';
  }

  @override
  String rulesRedeem(Object value, Object percent, Object min) {
    return '1 point = $value at checkout, up to $percent% of the order value$min.';
  }

  @override
  String get loyaltyRedeemDisabled => 'Paying with points isn\'t available yet';

  @override
  String get loyaltyFullyDiscounted =>
      'The order is fully discounted, no points needed';

  @override
  String get loyaltyNoPoints =>
      'You have no points yet — points are added when an order is completed';

  @override
  String loyaltyBelowMin(Object balance, Object min) {
    return 'You have $balance points; at least $min points are needed per use';
  }

  @override
  String loyaltyOrderTooSmall(Object min) {
    return 'The order value is too low to use the minimum $min points';
  }

  @override
  String loyaltyOffer(Object points, Object amount) {
    return 'Use $points points · $amount off';
  }

  @override
  String loyaltyYouHave(Object balance) {
    return 'You have $balance points';
  }

  @override
  String loyaltyRule(Object value, Object percent) {
    return '1 point = $value, up to $percent% of the order value';
  }

  @override
  String loyaltyPointsDiscount(Object amount, Object points) {
    return '-$amount ($points points)';
  }

  @override
  String get loyaltyCantUseNow =>
      'Reward points can\'t be used right now — the order is charged in full.';

  @override
  String loyaltyPlusPoints(Object points) {
    return '+$points points';
  }

  @override
  String get loyaltyWillEarn => 'Points to be earned';

  @override
  String get loyaltyEarned => 'Points earned';

  @override
  String get loyaltyNotRecorded => 'Not recorded yet';

  @override
  String loyaltyReversed(Object text, Object points) {
    return '$text · $points reversed';
  }

  @override
  String get loyaltyChecking => 'Checking reward points...';

  @override
  String get loyaltyLoadFailed =>
      'Couldn\'t load reward points — the order is charged in full.';

  @override
  String get loyaltyUsePoints => 'Use reward points';

  @override
  String get sepayCreateFailed =>
      'Couldn\'t create the payment. Please try again.';

  @override
  String get sepayNoQr =>
      'The server didn\'t return a VietQR code for this payment. Please try again later.';

  @override
  String get sepayNoTxForSim =>
      'No transaction ID to simulate yet. Please try again.';

  @override
  String get sepayReceivedUpdating =>
      'Payment received, updating your order...';

  @override
  String sepayPartial(Object received, Object remaining) {
    return 'Received $received — $remaining still due. The QR code below is for the remaining amount.';
  }

  @override
  String get sepayScanToPay => 'Scan the VietQR code to pay';

  @override
  String get sepayQrLoadFailed => 'Couldn\'t load the QR code';

  @override
  String get sepayAccountNumber => 'Account number:';

  @override
  String get sepayAmountToTransfer => 'Amount to transfer:';

  @override
  String get sepayTransferContent => 'Transfer description:';

  @override
  String get sepayContentCopied => 'Transfer description copied';

  @override
  String get sepayWaiting => 'Waiting for payment confirmation…';

  @override
  String get sepayAutoUpdate =>
      'Updates automatically once the payment arrives.';

  @override
  String get sepayPayWithBankApp => 'Pay with banking app';

  @override
  String get sepayTransferExact =>
      'Transfer to the exact account number, amount and description below.';

  @override
  String get sepayCreatingQr => 'Creating payment code…';

  @override
  String get apiErrBleTestNotGranted =>
      'Your account hasn\'t been allowed by an admin to test Bluetooth opening at this locker.';

  @override
  String get apiErrResolutionPhotoRequired =>
      'At least 1 acceptance photo is needed before resolving the ticket.';

  @override
  String get apiErrLandingPadAbsent => 'This locker has no drone landing pad.';

  @override
  String get apiErrLandingPadStatusInvalid => 'Invalid landing pad status.';

  @override
  String get apiErrReportNotClaimable =>
      'The ticket is no longer waiting to be claimed.';

  @override
  String get apiErrDroneRouteRequired =>
      'Please choose both the sending and receiving lockers.';

  @override
  String get apiErrDroneRouteInvalid =>
      'The sending and receiving lockers must be different.';

  @override
  String get apiErrDroneRouteTooFar =>
      'The receiving locker is beyond the drone\'s range from this pickup area.';

  @override
  String get apiErrDroneRouteTooShort =>
      'The receiving locker is too close to the pickup point for drone delivery — please drop the parcel directly at the receiving locker.';

  @override
  String get apiErrDronePickupOutOfRange =>
      'The pinned location is outside the pickup radius of the drone sending locker. This distance is measured from your home to the sending locker, not the flight distance between the two lockers. Check the pin on the map and choose the location again.';

  @override
  String get apiErrDroneNoSourceLocker =>
      'No locker near you is ready to launch a drone right now. Please try again later.';

  @override
  String get apiErrDroneLockerLocationMissing =>
      'The receiving locker has no coordinates yet, so drones can\'t deliver there.';

  @override
  String get apiErrDronePickupAddressRequired =>
      'Please enter the pickup address.';

  @override
  String get apiErrDronePickupLocationRequired =>
      'Please choose the pickup location on the map.';

  @override
  String get apiErrDroneSenderNameRequired =>
      'Please enter the sender\'s name.';

  @override
  String get apiErrDroneSenderPhoneInvalid =>
      'The sender\'s phone number is invalid.';

  @override
  String get apiErrDroneSenderEmailInvalid => 'The sender\'s email is invalid.';

  @override
  String get apiErrDroneReceiverNameRequired =>
      'Please enter the recipient\'s name.';

  @override
  String get apiErrDroneReceiverEmailInvalid =>
      'The recipient\'s email is invalid.';

  @override
  String get apiErrSendToSelf =>
      'The recipient\'s email / phone is your own account. Sending is for someone else — to keep items for yourself, rent a box instead.';

  @override
  String get apiErrDroneParcelCategoryRequired =>
      'Please choose the parcel type.';

  @override
  String get apiErrDronePickupNotOffered =>
      'This pickup is no longer offered to you.';

  @override
  String get apiErrDronePickupOfferExpired => 'The pickup offer has expired.';

  @override
  String get apiErrDronePickupNotAssignedToUser =>
      'This pickup isn\'t assigned to you.';

  @override
  String get apiErrDronePickupNotFound =>
      'The order has no pickup job yet (it may not be paid).';

  @override
  String get apiErrDronePickupCodeInvalid =>
      'Incorrect pickup code. Ask the sender to read the code in the order again.';

  @override
  String get apiErrDronePickupParcelNotVerified =>
      'Confirm the parcel matches its declaration, or report that it couldn\'t be collected.';

  @override
  String get apiErrDroneParcelNotPickedUp =>
      'The parcel hasn\'t been collected from the sender yet.';

  @override
  String get apiErrDroneOrderBlocked =>
      'The order is paused due to an incident; pickup is on hold for now.';

  @override
  String get apiErrDroneTechnicianLocationRequired =>
      'Turn on location to start a shift for pickup jobs.';

  @override
  String get apiErrDroneTechnicianHasActivePickup =>
      'You still have an accepted pickup. Complete it or report it as not collected before ending your shift.';

  @override
  String get apiErrDroneTechnicianOffDuty => 'This technician isn\'t on shift.';

  @override
  String get apiErrDroneTechnicianBusy =>
      'This technician is busy with another job.';

  @override
  String get apiErrRecoveryAlreadyClaimed =>
      'Another technician already claimed this recovery job.';

  @override
  String get apiErrRecoveryOfferNotFound =>
      'You were not among the technicians offered this job.';

  @override
  String get apiErrDroneFailureReasonInvalid =>
      'Invalid reason for this action.';

  @override
  String get apiErrDroneUnchanged =>
      'This drone is already assigned to the mission.';

  @override
  String get apiErrDroneFlightsSuspended =>
      'Drone delivery is temporarily suspended (weather or an operational incident).';

  @override
  String get apiErrDroneOutsideFlightHours =>
      'Outside the allowed drone flight hours.';

  @override
  String get apiErrDroneOpenOrderLimit =>
      'You have too many unfinished drone orders. Complete or cancel some before placing another.';

  @override
  String get apiErrDroneProhibitedItemsNotDeclared =>
      'You must confirm the parcel contains no items prohibited from flight.';

  @override
  String get apiErrDroneParcelSizeInvalid =>
      'Enter the parcel\'s length, width and height, or leave all three empty.';

  @override
  String get apiErrDroneParcelTooLarge =>
      'The parcel doesn\'t fit the drone\'s cargo bay.';

  @override
  String get apiErrDroneParcelCategoryInvalid => 'Invalid parcel type.';

  @override
  String get apiErrDroneDeclaredValueTooHigh =>
      'The declared value exceeds what a drone is allowed to carry.';

  @override
  String get apiErrDroneParcelNotDropped =>
      'The sender hasn\'t confirmed dropping the parcel into the sending compartment, so it can\'t be accepted yet.';

  @override
  String get apiErrDroneParcelReturnNotPending =>
      'This order has no parcel waiting to be returned.';

  @override
  String get apiErrDroneBatteryUnknown =>
      'The drone\'s battery level is unknown; update it before flying.';

  @override
  String get apiErrDroneSurchargeNotOwed =>
      'The order no longer owes a weight surcharge.';

  @override
  String get apiErrDroneSourceNotFound => 'Sending locker not found.';

  @override
  String get apiErrDroneDestinationNotFound => 'Receiving locker not found.';

  @override
  String get apiErrDroneLockerInactive =>
      'The sending or receiving locker is out of service.';

  @override
  String get apiErrDroneSourceCellUnavailable =>
      'The drone compartment at the sending locker has another order. Please wait for the flight team to load it or choose another locker.';

  @override
  String get apiErrDroneSourceCellMismatch =>
      'The selected drone compartment doesn\'t belong to this sending locker.';

  @override
  String get apiErrDroneCellRequired =>
      'Drone delivery can only be booked from a drone compartment.';

  @override
  String get apiErrBoxNotAvailable =>
      'The compartment is no longer free. Please choose another compartment or locker.';

  @override
  String get apiErrDroneDemoNotAllowed =>
      'Your account isn\'t allowed to use drone simulation mode.';

  @override
  String get apiErrDroneOrderUnpaid =>
      'The order is unpaid, so it can\'t be accepted yet.';

  @override
  String get apiErrDroneOrderStatusInvalid =>
      'The order is no longer at a step that allows this action.';

  @override
  String get apiErrDroneMissionAlreadyExists =>
      'Another dispatcher has already accepted this order.';

  @override
  String get apiErrDroneMissionStatusInvalid =>
      'The mission is no longer at a step that allows this action.';

  @override
  String get apiErrDroneMissionNotAssignedToUser =>
      'Only the dispatcher who accepted this mission can act on it.';

  @override
  String get apiErrDroneWrongSourceLocker =>
      'The selected drone isn\'t parked at the order\'s sending locker.';

  @override
  String get apiErrDroneInactive => 'The drone is out of service.';

  @override
  String get apiErrDroneNotIdle =>
      'The drone is no longer available; choose another one.';

  @override
  String get apiErrDroneBatteryTooLow =>
      'The drone\'s battery is too low to fly; charge it first.';

  @override
  String get apiErrDroneStatusConflict =>
      'The drone\'s status just changed; reload and try again.';

  @override
  String get apiErrDroneReservationLost =>
      'The drone is no longer reserved for this mission (it may have reported a fault).';

  @override
  String get apiErrDronePayloadTooHeavy =>
      'The parcel exceeds the drone\'s payload limit.';

  @override
  String get apiErrDroneLoadingNotConfirmed =>
      'Confirm loading before launching.';

  @override
  String get apiErrDroneSurchargeUnpaid =>
      'The parcel is heavier than declared. Wait for the customer to pay the difference before launching.';

  @override
  String get apiErrDroneParcelWeightInvalid => 'Invalid parcel weight.';

  @override
  String get apiErrDroneAlreadyInFlight =>
      'The drone has already taken off; the mission can\'t be cancelled.';

  @override
  String get apiErrDroneCancelNoteRequired =>
      'Please add a note when choosing the Other reason.';

  @override
  String get apiErrDroneStageAutomated =>
      'Simulated orders advance automatically; no manual confirmation needed.';

  @override
  String get apiErrDroneReceiverPhoneInvalid =>
      'The recipient\'s phone number is invalid.';

  @override
  String get apiErrLockerInactive => 'The locker is out of service.';

  @override
  String get apiErrLandingPadUnavailable =>
      'The drone landing pad isn\'t ready.';

  @override
  String get apiErrDroneOwnershipRequired =>
      'You need to take charge of this drone first.';

  @override
  String get apiErrDroneAlreadyAssigned =>
      'Another technician is already in charge of this drone.';

  @override
  String get apiErrDroneActiveMission =>
      'The drone has an active mission; you can only report a fault (FAULT).';

  @override
  String get apiErrDroneFaultReasonRequired =>
      'Please enter a reason when reporting a drone fault.';

  @override
  String get apiErrDronePaymentRequiredBeforePickup =>
      'Please pay for the drone order before opening the locker to pick up.';

  @override
  String get apiErrOrderStatusInvalid =>
      'The order is no longer in a state that allows this action.';

  @override
  String get apiErrNotSupportedUpdate =>
      'The server doesn\'t support this feature yet. Please update the system and try again.';

  @override
  String get apiErrForbidden => 'You don\'t have permission to do this';

  @override
  String get apiErrConnection => 'Server connection error';

  @override
  String get apiErrGeneric => 'Something went wrong';

  @override
  String get commonSending => 'Sending...';

  @override
  String get commonDescription => 'Description';

  @override
  String get commonNo => 'No';

  @override
  String get commonOrder => 'Order';

  @override
  String get commonTime => 'Time';

  @override
  String get commonMessage => 'Message';

  @override
  String get recvLoadFailed =>
      'Couldn\'t read the order details. Please try again.';

  @override
  String get recvNotInList =>
      'The order is no longer in your list (it may have been delegated to someone else). Showing saved information.';

  @override
  String get recvSummaryOnly =>
      'The server doesn\'t support full details yet — showing a summary.';

  @override
  String recvEmailSent(Object withCode, Object email) {
    return 'Sent the order details$withCode to $email.';
  }

  @override
  String get recvWithCode => ' with the locker code';

  @override
  String get recvYourEmail => 'your email';

  @override
  String get recvNoEmail => 'No email yet';

  @override
  String get recvNoEmailBody =>
      'Your account has no email to receive order details. Add an email in Profile and send again.';

  @override
  String get recvAddEmail => 'Add email';

  @override
  String get recvDelegateDetail => 'Delegated pickup details';

  @override
  String get recvDetail => 'Incoming order details';

  @override
  String get recvDelegator => 'Delegated by';

  @override
  String get recvSender => 'Sender';

  @override
  String get recvPickupCode => 'Pickup code';

  @override
  String recvOpenBoxPickup(Object box) {
    return 'Open $box to pick up';
  }

  @override
  String get recvTrackDrone => 'Track drone';

  @override
  String get recvSendingEmail => 'Sending email…';

  @override
  String get recvResendEmail => 'Resend details by email';

  @override
  String get recvSenderPhone => 'Sender phone';

  @override
  String get recvSenderEmail => 'Sender email';

  @override
  String get recvRecipientName => 'Recipient name';

  @override
  String get recvRecipientPhone => 'Recipient phone';

  @override
  String get recvDelegatePerson => 'Pickup delegate';

  @override
  String recvYouSuffix(Object name) {
    return '$name (you)';
  }

  @override
  String get recvYou => 'You';

  @override
  String get recvDelegatePhone => 'Delegate phone';

  @override
  String get recvDelegation => 'Delegation';

  @override
  String get recvOwnerDelegated =>
      'The order owner delegated pickup to someone else';

  @override
  String get recvLockerAndBox => 'Locker & compartment';

  @override
  String get recvReceivingLocker => 'Receiving locker';

  @override
  String get recvLockerCode => 'Locker code';

  @override
  String get recvBoxSize => 'Compartment size';

  @override
  String get recvSourceAddress => 'Sending locker address';

  @override
  String get recvSenderNote => 'Sender\'s note';

  @override
  String get recvPickupDeadline => 'Pickup deadline';

  @override
  String get recvTimeLeft => 'Time left';

  @override
  String get recvExpectedPickup => 'Expected pickup';

  @override
  String get recvCreatedAt => 'Created at';

  @override
  String get recvCompletedAt => 'Completed at';

  @override
  String get recvUpdatedAt => 'Last updated';

  @override
  String get recvTimeline => 'Timeline';

  @override
  String get recvDroneJourney => 'Drone journey';

  @override
  String get recvCurrentStage => 'Current stage';

  @override
  String get recvEta => 'Expected arrival';

  @override
  String get recvArrived => 'Arrived';

  @override
  String recvAboutMinutes(Object minutes) {
    return 'About $minutes min';
  }

  @override
  String get recvIncident => 'Incident';

  @override
  String get recvParcelReturnedToSender => 'Parcel returned to sender';

  @override
  String get recvCodeMovedToDelegate =>
      'The order owner delegated pickup to someone else, so the pickup code is no longer shown here.';

  @override
  String get recvCredCaption =>
      'Enter the PIN or scan the QR at the locker, or open the compartment right in the app';

  @override
  String get recvOverdueMayCharge =>
      'The pickup is overdue — overtime fees may apply.';

  @override
  String get recvCompleted =>
      'The order is complete — the parcel has been picked up.';

  @override
  String recvCompletedAtTime(Object time) {
    return 'The order is complete — the parcel was picked up at $time.';
  }

  @override
  String get recvCancelled =>
      'The order was cancelled, so there\'s no pickup code.';

  @override
  String get recvExpired =>
      'The pickup deadline passed and the compartment was reclaimed. Please contact the sender or Lock.R support.';

  @override
  String recvDroneNotReady(Object stage) {
    return '$stage. The pickup code will appear once the drone has placed the parcel in the receiving compartment.';
  }

  @override
  String get recvSenderNotDropped =>
      'The sender hasn\'t dropped off the parcel yet. The pickup code will appear once it\'s in the compartment.';

  @override
  String get recvNotReady =>
      'The parcel isn\'t ready yet. The pickup code will appear once it\'s in the compartment.';

  @override
  String get recvSenderPaid => 'Paid by the sender';

  @override
  String get recvRefundingSender => 'Refunding the sender';

  @override
  String get recvSenderRefunded => 'Refunded to the sender';

  @override
  String get recvSenderUnpaid => 'Not paid by the sender';

  @override
  String get recvOrderCodeCopied => 'Order code copied';

  @override
  String get recvCopyOrderCode => 'Copy order code';

  @override
  String get recvYouAreDelegate =>
      'You\'ve been delegated to pick up this order.';

  @override
  String get recvYouAreRecipient => 'You\'re the recipient of this order.';

  @override
  String recvOverdueBy(Object duration) {
    return 'The pickup is $duration overdue — pick it up soon to avoid overtime fees.';
  }

  @override
  String get recvNoCodeYet =>
      'The order has no pickup code yet — the parcel may not be in the compartment.';

  @override
  String recvBoxOpenedPickup(Object box) {
    return '$box is open — take your parcel and close the door.';
  }

  @override
  String get recvOpenByCodeNotSupported =>
      'The server doesn\'t support opening by code yet. Please enter the code on the locker screen.';

  @override
  String recvLockerWithCode(Object code) {
    return 'Locker $code';
  }

  @override
  String get recvSenderColon => 'Sender:';

  @override
  String get recvIncomingParcel => 'Incoming';

  @override
  String get recvStorageBox => 'Storage compartment';

  @override
  String get recvCodeMovedShort =>
      'The order owner delegated pickup to someone else, so the pickup code is no longer shown here.';

  @override
  String get recvCredCaptionShort =>
      'Enter the PIN at the locker or open the compartment in the app';

  @override
  String get recvReceived => 'Received';

  @override
  String get recvDelegated => 'Pickup delegated';

  @override
  String get recvOverdueHurry =>
      'The pickup is overdue — pick it up soon to avoid extra fees.';

  @override
  String get recvCodeTransferred =>
      'The order owner delegated pickup — the pickup code has moved to the delegate.';

  @override
  String get detailCantCall => 'This device can\'t make calls.';

  @override
  String detailCopiedLabel(Object label) {
    return 'Copied $label';
  }

  @override
  String detailCallLabel(Object label) {
    return 'Call $label';
  }

  @override
  String detailCopyLabel(Object label) {
    return 'Copy $label';
  }

  @override
  String get parcelCategory => 'Parcel type';

  @override
  String get parcelWeight => 'Weight';

  @override
  String get parcelSize => 'Dimensions';

  @override
  String get parcelFragile => 'Fragile';

  @override
  String get parcelFragileYes => 'Yes — handle with care';

  @override
  String get parcelDeclaredValue => 'Declared value';

  @override
  String get parcelNoProhibited => 'No prohibited items declared';

  @override
  String get delegatePhone => 'Delegate\'s phone number';

  @override
  String get delegateName => 'Delegate\'s name (optional)';

  @override
  String get shareCopiedMessage =>
      'Message copied — paste it into Zalo, Messenger or SMS to send to the recipient.';

  @override
  String get shareCantOpenSheet => 'Couldn\'t open the share sheet';

  @override
  String get shareCantOpenSms => 'Couldn\'t open the messaging app';

  @override
  String get shareTheRecipient => 'the recipient';

  @override
  String get shareTitle => 'Send the code to the recipient';

  @override
  String shareBody(Object who) {
    return 'The recipient enters the code on the locker screen to open the compartment. Send a ready-made message to $who via Zalo, Messenger or SMS.';
  }

  @override
  String get shareButton => 'Share code with recipient';

  @override
  String get shareSms => 'Send SMS';

  @override
  String get shareCopyMessage => 'Copy message';

  @override
  String shareMsgLocker(Object where) {
    return 'You have a parcel waiting at locker $where.';
  }

  @override
  String shareMsgDrone(Object where) {
    return 'You have a drone-delivered parcel waiting at locker $where.';
  }

  @override
  String shareMsgBox(Object number) {
    return 'Compartment $number.';
  }

  @override
  String shareMsgCode(Object code) {
    return 'Pickup code: $code.';
  }

  @override
  String shareMsgDeadline(Object deadline) {
    return 'Pick up by: $deadline.';
  }

  @override
  String get shareMsgHowTo =>
      'Enter the code on the locker screen (kiosk) to open the compartment.';

  @override
  String get timelineTitle => 'Status history';

  @override
  String get timelineLoadFailed => 'Couldn\'t load the status history.';

  @override
  String get timelineEmpty => 'No status changes yet.';

  @override
  String timelineFrom(Object status) {
    return 'From $status';
  }

  @override
  String get pickerNoLockers => 'No lockers available';

  @override
  String get pickerTapToChange => 'Tap to choose another locker';

  @override
  String pickerUnavailable(Object reason) {
    return 'Temporarily unavailable: $reason';
  }

  @override
  String payTransferAmount(Object amount) {
    return 'Bank transfer · $amount';
  }

  @override
  String get payScanAnyBank =>
      'Scan the code with any banking app or open your banking app directly.';

  @override
  String get svcRentSubtitle => 'Rent by the hour, reusable PIN';

  @override
  String get svcSendSubtitle =>
      'Drop off the parcel, send the PIN to the recipient';

  @override
  String get qrEnterLockerCode => 'Please enter the locker code.';

  @override
  String get qrThisLocker => 'this locker';

  @override
  String qrLockerCodeMismatch(Object locker) {
    return 'The locker code doesn\'t match $locker.';
  }

  @override
  String get qrEnterLockerCodeTitle => 'Enter locker code';

  @override
  String get qrLockerCodeHint => 'Code printed on the locker';

  @override
  String qrCodeMismatch(Object locker) {
    return 'The QR code doesn\'t match $locker.\nPlease scan the QR code on the locker.';
  }

  @override
  String get qrLockerBoxGeneric => 'compartment';

  @override
  String qrScanToOpen(Object box) {
    return 'Scan to open $box';
  }

  @override
  String qrLockerCodeValue(Object code) {
    return 'Locker code: $code';
  }

  @override
  String get qrPointCamera =>
      'Point the camera at the QR sticker on the locker to verify you\'re standing there.';

  @override
  String get qrCantScan => 'Can\'t scan? Enter the locker code';

  @override
  String secondsValue(Object seconds) {
    return '${seconds}s';
  }

  @override
  String durDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String durDaysHoursLong(Object days, Object hours) {
    return '${days}d ${hours}h';
  }

  @override
  String durHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String durHoursMinutesLong(Object hours, Object minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String durMinutesSeconds(Object minutes, Object seconds) {
    return '${minutes}m ${seconds}s';
  }

  @override
  String get incStReported => 'Reported';

  @override
  String get incStEvidencePending => 'Collecting evidence';

  @override
  String get incStInvestigating => 'Investigating';

  @override
  String get incStRecoveryInProgress => 'Recovering the parcel';

  @override
  String get incStAwaitingAdmin => 'Awaiting admin review';

  @override
  String get incStResolutionProposed => 'Resolution proposed';

  @override
  String get incStAwaitingCustomer => 'Awaiting your response';

  @override
  String get incStResolutionInProgress => 'Resolution in progress';

  @override
  String get incStDisputed => 'Under review at your request';

  @override
  String get incStResolved => 'Resolved';

  @override
  String get incStClosed => 'Closed';

  @override
  String get incStManual => 'Staff handling it directly';

  @override
  String get recStOpen => 'Newly opened';

  @override
  String get recStAwaitingAssignment => 'Awaiting recovery assignment';

  @override
  String get recStOffered => 'Nearby technicians notified — awaiting claim';

  @override
  String get recStAssigned => 'Assigned';

  @override
  String get recStAccepted => 'Accepted by staff';

  @override
  String get recStSearching => 'Searching for the parcel';

  @override
  String get recStFound => 'Parcel found';

  @override
  String get recStNotFound => 'Parcel not found yet';

  @override
  String get recStRecovered => 'Parcel recovered';

  @override
  String get recStSubmitted => 'Recovery result reported';

  @override
  String get recStVerified => 'Result verified';

  @override
  String get recStClosed => 'Parcel handed over to the warehouse';

  @override
  String get recStCancelled => 'Cancelled';

  @override
  String get parStInTransit => 'In transit';

  @override
  String get parStDropReported => 'Drop reported';

  @override
  String get parStRecoveryPending => 'Awaiting recovery';

  @override
  String get parStFound => 'Found';

  @override
  String get parStRecovered => 'Recovered';

  @override
  String get parStDamaged => 'Damaged';

  @override
  String get parStLost => 'Lost';

  @override
  String get parStReturnedToHub => 'Back at the Lock.R warehouse';

  @override
  String get parStRedeliveryPending => 'Awaiting redelivery';

  @override
  String get parStRedelivered => 'Redelivered';

  @override
  String get parStCompensated => 'Compensated';

  @override
  String get incEvReported => 'Parcel drop from drone recorded';

  @override
  String get incEvStallDetected =>
      'System detected the drone stopped abnormally';

  @override
  String get incEvRecoveryOffered => 'Job offered to nearby technicians';

  @override
  String get incEvRecoveryNoCandidates =>
      'No technician within the radius — awaiting admin assignment';

  @override
  String get incEvRecoveryClaimed => 'Technician claimed the job';

  @override
  String get incEvRecoveryAssigned => 'Recovery staff assigned';

  @override
  String get incEvRecoveryAccept => 'Staff accepted the recovery';

  @override
  String get incEvRecoverySearching => 'Staff started searching';

  @override
  String get incEvReturnFlightConfirmed => 'Drone returned to station';

  @override
  String get incEvRecoverySubmitted => 'Recovery result reported';

  @override
  String get incEvRecoveryVerified => 'Recovery result verified';

  @override
  String get incEvStationDispatched =>
      'Parcel routed to a flight station for redelivery';

  @override
  String get incEvStationUnavailable =>
      'Arranging a station to receive the parcel';

  @override
  String get incEvReturnedToHub => 'Parcel arrived at the Lock.R warehouse';

  @override
  String get incEvResolutionProposed => 'Lock.R proposed a resolution';

  @override
  String get incEvCustomerAccept => 'You accepted the resolution';

  @override
  String get incEvCustomerReview => 'You requested a review';

  @override
  String get incEvReturnFlightUpdated => 'Return flight update';

  @override
  String get incEvRedeliveryRequested => 'Redelivery order created';

  @override
  String get incEvRedeliveryUnavailable =>
      'Couldn\'t create a redelivery order — staff will contact you';

  @override
  String get incEvRedeliveryCompleted => 'Redelivered successfully';

  @override
  String get incEvCompensationSubmitted => 'Compensation payout requested';

  @override
  String get incEvCompensationPaid => 'Compensation paid';

  @override
  String get incEvCompensationFailed => 'Compensation payout failed';

  @override
  String get incEvResolved => 'Incident resolved';

  @override
  String get resFreeRedelivery => 'Free redelivery';

  @override
  String get resRedeliveryPartial => 'Redelivery with partial compensation';

  @override
  String get resCompensationOnly => 'Compensation';

  @override
  String get resManual => 'Separate agreement';

  @override
  String get condIntact => 'intact';

  @override
  String get condMinor => 'minor damage';

  @override
  String get condMajor => 'major damage';

  @override
  String get condUnusable => 'unusable';

  @override
  String get propAwaiting => 'Awaiting your response';

  @override
  String get propAccepted => 'You accepted';

  @override
  String get propDisputed => 'Review requested';

  @override
  String get propSuperseded => 'Replaced by a new proposal';

  @override
  String get incEvRecoveryUpdate => 'Recovery update';

  @override
  String get incEvCompensationUpdate => 'Compensation update';

  @override
  String get incEvRedeliveryUpdate => 'Redelivery update';

  @override
  String get msNotInit => 'Not started';

  @override
  String get msAwaitingLoading => 'Awaiting loading';

  @override
  String get msReadyToLaunch => 'Ready to launch';

  @override
  String get msLaunching => 'Launching';

  @override
  String get msDeparted => 'Departed';

  @override
  String get msEnRoute => 'In flight';

  @override
  String get msApproaching => 'Approaching the receiving locker';

  @override
  String get msArrived => 'Arrived at the receiving locker';

  @override
  String get msDeposited => 'Parcel deposited';

  @override
  String get msFailed => 'Flight failed';

  @override
  String get msDropReported => 'Stopped due to a parcel drop';

  @override
  String get dosAwaitingDispatch => 'Drone delivery in progress';

  @override
  String get dosStoring => 'In the receiving locker';

  @override
  String get dosExpired => 'Pickup overdue';

  @override
  String get cancelWeather => 'Bad weather';

  @override
  String get cancelDroneFault => 'Drone fault';

  @override
  String get cancelPadNotReady => 'Landing pad not ready';

  @override
  String get cancelOperational => 'Operational reason';

  @override
  String get cancelOther => 'Other reason';

  @override
  String cancelReasonCode(Object code) {
    return 'Reason #$code';
  }

  @override
  String get modeDemo => 'Simulation (DEMO)';

  @override
  String get modeStandard => 'Real drone';

  @override
  String get stgTitleAwaitingTech =>
      'Waiting for a technician to accept the pickup';

  @override
  String get stgTitleTechOnWay => 'Technician on the way to collect';

  @override
  String get stgTitlePickedUp => 'Collected, heading to the drone';

  @override
  String get stgTitleLoading => 'Loading onto the drone';

  @override
  String get stgTitleLaunching => 'Drone launching';

  @override
  String get stgTitleDeparted => 'Drone departed';

  @override
  String get stgTitleEnRoute => 'Drone on the way';

  @override
  String get stgTitleApproaching => 'Drone approaching';

  @override
  String get stgTitleArrived => 'Drone arrived at the locker';

  @override
  String get stgTitleReady => 'Ready for pickup';

  @override
  String get stgTitleDelayed => 'Order delayed';

  @override
  String get stgTitleFailed => 'Delivery not completed';

  @override
  String get stgTitleDrop => 'Parcel dropped';

  @override
  String get stgTitleCancelled => 'Drone order cancelled';

  @override
  String get stgTitleReceived => 'Received';

  @override
  String get stgTitleExpired => 'Pickup overdue';

  @override
  String get stgTitleUpdate => 'Order update';

  @override
  String get stgDescAwaitingTech =>
      'After payment, the system finds the nearest available drone technician';

  @override
  String get stgDescTechOnWay =>
      'The technician is heading to the pickup point; have the parcel and pickup code ready';

  @override
  String get stgDescPickedUp =>
      'The parcel is being taken to the drone for direct loading, not into a locker compartment';

  @override
  String get stgDescLoading =>
      'A drone is assigned; the technician is weighing and loading the parcel';

  @override
  String get stgDescLaunching =>
      'The flight team is running the launch procedure';

  @override
  String get stgDescDeparted =>
      'The drone has taken off from the source station';

  @override
  String get stgDescEnRoute => 'The drone is flying to the receiving locker';

  @override
  String stgDescEnRouteEta(Object eta) {
    return 'The drone is expected to arrive in $eta';
  }

  @override
  String get stgDescApproaching =>
      'The drone is approaching your receiving locker';

  @override
  String get stgDescArrived =>
      'The drone has arrived and is depositing the parcel';

  @override
  String get stgDescReady =>
      'The parcel is in the receiving locker; use the order\'s PIN/QR to open the compartment';

  @override
  String get stgTitleReadySender => 'Parcel in the receiving locker';

  @override
  String get stgDescApproachingSender =>
      'The drone is approaching the receiving locker';

  @override
  String get stgDescReadySender =>
      'The parcel is in the receiving locker. The pickup code has been sent to the recipient.';

  @override
  String get stgDescDelayed => 'The order is running behind schedule';

  @override
  String stgDescDelayedEta(Object eta) {
    return 'The order is delayed, now expected in $eta';
  }

  @override
  String get stgDescFailed => 'The delivery wasn\'t completed';

  @override
  String get stgDescDrop =>
      'The parcel was reported dropped from the drone during flight. See the recovery progress and resolution in the order\'s incident card.';

  @override
  String get stgDescCancelled => 'The order stopped before the drone took off';

  @override
  String get stgDescReceived =>
      'The recipient has taken the parcel from the locker';

  @override
  String get stgDescExpired =>
      'Not collected in time — the items go to the counter to be collected there';

  @override
  String get stgDescUpdate => 'Your order has a new update';

  @override
  String get droneNoWeatherData => 'No weather data yet.';

  @override
  String get failWeather =>
      'Flights paused due to weather or an operations order';

  @override
  String get failWeatherUnsafe => 'Unsafe weather on the flight route';

  @override
  String get failStationSuspended => 'The flight station is suspended';

  @override
  String get failDroneFault => 'Drone fault';

  @override
  String get failNoDrone => 'No drone available at the sending locker';

  @override
  String get failSourceLocker => 'Sending locker fault';

  @override
  String get failDestinationLocker => 'Receiving locker fault';

  @override
  String get failLandingPad => 'Drone landing pad not ready';

  @override
  String get failNoTechnician => 'No technician accepted the pickup';

  @override
  String get failLaunchOverdue => 'Drone launch overdue after pickup';

  @override
  String get failCustomerAbsent =>
      'Couldn\'t meet the sender at the pickup point';

  @override
  String get failParcelRejected => 'The parcel didn\'t match its declaration';

  @override
  String get failAddressNotFound => 'Pickup address not found';

  @override
  String get failFlightIncident => 'In-flight incident';

  @override
  String get failShortCustomerAbsent => 'Sender not met';

  @override
  String get failShortParcelRejected => 'Parcel didn\'t match';

  @override
  String get failShortAddressNotFound => 'Address not found';

  @override
  String get failShortNoDrone => 'No drone available';

  @override
  String get failShortSourceLocker => 'Sending locker fault';

  @override
  String get failShortDestinationLocker => 'Receiving locker fault';

  @override
  String get failShortFlightIncident => 'In-flight incident';

  @override
  String get catDocument => 'Documents';

  @override
  String get catFood => 'Food';

  @override
  String get catClothing => 'Clothing';

  @override
  String get catElectronics => 'Electronics';

  @override
  String get catCosmetics => 'Cosmetics';

  @override
  String get heldSourceBox => 'Still in the sending compartment';

  @override
  String get heldFlightTeam => 'Held by the flight team';

  @override
  String get blockDisconnected => 'disconnected';

  @override
  String get blockMaintenance => 'under maintenance';

  @override
  String get blockSuspended => 'suspended';

  @override
  String get blockNoTechnician => 'no assigned technician — not taking orders';

  @override
  String get blockNoPad => 'no drone landing pad';

  @override
  String get blockPadMaintenance => 'landing pad under maintenance';

  @override
  String get blockPadFault => 'landing pad fault';

  @override
  String get droneErrOwnerOnly =>
      'Only the person who placed the order can do this.';

  @override
  String get droneErrNotYourIncident =>
      'This incident doesn\'t belong to your order.';

  @override
  String get droneErrNoReview =>
      'The order\'s policy doesn\'t allow requesting a review of the resolution.';

  @override
  String get droneErrAlreadyResponded =>
      'This proposal has already been answered. Please reload.';

  @override
  String get droneErrNoProposal =>
      'There\'s no proposal waiting for your response.';

  @override
  String get droneErrInvalidChoice => 'Invalid choice.';

  @override
  String get droneErrRecipientLookup =>
      'Couldn\'t look up the recipient. Please try again later.';

  @override
  String get droneNoPermission =>
      'You don\'t have permission to view this drone order. Only the sender and recipient can track it.';

  @override
  String get droneStatusLoadFailedRetrying =>
      'Couldn\'t load the delivery status. Retrying...';

  @override
  String get dronePickupCodeNotSupported =>
      'The server doesn\'t support looking up the pickup code in the app yet. Use the PIN sent by notification, email or SMS.';

  @override
  String get droneTrackingDisabled =>
      'Drone delivery tracking is temporarily disabled.';

  @override
  String get droneStatusLoadFailed => 'Couldn\'t load the delivery status.';

  @override
  String get ddTlPayment => 'Payment';

  @override
  String get ddTlParcelDropped => 'Parcel placed in sending compartment';

  @override
  String get ddTlHomePickup => 'Pickup at the sender\'s home';

  @override
  String get ddTlLoaded => 'Loaded onto the drone';

  @override
  String get ddTlReady => 'Ready to launch';

  @override
  String get ddTlCodeSent => 'Code sent to the recipient';

  @override
  String get ddTlPickupDeadline => 'Pickup deadline';

  @override
  String get ddTlReceived => 'Recipient picked up';

  @override
  String get ddProgress => 'Delivery progress';

  @override
  String get ddClosedTitle => 'Drone order closed';

  @override
  String get ddClosedBody =>
      'The flight wasn\'t completed, so this order is closed; see the resolution in the order\'s incident section.';

  @override
  String get ddAwaitingPaymentTitle => 'Awaiting payment';

  @override
  String get ddAwaitingPaymentBody =>
      'Once paid, the system will find a drone technician to collect the parcel';

  @override
  String get ddAwaitingTeamTitle => 'Awaiting the flight team';

  @override
  String get ddAwaitingTeamBody =>
      'The parcel is ready at the Lock.R station, waiting for a drone technician to load and launch it';

  @override
  String get ddReadyBody =>
      'The parcel is loaded and sealed on the drone, waiting for the flight team to launch';

  @override
  String ddAboutMinutesLeft(Object minutes) {
    return 'About $minutes min left';
  }

  @override
  String ddSince(Object time) {
    return 'Since $time';
  }

  @override
  String ddOverdueAt(Object deadline, Object policy) {
    return 'The pickup deadline passed at $deadline. $policy';
  }

  @override
  String ddPickupDeadline(Object deadline, Object hours) {
    return 'Recipient pickup deadline: $deadline (stored for $hours hours).';
  }

  @override
  String get ddFlightIncompleteClosed =>
      'The flight wasn\'t completed, so this order is closed. See the resolution (redelivery or compensation) in the order\'s incident section.';

  @override
  String get ddUnpaidSearch =>
      'The order is unpaid. Once paid, the system will start looking for a drone technician to collect it.';

  @override
  String ddAt(Object time) {
    return 'At: $time';
  }

  @override
  String ddReason(Object reason) {
    return 'Reason: $reason';
  }

  @override
  String ddNoteValue(Object note) {
    return 'Note: $note';
  }

  @override
  String ddTicket(Object id) {
    return 'Incident ticket: #$id';
  }

  @override
  String get ddParcelWithSender =>
      'The parcel hasn\'t been collected and is still with the sender.';

  @override
  String get ddRefundRecorded =>
      'The refund request has been recorded. An admin will transfer it to the orderer\'s bank account.';

  @override
  String get ddRefundDone => 'The refund has been transferred to the orderer.';

  @override
  String get ddRefundByIncident =>
      'The amount paid is handled under the incident resolution: free redelivery or compensation transferred to the linked bank account.';

  @override
  String get ddRefundNotRecorded =>
      'No refund request was recorded — please contact support.';

  @override
  String ddWeightOver(Object actual, Object expected) {
    return 'The parcel actually weighs $actual, more than the declared $expected.';
  }

  @override
  String ddSurchargeOperator(Object amount) {
    return 'Waiting for the customer to pay an extra $amount before launching.';
  }

  @override
  String ddSurchargeReceiver(Object amount) {
    return 'Waiting for the sender to pay an extra $amount for the drone to take off.';
  }

  @override
  String ddSurchargeSender(Object amount) {
    return 'You need to pay an extra $amount for the drone to take off. If you don\'t agree, you can cancel: what you paid will be refunded and the flight team will return the parcel.';
  }

  @override
  String get ddUnpaidOperator =>
      'The customer hasn\'t paid. It can only be accepted once paid.';

  @override
  String get ddUnpaidReceiver =>
      'The sender hasn\'t paid yet. The flight team will accept it once the sender pays.';

  @override
  String get ddUnpaidSender =>
      'The order is unpaid. The flight team will only accept it after you pay.';

  @override
  String get ddPaySurcharge => 'Pay the difference';

  @override
  String get ddPayNow => 'Pay now';

  @override
  String get ddDeclineSurcharge => 'Decline · cancel and get a refund';

  @override
  String ddIncidentLabel(Object label) {
    return 'The order has an incident: $label';
  }

  @override
  String ddFromTime(Object time) {
    return 'Since: $time';
  }

  @override
  String ddAutoCloseOperator(Object time) {
    return 'If not fixed before $time, the order automatically ends as \"delivery not completed\" and the customer is refunded.';
  }

  @override
  String ddAutoCloseCustomer(Object time) {
    return 'If it isn\'t fixed before $time, the order will end and you\'ll be refunded.';
  }

  @override
  String get ddChangePlan =>
      'Change the plan or confirm the delivery as not completed.';

  @override
  String get ddTeamHandling => 'The flight team is handling it.';

  @override
  String ddPickedUp(Object at) {
    return 'Collected$at';
  }

  @override
  String ddPickedUpAt(Object time) {
    return ' at $time';
  }

  @override
  String get ddTechnician => 'Technician';

  @override
  String get ddYouHeadingToPickup => 'You\'re on your way to collect';

  @override
  String ddTechHeadingToPickup(Object who) {
    return '$who is on the way to collect';
  }

  @override
  String get ddYouAreInvited => 'You\'ve been invited to collect';

  @override
  String get ddSearchingTech => 'Looking for the nearest drone technician';

  @override
  String get ddAwaitingDispatchPickup => 'Awaiting pickup dispatch';

  @override
  String get ddTechAfterPayment =>
      'A technician will collect the parcel after the order is paid';

  @override
  String get ddHomePickup => 'Home pickup';

  @override
  String get ddPickupCode => 'Pickup code';

  @override
  String get ddPickupCodeHint =>
      'Read this code to the technician when handing over the parcel. Don\'t share it with anyone else.';

  @override
  String get ddPickupPoint => 'Pickup point';

  @override
  String get ddDirections => 'Instructions';

  @override
  String get ddTechPhone => 'Technician phone';

  @override
  String get ddDistanceAtAccept => 'Distance when accepted';

  @override
  String get ddPickupToSource => 'Pickup point → sending locker';

  @override
  String get ddPickupNote => 'Pickup note';

  @override
  String get ddPickupPhoto => 'Parcel photo at pickup';

  @override
  String ddPhotoTakenAt(Object time) {
    return 'Taken at $time';
  }

  @override
  String get ddDroneBoxAtSource =>
      'the drone compartment at the sending locker';

  @override
  String ddDroneBoxNumberAtSource(Object box) {
    return 'drone compartment $box at the sending locker';
  }

  @override
  String ddSenderNotDroppedOperator(Object where) {
    return 'The sender hasn\'t confirmed placing the parcel in $where. It can only be accepted once the parcel is inside.';
  }

  @override
  String ddWaitingSenderDrop(Object where) {
    return 'Waiting for the sender to place the parcel in $where.';
  }

  @override
  String ddDropThenConfirm(Object where) {
    return 'Place the parcel in $where and confirm below. The flight team only accepts the order after you confirm.';
  }

  @override
  String get ddIDropped => 'I\'ve placed the parcel';

  @override
  String ddParcelReturnedAt(Object time) {
    return 'The parcel was returned to the sender at $time.';
  }

  @override
  String get ddParcelInBoxOperator =>
      'The parcel is still in the sending compartment. Take it out, return it to the sender, then confirm.';

  @override
  String get ddParcelWithTeamOperator =>
      'The flight team is holding the parcel. Return it to the sender, then confirm.';

  @override
  String get ddParcelInBoxCustomer =>
      'Your parcel is still in the sending compartment. The flight team will contact you to return it.';

  @override
  String ddParcelHeldByTech(Object where) {
    return 'The technician is holding the parcel and will bring it back$where.';
  }

  @override
  String get ddToSender => ' to the sender';

  @override
  String ddAtAddress(Object address) {
    return ' at $address';
  }

  @override
  String get ddCancelOrder => 'Cancel order';

  @override
  String get ddCancelAllowed =>
      'You can cancel the order until the flight team accepts it.';

  @override
  String get ddRoute => 'Delivery route';

  @override
  String get ddSystemPickedStation =>
      'Flight locker chosen by the system (the technician loads the parcel directly onto the drone)';

  @override
  String ddLegacyBox(Object box) {
    return 'Older order: the parcel was placed in compartment $box';
  }

  @override
  String ddSentAt(Object time) {
    return 'Sent at: $time';
  }

  @override
  String get ddNotSentYet => 'Not sent yet';

  @override
  String get ddDirectionsToDrone =>
      'Directions to the drone at the flight locker';

  @override
  String get ddReceiverLockerOperator =>
      'Receiving locker chosen by the customer (recipient picks up)';

  @override
  String get ddReceiverLockerCustomer =>
      'Receiving locker you chose (recipient picks up)';

  @override
  String ddReceiveBox(Object box) {
    return 'Receiving compartment $box';
  }

  @override
  String ddDepositedAt(Object time) {
    return 'In the locker at: $time';
  }

  @override
  String get ddNotArrived => 'Not yet';

  @override
  String ddCodeSentAt(Object time) {
    return 'Code sent to the recipient at: $time';
  }

  @override
  String ddReceivedAt(Object time) {
    return 'Recipient picked up at: $time';
  }

  @override
  String get ddNotReceived => 'Not picked up';

  @override
  String get ddDirectionsToReceiver => 'Directions to the receiving locker';

  @override
  String get ddLockerNoAddress =>
      'This locker has no address or coordinates for directions.';

  @override
  String get ddOrderInfo => 'Order information';

  @override
  String get ddOrderCode => 'Order code';

  @override
  String get ddOrderStatus => 'Order status';

  @override
  String get ddPausedDrop => 'Paused due to a parcel drop';

  @override
  String get ddDroneFee => 'Drone delivery fee';

  @override
  String get ddWeightSurcharge => 'Of which weight surcharge';

  @override
  String ddDiscountCodeValue(Object code) {
    return 'Discount code $code';
  }

  @override
  String ddUsePoints(Object points) {
    return 'Used $points points';
  }

  @override
  String get ddAmountPaid => 'Amount paid';

  @override
  String get ddMethod => 'Method';

  @override
  String get ddPaymentRef => 'Payment reference';

  @override
  String get ddBoxAtLocker => 'Receiving compartment';

  @override
  String get ddDeclaredWeight => 'Declared weight';

  @override
  String get ddParcelSize => 'Parcel dimensions';

  @override
  String get ddCaution => 'Caution';

  @override
  String get ddDroppedAtLabel => 'Placed in sending compartment at';

  @override
  String get ddTechReceivedAt => 'Technician collected at';

  @override
  String get ddParcelDescription => 'Parcel description';

  @override
  String get ddNoDescription => 'No description';

  @override
  String get ddFlightMode => 'Flight mode';

  @override
  String get ddPeople => 'People involved';

  @override
  String get ddDroneTech => 'Drone technician';

  @override
  String get ddNoTechYet => 'Not accepted yet';

  @override
  String get ddTechAccepted => 'Accepted';

  @override
  String get ddLoader => 'Loaded by';

  @override
  String get ddNotLoaded => 'Not loaded';

  @override
  String get ddLoaded => 'Loaded';

  @override
  String get ddNotChecked => 'Not checked';

  @override
  String get ddPass => 'Passed';

  @override
  String get ddFail => 'Failed';

  @override
  String get ddMissionRecord => 'Flight mission & loading record';

  @override
  String get ddMissionCode => 'Mission ID';

  @override
  String get ddNotAssigned => 'Not assigned';

  @override
  String get ddMissionStatus => 'Mission status';

  @override
  String get ddDronePosition => 'Current drone position';

  @override
  String get ddNoData => 'No data yet';

  @override
  String get ddActualWeight => 'Actual weight';

  @override
  String get ddSealCode => 'Seal code';

  @override
  String get ddNotSealed => 'Not sealed';

  @override
  String get ddParcelMatched => 'Correct parcel, correct order';

  @override
  String get ddPayloadSecured => 'Parcel secured';

  @override
  String get ddCompartmentLocked => 'Cargo bay locked';

  @override
  String get ddLoadingNote => 'Loading note';

  @override
  String get ddEvLoaded => 'Loaded onto the drone';

  @override
  String get ddEvCodeSent => 'Pickup code sent to the recipient';

  @override
  String get ddEvCreated => 'Drone order created';

  @override
  String get ddJourneyLog => 'Journey log · newest first';

  @override
  String get ddNoJourney => 'No journey events yet.';

  @override
  String get ddSystem => 'System';

  @override
  String get ddLockrStaff => 'Lock.R staff';

  @override
  String get ddNewest => 'Latest';

  @override
  String dbBoxTaken(Object box) {
    return '$box was just taken by someone else. Please choose another drone compartment.';
  }

  @override
  String get dbYourBox => 'The compartment you chose';

  @override
  String get dbCheckingBoxes => 'Checking drone compartments…';

  @override
  String get dbNoFreeBoxes => 'No free drone compartments';

  @override
  String get dbChooseBox =>
      'Choose the compartment the recipient will pick up from';

  @override
  String dbDistancePrefix(Object distance) {
    return '$distance away · ';
  }

  @override
  String get dbNoPad => 'No drone landing pad';

  @override
  String get dbNoCoordinates => 'Locker has no coordinates';

  @override
  String get dbCheckingBoxesShort => 'Checking drone compartments';

  @override
  String get dbOutOfBoxes => 'No free drone compartments';

  @override
  String dbFreeBoxes(Object count) {
    return '$count free drone compartments';
  }

  @override
  String dbEnterName(Object who) {
    return 'Enter the $who\'s name';
  }

  @override
  String dbInvalidPhone(Object who) {
    return 'The $who\'s phone number is invalid';
  }

  @override
  String dbInvalidEmail(Object who) {
    return 'The $who\'s email is invalid';
  }

  @override
  String get dbChoosePickup => 'Choose the pickup point';

  @override
  String get dbWhoSender => 'sender';

  @override
  String get dbWhoReceiver => 'recipient';

  @override
  String get dbChooseReceiverLocker => 'Choose the receiving locker';

  @override
  String get dbCheckingReceiverBoxes =>
      'Checking free drone compartments at the receiving locker, please wait a moment';

  @override
  String get dbReceiverFull =>
      'This receiving locker has no free drone compartments, please choose another';

  @override
  String get dbChooseReceiverBox =>
      'Choose a free drone compartment at the receiving locker';

  @override
  String get dbChooseCategory => 'Choose the parcel type';

  @override
  String get dbSizeAllOrNone =>
      'Enter the parcel\'s length, width and height (cm), or leave all three empty';

  @override
  String dbTooLarge(Object l, Object w, Object h) {
    return 'The parcel doesn\'t fit the drone bay (max $l × $w × $h cm)';
  }

  @override
  String dbMaxValue(Object amount) {
    return 'Drones only carry parcels worth up to $amount';
  }

  @override
  String get dbConfirmNoProhibited =>
      'You must confirm the parcel contains no items prohibited from flight';

  @override
  String get dbPaidByVoucher =>
      'The order was covered by your offer. The flight team will accept your order.';

  @override
  String dbCreatedNotPaid(Object error) {
    return 'The drone order was created but payment failed: $error';
  }

  @override
  String get dbTitle => 'Send by drone';

  @override
  String get dbSubtitle => 'Choose pickup, receiving locker & parcel';

  @override
  String get dbIntro =>
      'The nearest drone technician collects your parcel, loads it onto the drone and flies it to the compartment you chose. The recipient opens it with a code sent by email.';

  @override
  String get dbSuspended =>
      'Drone delivery is temporarily suspended (weather or an operational incident). Please try again later.';

  @override
  String get dbPickupAt => 'Pick up at';

  @override
  String get dbTechInstructions => 'Instructions for the technician (optional)';

  @override
  String get dbTechInstructionsHint => 'Floor, gate, when you\'re home…';

  @override
  String get dbSenderName => 'Sender\'s full name *';

  @override
  String get dbSenderPhone => 'Sender\'s phone number *';

  @override
  String get dbSenderEmail => 'Sender\'s email *';

  @override
  String get dbReceiverName => 'Recipient\'s full name *';

  @override
  String get dbReceiverPhone => 'Recipient\'s phone number *';

  @override
  String get dbReceiverEmail => 'Recipient\'s email *';

  @override
  String get dbEmailInfo =>
      'When the drone launches, both sender and recipient get an email. When the parcel reaches the locker, the opening code is emailed to the recipient.';

  @override
  String get dbReceiverLockerField => 'Receiving locker *';

  @override
  String get dbLoadingLockers => 'Loading receiving lockers...';

  @override
  String get dbNoLockersInSystem => 'No lockers in the system yet';

  @override
  String get dbReceiverBoxField => 'Receiving drone compartment *';

  @override
  String dbFreeReceiverBoxes(Object count) {
    return 'Free drone compartments: $count';
  }

  @override
  String get dbChecking => 'checking…';

  @override
  String dbLockerCantReceive(Object reason) {
    return 'This locker can\'t receive drones: $reason';
  }

  @override
  String dbWeightField(Object max) {
    return 'Weight * (max $max per order)';
  }

  @override
  String dbWeightHint(Object tolerance) {
    return 'Choose a level equal to or above the real weight. The technician re-weighs it when loading: if it\'s more than $tolerance g over, you pay the difference before the drone flies; lighter parcels aren\'t refunded.';
  }

  @override
  String get dbCategoryField => 'Parcel type *';

  @override
  String get dbDescriptionField => 'Item description (optional)';

  @override
  String get dbLength => 'Length';

  @override
  String get dbWidth => 'Width';

  @override
  String dbSizeHint(Object size) {
    return 'Dimensions are optional. The drone bay fits up to $size cm.';
  }

  @override
  String get dbDeclaredValueField => 'Declared value (optional)';

  @override
  String dbDeclaredValueHint(Object amount) {
    return 'Used for compensation if the parcel is damaged or lost. Up to $amount.';
  }

  @override
  String get dbRouteAndFee => 'Route and fee';

  @override
  String dbAutoCancel(Object minutes) {
    return 'Unpaid orders are cancelled automatically after $minutes minutes.';
  }

  @override
  String get dbNoProhibitedCheckbox =>
      'I confirm the parcel contains no items prohibited from flight: loose batteries, liquids, flammable or explosive materials, or items banned by law. *';

  @override
  String get dbCreateAndPay => 'Create order and pay';

  @override
  String get dbCreateFree => 'Create order (fee fully covered by offer)';

  @override
  String dbLockerCodeOnly(Object locker) {
    return 'Locker-specific codes only work when the drone takes off from $locker.';
  }

  @override
  String get dbPickupHint =>
      'Use your current location, type an address or pin it on the map';

  @override
  String dbLatLngTap(Object lat, Object lng) {
    return 'Latitude $lat · longitude $lng · tap to change';
  }

  @override
  String get dbQuoteHint =>
      'Choose the pickup point and receiving locker to see the sending locker, distance and fee.';

  @override
  String get dbCalculatingRoute => 'Calculating route…';

  @override
  String dbSystemStation(Object locker) {
    return 'Flight locker chosen by the system: $locker';
  }

  @override
  String dbRouteSummary(Object pickup, Object route) {
    return 'The technician carries the parcel $pickup to the drone at the flight locker for direct loading · the drone flies $route to the receiving compartment';
  }

  @override
  String dbFeeValue(Object amount) {
    return 'Drone delivery fee: $amount';
  }

  @override
  String dbWind(Object speed) {
    return 'wind $speed km/h';
  }

  @override
  String dbGust(Object speed) {
    return 'gusts $speed km/h';
  }

  @override
  String dbRain(Object mm) {
    return 'rain $mm mm';
  }

  @override
  String dbUpdatedAt(Object time) {
    return 'Updated $time';
  }

  @override
  String dbSource(Object source) {
    return 'source $source';
  }

  @override
  String get dbWeatherOk => 'Route weather: Suitable';

  @override
  String get dbWeatherUnknown => 'Weather not confirmed';

  @override
  String get dbWeatherSuspended => 'Route weather: Flights paused';

  @override
  String get dbWeatherRefresh => 'Refresh weather';

  @override
  String dbWeatherWindow(Object minutes, Object locker) {
    return 'Forecast for the next $minutes minutes (expected delivery time) from pickup → $locker → receiving locker';
  }

  @override
  String dbWeatherOnlyWhenSafe(Object message) {
    return '$message Orders can only be placed when the weather is suitable for flying.';
  }

  @override
  String get dtTitle => 'Drone delivery tracking';

  @override
  String get dtCheckConnection => 'Please check your connection and try again.';

  @override
  String get dtConfirmDroppedTitle => 'Confirm parcel placed';

  @override
  String dtConfirmDroppedBody(Object where) {
    return 'Have you placed the parcel in $where and closed the door? The flight team will load it after you confirm.';
  }

  @override
  String get dtDropped => 'Placed';

  @override
  String get dtDroppedDone =>
      'Recorded. The flight team will accept your order.';

  @override
  String get dtCancelSurchargeTitle =>
      'Cancel because you decline the surcharge';

  @override
  String dtCancelSurchargeBody(Object code) {
    return 'Order $code will be cancelled. A refund request is recorded for what you paid and the flight team will contact you to return the parcel. This can\'t be undone.';
  }

  @override
  String get dtCancelledReturn =>
      'Order cancelled. The flight team will return the parcel to you.';

  @override
  String get dtMapSimulated => 'Track on map (simulated)';

  @override
  String get dtMap => 'Track on map';

  @override
  String get dtInLockerShare =>
      'The parcel is in the receiving locker. Open \"View order details\" to share the opening code with the recipient.';

  @override
  String get dtInLockerPickup =>
      'The parcel is in the receiving locker. Open the PIN to pick it up at the locker.';

  @override
  String get dtViewDetail => 'View order details';

  @override
  String get dtPickup => 'Pick up';

  @override
  String get dtOffline =>
      'Disconnected · retrying; the information below is from the last update';

  @override
  String get dtLive => 'Live · status refreshes automatically on changes';

  @override
  String get dtLoadFailed => 'Couldn\'t load the delivery status';

  @override
  String get rmNoCoordinates =>
      'The sending or receiving locker has no coordinates, so the route map can\'t be drawn.';

  @override
  String get rmZoomHint => 'Pinch or tap +/− to zoom; tap ⤢ for full screen.';

  @override
  String rmTotal(Object distance) {
    return 'Distance $distance';
  }

  @override
  String rmRemaining(Object distance) {
    return 'About $distance left';
  }

  @override
  String get rmLiveCoords =>
      'Coordinates update whenever the drone reports its position. Tap the coordinates to see them on the in-app map.';

  @override
  String get rmEstimatedCamera =>
      'The drone position is estimated from the current flight stage. See real flight data (GPS, battery, mode) in the camera panel above.';

  @override
  String rmEstimatedOpenMap(Object mode) {
    return 'The drone position is estimated from the current flight stage. Open \"Track on map\" to see the $mode position.';
  }

  @override
  String get rmSimulated => 'simulated';

  @override
  String get rmLive => 'live';

  @override
  String get rmEstimated =>
      'The drone position is estimated from the current flight stage.';

  @override
  String get rmZoomIn => 'Zoom in';

  @override
  String get rmZoomOut => 'Zoom out';

  @override
  String get rmFitRoute => 'Fit route';

  @override
  String get rmFullscreen => 'Full screen';

  @override
  String get rmRouteMap => 'Route map';

  @override
  String rmDroneSentAt(Object time, Object suffix) {
    return 'Drone reported at $time$suffix';
  }

  @override
  String get rmSimSuffix => ' · simulated';

  @override
  String get rmAtReceiver => 'At the receiving locker';

  @override
  String get rmSimByStage => 'Simulated by flight stage';

  @override
  String get rmTelemetry => 'From drone telemetry';

  @override
  String get rmEstimatedByStage => 'Estimated by flight stage';

  @override
  String get rmAtSourceNotLaunched => 'At the sending locker, not launched yet';

  @override
  String get rmReturning => 'Drone flying back to station';

  @override
  String get rmReturned => 'Drone back at station';

  @override
  String get rmReturnEstimated =>
      'Estimated from return flight time (no position signal yet)';

  @override
  String get rmReturnNote =>
      'The parcel has been dropped off and the drone is flying back to the station. Its position is estimated from flight time until the drone reports coordinates.';

  @override
  String rmParkedAt(Object name) {
    return 'Drone parked at station $name';
  }

  @override
  String rmRemainingToStation(Object distance) {
    return 'About $distance to the station';
  }

  @override
  String get lmReturningSubtitle =>
      'Delivered — the drone is flying back to the station';

  @override
  String get djDroneReturn => 'Drone return to station';

  @override
  String get plServiceOff => 'Location services are off. Please turn on GPS.';

  @override
  String get plDenied => 'Location permission was denied.';

  @override
  String get plDeniedForever =>
      'Location permission was permanently denied. Turn it back on in settings.';

  @override
  String get plNoLocation => 'Couldn\'t get your current location.';

  @override
  String get plNoLocationHint =>
      'Couldn\'t get your current location. Move to an open area or type an address to search.';

  @override
  String get plNoAddressForPoint =>
      'Couldn\'t find the address for this point. Tap Try again or enter it below.';

  @override
  String get plRetryAddress => 'Try again';

  @override
  String get plMin3Chars =>
      'Enter at least 3 characters to search for an address.';

  @override
  String get plNotFound =>
      'Address not found. Try typing more precisely or tap the map to drop a pin.';

  @override
  String get plNoPoint => 'No pickup location chosen on the map.';

  @override
  String get plEnterAddress =>
      'Enter the pickup address (house number, street, ward…).';

  @override
  String get plTitle => 'Choose pickup point';

  @override
  String get plSearchHint => 'Type an address (house number, street, ward…)';

  @override
  String get plClear => 'Clear';

  @override
  String plTapToSeePin(Object lng) {
    return '$lng · tap to see the pin';
  }

  @override
  String get plCurrentLocation => 'Current location';

  @override
  String get plAddressField => 'Pickup address';

  @override
  String get plTapMapToPin => 'Tap the map to pin the pickup point';

  @override
  String plPinInfo(Object lat, Object lng) {
    return 'Latitude $lat · longitude $lng · the pin is used to check the service area; make sure it matches the address before confirming';
  }

  @override
  String get plPickupHere => 'Pick up here';

  @override
  String get psLoadFailed =>
      'Couldn\'t load the pickup code. Please try again.';

  @override
  String get psReceivingLocker => 'Receiving locker';

  @override
  String get psNotInQueue =>
      'This order isn\'t in your incoming list. It may have been picked up, or the pickup code was sent to another phone number.';

  @override
  String get psNotReady =>
      'The pickup code isn\'t ready yet. It will be available once the parcel is in the receiving compartment.';

  @override
  String get psPin => 'Compartment PIN';

  @override
  String get psEnterAtKiosk =>
      'Enter this code on the kiosk screen at the locker to open the compartment.';

  @override
  String get psReceiveBox => 'Receiving compartment';

  @override
  String get psPickupBefore => 'Pick up before';

  @override
  String ocPaidRefund(Object amount) {
    return 'The order is paid: $amount will be refunded by bank transfer after admin approval. Please check your refund bank account in Profile.';
  }

  @override
  String get ocDroneFee => 'the drone delivery fee';

  @override
  String get ocUnpaidNoFee => 'The order is unpaid, so there\'s no fee.';

  @override
  String get ocTitle => 'Cancel the drone delivery?';

  @override
  String ocBody(Object code, Object refund) {
    return 'Order $code will be cancelled and the held receiving compartment released. $refund';
  }

  @override
  String get ocRefundPending =>
      'Order cancelled. The refund request has been recorded and an admin will transfer it to you.';

  @override
  String get ocRefunded =>
      'Order cancelled. The refund has been transferred to you.';

  @override
  String get ocPaidNoRefund =>
      'Order cancelled. No refund request was recorded, please contact support.';

  @override
  String get ocCancelled => 'Order cancelled.';

  @override
  String get ocAlreadyAccepted =>
      'The flight team has accepted it, so the order can no longer be cancelled in the app.';

  @override
  String get ocOwnerOnly =>
      'Only the person who placed the order can cancel it.';

  @override
  String get lmTitleSimulated => 'Drone tracking · simulated';

  @override
  String lmSignalLost(Object time) {
    return 'Signal lost · position at $time';
  }

  @override
  String get lmConnecting => 'Connecting to the drone...';

  @override
  String get lmNoPosition => 'No drone position yet. Retrying...';

  @override
  String get lmOnTheWay => 'On the way to the receiving locker';

  @override
  String get lmAlmostThere => 'Almost there';

  @override
  String get lmEta => 'Expected arrival';

  @override
  String get lmSpeed => 'Speed';

  @override
  String get lmLiveSimulated => 'simulated · live updates';

  @override
  String get lmLiveUpdates => 'live updates';

  @override
  String clCopied(Object coords) {
    return 'Copied coordinates $coords';
  }

  @override
  String clDronePosition(Object note) {
    return 'Drone position · $note';
  }

  @override
  String get clCopyCoords => 'Copy coordinates';

  @override
  String get clPickupPin => 'Pickup point pinned by the sender';

  @override
  String get clTechnician => 'Technician\'s position at the time';

  @override
  String get clSourceLocker => 'At the station/sending locker';

  @override
  String get clDroneGps => 'Drone position (GPS)';

  @override
  String get clDroneSim => 'Drone position (simulated)';

  @override
  String get clEstimatedRoute =>
      'Estimated from the stage (older order, no GPS)';

  @override
  String get clDestination => 'At the receiving locker';

  @override
  String get clAtEvent => 'Position when recorded';

  @override
  String get lpIntro =>
      'Choose the receiving locker (sorted by distance). The system picks the flight locker and a technician collects the parcel from your home.';

  @override
  String lpLoadFailed(Object error) {
    return 'Couldn\'t load lockers: $error';
  }

  @override
  String get lpNoLockers => 'No lockers in the system yet.';

  @override
  String lpDistance(Object distance) {
    return '$distance away';
  }

  @override
  String get lpChecking => 'Checking drone compartments';

  @override
  String lpFreeSlots(Object count) {
    return '$count free drone compartments';
  }

  @override
  String lpUnavailable(Object reason) {
    return 'Drone delivery unavailable: $reason';
  }

  @override
  String get asTitle => 'The drone is almost there';

  @override
  String get asPrepare => 'Please get ready to collect your parcel.';

  @override
  String asDroneCode(Object code) {
    return '\nDrone code: $code';
  }

  @override
  String asEta(Object eta) {
    return 'Expected: $eta';
  }

  @override
  String get opPaid => 'Paid. The flight team will accept your order.';

  @override
  String get opPending =>
      'Waiting for payment confirmation; the status will update automatically.';

  @override
  String get opFailed =>
      'Payment didn\'t go through. The order is kept and you can pay again.';

  @override
  String get opUnpaid =>
      'The drone order is unpaid. Pay so the flight team can accept it.';

  @override
  String tlMovedAfter(Object duration) {
    return 'Moved after $duration';
  }

  @override
  String tlInStageFor(Object duration) {
    return 'In this stage for $duration';
  }

  @override
  String get tlNotYet => 'Not yet';

  @override
  String get rbChooseBank => 'Please choose a bank';

  @override
  String get rbSaved => 'Refund bank account saved';

  @override
  String get rbSaveFailed =>
      'Couldn\'t save the details. Please check them again';

  @override
  String get rbOneTimeSetup => 'One-time setup';

  @override
  String get rbIntro =>
      'Refunds are transferred directly to this account when an order has a problem (stuck locker, cancelled drone, laundry issue...). You won\'t need to enter it again.';

  @override
  String get rbBeneficiaryBank => 'Beneficiary bank';

  @override
  String get rbChooseBankShort => 'Choose a bank';

  @override
  String get rbAccountNumber => 'Bank account number';

  @override
  String get rbAccountNumberHint => 'Enter your account number';

  @override
  String get rbEnterAccountNumber => 'Please enter the account number';

  @override
  String get rbInvalidAccountNumber => 'Invalid account number';

  @override
  String get rbHolderName => 'Account holder\'s full name';

  @override
  String get rbHolderHint => 'E.g. JOHN SMITH';

  @override
  String get rbEnterHolder => 'Please enter the account holder\'s name';

  @override
  String get rbUpdate => 'Update account';

  @override
  String get rbSave => 'Save refund account';

  @override
  String get rbSearchHint => 'Search by bank name or code...';

  @override
  String rfCantPickImage(Object error) {
    return 'Couldn\'t pick the image: $error';
  }

  @override
  String get rfChooseOrder => 'Please choose the order to refund';

  @override
  String get rfInvalidOrder => 'Invalid order code';

  @override
  String get rfEnterReason => 'Please enter the reason for the refund';

  @override
  String get rfEnterBank => 'Please fill in the receiving bank account details';

  @override
  String get rfSending => 'Sending refund request...';

  @override
  String get rfSent => 'Refund request sent!';

  @override
  String rfError(Object message) {
    return 'Error: $message';
  }

  @override
  String get rfSubtitle => 'Manage and create refund requests for orders';

  @override
  String get rfMyRequests => 'My requests';

  @override
  String get rfNewRequest => 'New request';

  @override
  String get rfEmptyRecent => 'No refund requests in the last 7 days.';

  @override
  String get rfEmptyPending => 'No pending refund requests.';

  @override
  String get rfEmptyCompleted => 'No refunds have been transferred yet.';

  @override
  String get rfEmptyRejected => 'No rejected refund requests.';

  @override
  String get rfEmptyCanceled => 'No cancelled refund requests.';

  @override
  String get rfEmptyHint =>
      'You can create a new refund request from the next tab.';

  @override
  String get rfNone => 'No refund requests yet';

  @override
  String get rfNoneHint =>
      'If a locker won\'t open, a drone flight is cancelled or there\'s a laundry issue, you can request a refund here.';

  @override
  String get rfCreateNow => 'Request a refund now';

  @override
  String get rfNoneShort => 'No refund requests yet';

  @override
  String get rfNoMatch => 'No matching requests';

  @override
  String rfTicketHash(Object id) {
    return 'Refund ticket #$id';
  }

  @override
  String get rfSentAt => 'Submitted at';

  @override
  String get rfHasTransferSlip => 'Transfer slip';

  @override
  String get rfHasPhoto => 'Photo';

  @override
  String get rfViewDetail => 'View details';

  @override
  String get rfDetailSubtitle => 'Request details & transfer information';

  @override
  String get rfTransferDone => 'Transfer completed successfully';

  @override
  String get rfRejectedTitle => 'The refund request was rejected';

  @override
  String get rfAwaitingAdmin =>
      'Waiting for an admin to reconcile and transfer';

  @override
  String get rfInfo => 'Refund information';

  @override
  String get rfOrderCodeCopied => 'Order code copied';

  @override
  String get rfAccountHolder => 'Account holder';

  @override
  String get rfReason => 'Refund reason';

  @override
  String get rfRateLabel => 'Refund rate (per order)';

  @override
  String rfRateValue(Object pct, Object amount, Object base) {
    return 'Refund $pct ($amount / $base)';
  }

  @override
  String rfRateOnly(Object pct) {
    return 'Refund $pct';
  }

  @override
  String get rfOriginalPaid => 'Order amount paid';

  @override
  String get rfDeclaredValue => 'Declared parcel value';

  @override
  String get rfOrderTotal => 'Order total';

  @override
  String get nlViewRefunds => 'View refund requests';

  @override
  String get rfTransferId => 'Transfer ID';

  @override
  String get rfTransferIdCopied => 'Transaction ID copied';

  @override
  String get rfRejectReason => 'Rejection reason';

  @override
  String get rfEvidence => 'Documents & evidence photos';

  @override
  String get rfYourPhotos => 'Evidence photos you sent:';

  @override
  String get rfAdminSlip => 'Admin transfer receipt (slip):';

  @override
  String get rfChooseOrderTitle => 'Choose the order to refund';

  @override
  String get rfTapToChooseOrder => 'Tap here to choose an order';

  @override
  String get rfChoosePaidOrder => 'Choose the paid order you want refunded';

  @override
  String rfOrderValue(Object code) {
    return 'Order: $code';
  }

  @override
  String get rfAmountLabel => 'Amount: ';

  @override
  String get rfChange => 'Change';

  @override
  String get rfChoose => 'Choose';

  @override
  String get rfSavedDefault => 'Saved as default';

  @override
  String get rfChooseReceivingBank => 'Choose the receiving bank';

  @override
  String get rfAccountNumberField => 'Receiving account number';

  @override
  String get rfAccountNumberHint => 'Enter account number';

  @override
  String get rfHolderField => 'Account holder name (uppercase, no accents)';

  @override
  String get rfSaveAsDefault => 'Save as default refund account';

  @override
  String get rfReasonTitle => 'Reason for the refund';

  @override
  String get rfQuickStuck => 'Kiosk box fault (door jammed / won\'t open)';

  @override
  String get rfQuickDroneCancel => 'Drone flight cancelled';

  @override
  String get rfQuickDoubleCharge => 'Charged twice by the payment gateway';

  @override
  String get rfQuickLaundry => 'Laundry service issue';

  @override
  String get rfReasonHint => 'Describe the reason and the problem in detail...';

  @override
  String get rfEvidenceOptional => 'Evidence photos (optional)';

  @override
  String get rfTakePhoto => 'Take photo';

  @override
  String get rfPickGallery => 'From gallery';

  @override
  String get rfChangePhoto => 'Change photo';

  @override
  String get rfExpectedAmount => 'Expected refund:';

  @override
  String get rfSubmit => 'Submit refund request';

  @override
  String get rfEvidenceDetail => 'Evidence photo details';

  @override
  String get rfRules => 'Refund rules';

  @override
  String get rfRulesIntro => 'Lock.R supports refunds in these cases:';

  @override
  String get rfRule1 =>
      '• A technical issue where the compartment won\'t open or the door is stuck > 30 minutes.';

  @override
  String get rfRule2 =>
      '• A drone delivery later than promised or a cancelled flight.';

  @override
  String get rfRule3 => '• The payment gateway charged twice (double billing).';

  @override
  String get rfRule4 => '• Goods/laundry damaged by the laundry partner.';

  @override
  String get rfProcessingTime => 'Processing time:';

  @override
  String get rfProcessingBody =>
      'An admin will reconcile and transfer within 24 working hours. You\'ll get a notification with the transfer slip right in the app.';

  @override
  String get rfNoOrders => 'No orders';

  @override
  String get rfSelected => '✓ Selected';

  @override
  String get rfChooseBeneficiary => 'Choose beneficiary bank';

  @override
  String get rfSearchBank => 'Search banks (code, name)...';

  @override
  String get bankUnknown =>
      'Couldn\'t identify the receiving bank. Please scan the QR code with your banking app.';

  @override
  String bankCantOpen(Object app) {
    return 'Couldn\'t open $app. It may not be installed — please scan the QR code with your banking app.';
  }

  @override
  String get bankTitle => 'Pay with banking app';

  @override
  String get bankIntro =>
      'Choose your banking app. Apps marked \"Fills in…\" open with the account, amount and memo already filled — you just confirm.';

  @override
  String get bankSearch => 'Search banks';

  @override
  String get bankLoadFailed =>
      'Couldn\'t load the banking apps.\nYou can scan the QR code with your banking app.';

  @override
  String bankOpenApp(String app) {
    return 'Open $app';
  }

  @override
  String get bankStepsSaved =>
      'QR code saved to your photo library and transfer description copied.';

  @override
  String get bankStepsNotSaved =>
      'Couldn\'t save the QR code. The transfer description has been copied.';

  @override
  String get bankStepScanQr => 'In your banking app, choose \"Scan QR\".';

  @override
  String get bankStepPickImage =>
      'Tap the photo / gallery icon and pick the Lock.R QR code you just saved — account, amount and description fill in.';

  @override
  String bankStepConfirm(String amount) {
    return 'Check the amount $amount, then confirm the transfer.';
  }

  @override
  String bankStepManual(String amount, String account) {
    return 'Transfer $amount to account $account.';
  }

  @override
  String bankStepPaste(String content) {
    return 'Paste the exact description: $content';
  }

  @override
  String get bankStepsBack =>
      'When done, come back to Lock.R — your order updates automatically.';

  @override
  String get bankNoMatch => 'No matching bank';

  @override
  String get simBusy => 'Simulating…';

  @override
  String get simButton => 'Simulate payment (test)';

  @override
  String get simFailed => 'Couldn\'t simulate';

  @override
  String get simTitle => 'Simulate a transfer';

  @override
  String get simBody =>
      'For testing only — no real money. Enter less than the amount due to test an underpayment.';

  @override
  String get simReceived => 'Amount received';

  @override
  String get simAction => 'Simulate';

  @override
  String get txSepay => 'SePay QR gateway';

  @override
  String get txVnpay => 'VNPay gateway';

  @override
  String get txMomo => 'MoMo wallet';

  @override
  String get txWithdraw => 'Withdrawal';

  @override
  String get txTitleTopup => 'Wallet top-up';

  @override
  String get txTitleWithdrawRefund => 'Withdrawal refunded';

  @override
  String get txTitleWithdraw => 'Withdrawal to bank account';

  @override
  String get txTitleRefund => 'Refund to wallet';

  @override
  String get txTitleAdjustPlus => 'Balance adjustment (credit)';

  @override
  String get txTitleAdjustMinus => 'Balance adjustment (debit)';

  @override
  String get txTitleOrderWallet => 'Order paid with wallet';

  @override
  String txTitleOrderVia(Object method) {
    return 'Order paid via $method';
  }

  @override
  String get txTitleIn => 'Money in';

  @override
  String get txTitleOut => 'Money out';

  @override
  String get txSvcLaundry => 'Laundry';

  @override
  String get txSvcOrder => 'Order payment';

  @override
  String get txSvcTopup => 'Wallet top-up';

  @override
  String get txSvcAdjust => 'Balance adjustment';

  @override
  String get txLoadFailed => 'Couldn\'t load your transaction history.';

  @override
  String get txHistory => 'Transaction history';

  @override
  String get txSubtitle => 'Your payments & spending';

  @override
  String get txStats => 'Spending stats';

  @override
  String get txThisMonth => 'This month';

  @override
  String get txThisYear => 'This year';

  @override
  String get txTotalSpent => 'Total spent';

  @override
  String get txTotalIn => 'Total in';

  @override
  String get txNet => 'Net change:';

  @override
  String get txByMethod => 'Totals by method';

  @override
  String get txByService => 'Breakdown by service';

  @override
  String get txMethod => 'Method';

  @override
  String get txSvcSmartRental => 'Smart locker rental';

  @override
  String get txSvcSend => 'Sending / delivery';

  @override
  String get txSvcLaundryLocker => 'Locker laundry';

  @override
  String get txSvcWithdrawBank => 'Withdrawal to bank';

  @override
  String get txSvcOtherOrder => 'Other order payments';

  @override
  String txCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get txAllMethods => 'All methods';

  @override
  String get txSepayShort => 'SePay gateway';

  @override
  String get txFilterByMethod => 'Filter by payment method';

  @override
  String txAllCount(Object count) {
    return 'All ($count txns):';
  }

  @override
  String txFilterCount(Object label, Object count) {
    return '$label ($count txns):';
  }

  @override
  String get txLoading => 'Loading transaction history...';

  @override
  String get txNone => 'No transactions';

  @override
  String get txNoMatch => 'No transactions match the selected filter';

  @override
  String get txWithdrawRequest => 'Withdrawal request';

  @override
  String get txMethodLabel => 'Method';

  @override
  String get txType => 'Type';

  @override
  String get txDirection => 'Direction';

  @override
  String get txCredit => 'Credited to wallet';

  @override
  String get txDebit => 'Debited from wallet';

  @override
  String get txDirect => 'Paid directly via gateway';

  @override
  String get txId => 'Transaction ID';

  @override
  String get txBalanceAfter => 'Wallet balance after';

  @override
  String get commonUser => 'User';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonUpdateNow => 'Update now';

  @override
  String get reminderFieldEmail => 'an email';

  @override
  String get reminderFieldPhone => 'a phone number';

  @override
  String reminderMissing(Object fields) {
    return 'Your account doesn\'t have $fields yet.';
  }

  @override
  String get reminderTitle => 'Complete your account details';

  @override
  String reminderBody(Object missing) {
    return '$missing Add it to receive locker codes, order notifications and recover your account if needed.';
  }

  @override
  String reminderLater(Object days) {
    return 'Later (remind me in $days days)';
  }

  @override
  String loyEarn(Object order) {
    return 'Points earned for order$order';
  }

  @override
  String loyRedeem(Object order) {
    return 'Points used for order$order';
  }

  @override
  String loyRedeemRefund(Object order) {
    return 'Points returned for cancelled order$order';
  }

  @override
  String loyEarnReversal(Object order) {
    return 'Points reversed for refunded order$order';
  }

  @override
  String get loyVoucherExchange => 'Points redeemed for a voucher';

  @override
  String get loyVoucherRefund => 'Voucher points returned';

  @override
  String get loyExchange => 'Points redeemed';

  @override
  String get loyAdjustment => 'Points adjustment';

  @override
  String get loyChange => 'Points change';

  @override
  String get pwEnterCurrent => 'Please enter your current password';

  @override
  String get pwEnterNew => 'Please enter a new password';

  @override
  String pwMinLength(Object min) {
    return 'The new password must be at least $min characters';
  }

  @override
  String get pwSameAsCurrent =>
      'The new password must differ from the current one';

  @override
  String get pwConfirmMismatch => 'The confirmation password doesn\'t match';

  @override
  String get pwCurrentWrong => 'The current password is incorrect';

  @override
  String get pwChangeFailed => 'Password change failed. Please try again.';

  @override
  String nameMin(Object min) {
    return 'Full name must be at least $min characters';
  }

  @override
  String nameMax(Object max) {
    return 'Full name can\'t exceed $max characters';
  }

  @override
  String get nameLettersOnly => 'Full name may only contain letters and spaces';

  @override
  String get nameRealName => 'Please enter your real name';

  @override
  String get profErrPhoneUsed => 'This phone number is used by another account';

  @override
  String get profErrEmailUsed => 'This email is used by another account';

  @override
  String get profErrLoginUpdate =>
      'Couldn\'t update your login account, please try again';

  @override
  String get profErrUpdateFailed => 'Profile update failed. Please try again.';

  @override
  String avTooLarge(Object size) {
    return 'The image can\'t exceed 5MB (current size: ${size}MB)';
  }

  @override
  String avTooSmall(Object min, Object width, Object height) {
    return 'The image must be at least ${min}x${min}px (current size: ${width}x${height}px)';
  }

  @override
  String avTooBig(Object max, Object width, Object height) {
    return 'The image can\'t exceed ${max}x${max}px (current size: ${width}x${height}px)';
  }

  @override
  String get avUnknownFormat => 'Couldn\'t determine the file format';

  @override
  String get avFormats => 'Only JPG, PNG and WebP are supported';

  @override
  String get avNotFound => 'File not found';

  @override
  String avCantCheck(Object error) {
    return 'Couldn\'t check the file: $error';
  }

  @override
  String get pwStrengthEnter => 'Enter a password';

  @override
  String get pwStrengthWeak => 'Weak password';

  @override
  String get pwStrengthMedium => 'Medium password';

  @override
  String get pwStrengthStrong => 'Strong password';

  @override
  String get pwStrengthVeryStrong => 'Very strong password';

  @override
  String get pwMin8 => 'Password must be at least 8 characters';

  @override
  String get pwNeedUpper => 'Password must contain at least 1 uppercase letter';

  @override
  String get pwNeedLower => 'Password must contain at least 1 lowercase letter';

  @override
  String get pwNeedNumber => 'Password must contain at least 1 number';

  @override
  String get pwNeedSpecial =>
      'Password must contain at least 1 special character';

  @override
  String get pwConfirmNew => 'Please confirm the new password';

  @override
  String get pwConfirmNotMatch => 'The confirmation password doesn\'t match';

  @override
  String get pwReq8 => 'At least 8 characters';

  @override
  String get pwReqUpper => 'At least 1 uppercase letter';

  @override
  String get pwReqLower => 'At least 1 lowercase letter';

  @override
  String get pwReqNumber => 'At least 1 number';

  @override
  String get pwReqSpecial => 'At least 1 special character';

  @override
  String get loyInvalidData => 'Invalid reward points data';

  @override
  String get pwChangeNotSupported =>
      'The server doesn\'t support changing the password from the app yet. Please try again later.';

  @override
  String get avWaitSync => 'Please wait for syncing to finish';

  @override
  String get avChooseAvatar => 'Choose a profile photo';

  @override
  String get avEditAvatar => 'Edit profile photo';

  @override
  String get avCamera => 'the camera';

  @override
  String get avGallery => 'the photo gallery';

  @override
  String avCantAccess(Object source) {
    return 'Couldn\'t access $source. Please grant permission in settings.';
  }

  @override
  String get avSelected =>
      'Photo selected. Tap \"Save profile photo\" to update.';

  @override
  String get avNothingToUpload => 'No photo to upload';

  @override
  String get avNoAccount =>
      'Couldn\'t identify the account to update the profile photo';

  @override
  String get avInvalid => 'Invalid image';

  @override
  String get avUpdated => 'Profile photo updated!';

  @override
  String get avCancelled => 'Profile photo change cancelled';

  @override
  String get avChooseSource => 'Choose photo source';

  @override
  String get avLibrary => 'Gallery';

  @override
  String get avUploading => 'Uploading';

  @override
  String avProgress(Object percent) {
    return '$percent complete';
  }

  @override
  String get avPleaseWait => 'Please wait a moment';

  @override
  String get epUpdated => 'Updated successfully!';

  @override
  String get epSaveFailed => 'Couldn\'t save your profile';

  @override
  String get epTakePhoto => 'Take photo';

  @override
  String get epFromGallery => 'Choose from gallery';

  @override
  String get epRemoveAvatar => 'Remove profile photo';

  @override
  String get epNoAccountPhoto =>
      'Couldn\'t identify the account to update the photo';

  @override
  String get epUpdatingAvatar => 'Updating profile photo...';

  @override
  String get epAvatarUpdated => 'Profile photo updated';

  @override
  String get epRemoveQuestion => 'Remove profile photo?';

  @override
  String get epRemoveBody =>
      'The current profile photo will be removed from your account.';

  @override
  String get epRemoving => 'Removing profile photo...';

  @override
  String get epRemoved => 'Profile photo removed';

  @override
  String get epTitle => 'Edit profile';

  @override
  String get epSubtitle => 'Update your account details';

  @override
  String get epNameHint => 'Enter your full name';

  @override
  String get epPhoneHint => 'Enter your phone number';

  @override
  String get epInvalidPhone => 'Invalid phone number';

  @override
  String get epEmailHint => 'Enter your email';

  @override
  String get epLoginInfoNote =>
      'Changing your phone number or email also changes your login details.';

  @override
  String get frSuccess => 'Face registered successfully';

  @override
  String get frFailed => 'Registration failed';

  @override
  String get frNoCamera => 'No camera found on this device.';

  @override
  String get frCantOpenCamera =>
      'Couldn\'t open the camera. Please check permissions.';

  @override
  String get frNoUser => 'User information not found';

  @override
  String frCaptureError(Object error) {
    return 'Error while capturing and registering: $error';
  }

  @override
  String get frSample => 'Face sampling';

  @override
  String get frHoldPhone =>
      'Hold the phone straight in front of your face and tap the button below to start.';

  @override
  String frCapturing(Object count, Object total) {
    return 'Capturing: $count/$total';
  }

  @override
  String get frProcessing => 'Processing registration...';

  @override
  String get frStartScan => 'Start scan';

  @override
  String get fvSuccess => 'FaceID verified';

  @override
  String fvMatched(Object id) {
    return 'Recognized ID: $id';
  }

  @override
  String get fvFailedRetry => 'Couldn\'t verify FaceID. Please try again.';

  @override
  String get fvCameraError =>
      'Couldn\'t open the camera or take the verification photo.';

  @override
  String get fvFailed => 'Verification failed';

  @override
  String get fvUsePassword => 'Use password';

  @override
  String get fvVerifying => 'Verifying...';

  @override
  String get fvLookStraight =>
      'Please look straight at the camera and hold the phone still so the system can recognize your face.';

  @override
  String get fvNotSupported => 'Face login isn\'t supported yet.';

  @override
  String get locChecking => 'Checking...';

  @override
  String get locServiceOff => 'Device location is off';

  @override
  String get locGranted => 'Location permission granted';

  @override
  String get locNotGranted => 'Location permission not granted';

  @override
  String get locDenied => 'Location permission denied';

  @override
  String get locCantOpenSettings =>
      'Couldn\'t open settings. Go to device Settings → Apps → Lock.R → Permissions to turn on Location.';

  @override
  String get locCantOpenLocationSettings =>
      'Couldn\'t open the device\'s location settings.';

  @override
  String get locSubtitle => 'The app\'s location permission';

  @override
  String get locAlways => 'The app can use your location at any time.';

  @override
  String get locWhileInUse => 'The app can use your location while it\'s open.';

  @override
  String get locTurnOnGps =>
      'Turn on Location (GPS) in your device settings so the app can get your location.';

  @override
  String get locGrantToFind =>
      'Grant permission to find lockers near you and get directions.';

  @override
  String get locBlocked =>
      'You\'ve blocked location permission. Open the app settings to turn it back on.';

  @override
  String get locRecheck => 'Check again';

  @override
  String get locGrant => 'Grant location permission';

  @override
  String get locOpenAppSettings => 'Open app settings';

  @override
  String get locTurnOn => 'Turn on location';

  @override
  String get locChangeInSettings => 'Change in system settings';

  @override
  String get locUsesFor => 'Lock.R uses your location to';

  @override
  String get locUseFind => 'Find stores / lockers near you';

  @override
  String get locUseDirections => 'Get directions to lockers';

  @override
  String get locUsePhotos =>
      'Tag photos with coordinates when reporting issues';

  @override
  String get loyHistoryNotSupported =>
      'The server doesn\'t support points history yet.';

  @override
  String get loyNotSupported =>
      'The server doesn\'t support reward points yet. Please try again later.';

  @override
  String get loySubtitle => 'Earn points when orders are completed';

  @override
  String get loyLoading => 'Loading reward points...';

  @override
  String get loyHistory => 'Points history';

  @override
  String get loyEmpty =>
      'No points activity yet. Points are added automatically when your orders are completed.';

  @override
  String get loyCurrent => 'Current points';

  @override
  String loyTier(Object tier) {
    return '$tier tier';
  }

  @override
  String get loyTopTier => 'You\'re at the top tier.';

  @override
  String loyToNext(Object points, Object tier) {
    return '$points points to reach $tier.';
  }

  @override
  String loyLifetime(Object points) {
    return 'Lifetime points: $points (used for tiers; spending points doesn\'t lower your tier)';
  }

  @override
  String get polLoadFailed => 'Couldn\'t load the content';

  @override
  String get pdTitle => 'Personal information';

  @override
  String get pdSubtitle => 'Your account details';

  @override
  String get pdNoData => 'No data';

  @override
  String get pdStatusActive => 'Account status: Active';

  @override
  String get pdStatusInactive => 'Account status: Not activated';

  @override
  String get pdStatusLocked => 'Account status: Locked';

  @override
  String get pdDisabled =>
      'Your account is currently disabled. Please contact support.';

  @override
  String get pdYourEmail => 'Your email';

  @override
  String get pdNotUpdated => 'Not set';

  @override
  String get pdPasswordNotSet => 'Password (not set — tap to set)';

  @override
  String get pdNotSet => 'Not set';

  @override
  String get secNoBiometric =>
      'This device has no fingerprint/face registered in system settings.';

  @override
  String get secEnableReason => 'Authenticate to turn on app lock';

  @override
  String get secAuthFailed => 'Authentication failed';

  @override
  String get secLockOn => 'Biometric app lock turned on';

  @override
  String get secLockOff => 'Biometric app lock turned off';

  @override
  String get secPasswordSet => 'Password set';

  @override
  String get secPasswordChanged => 'Password changed';

  @override
  String get secSubtitle => 'Protect your account and device';

  @override
  String get secBiometricLock => 'Biometric app lock';

  @override
  String get secBiometricOn =>
      'Require fingerprint/face each time you open the app.';

  @override
  String get secBiometricUnavailable =>
      'No biometrics registered on this device.';

  @override
  String secLoadFailed(Object error) {
    return 'Couldn\'t load account details: $error';
  }

  @override
  String get secChangePassword => 'Change password';

  @override
  String get secSetPassword => 'Set password';

  @override
  String get secChangeHint =>
      'Enter your current and new password. Other devices will need to log in again.';

  @override
  String get secSetHint =>
      'Your account signs in with Google or OTP, so it has no password yet. Set one to log in with your email/phone number and password.';

  @override
  String get secCurrentPassword => 'Current password';

  @override
  String secMinChars(Object min) {
    return 'At least $min characters';
  }

  @override
  String get secConfirmNew => 'Confirm new password';

  @override
  String get profSaveFailedNetwork =>
      'Couldn\'t save. Check your network and try again.';

  @override
  String get phSyncing => 'Syncing...';

  @override
  String get phSaveAvatar => 'Save profile photo';

  @override
  String get tcTitle => 'Terms of service';

  @override
  String get tcBody =>
      'Before using Lock.R, please read and accept the Terms of service and Privacy policy. They cover locker rental, sending and receiving parcels, drone delivery, fees, refunds and compensation for incidents.';

  @override
  String get tcReadTerms => 'Read the Terms of service';

  @override
  String get tcReadPrivacy => 'Read the Privacy policy';

  @override
  String get tcAgreeCheckbox =>
      'I have read and agree to Lock.R\'s Terms of service and Privacy policy.';

  @override
  String get tcAgreeContinue => 'Agree and continue';

  @override
  String get legalTermsSubtitle =>
      'Rules for renting lockers, sending parcels and drone delivery';

  @override
  String get legalPrivacySubtitle =>
      'What data we collect and how we protect it';

  @override
  String get legalContents => 'Contents';

  @override
  String get legalStatusAccepted => 'You have agreed';

  @override
  String get legalStatusPending => 'You haven\'t agreed yet';

  @override
  String legalConsentAcceptedAt(Object time) {
    return 'At $time. Covers both the Terms of service and the Privacy policy.';
  }

  @override
  String get legalConsentAcceptedBoth =>
      'Covers both the Terms of service and the Privacy policy.';

  @override
  String get legalConsentPendingBody =>
      'Read the Terms of service and the Privacy policy, then tick the box at the bottom of the page.';

  @override
  String get legalBadgeAccepted => 'Agreed';

  @override
  String get legalBadgePending => 'Not agreed';

  @override
  String get legalAgreeButton => 'Agree';

  @override
  String get legalAcceptedToast =>
      'You have agreed to the Terms of service and Privacy policy';

  @override
  String get authAgreeAnd => ' and the ';

  @override
  String get qlNotConfirmed =>
      'The server didn\'t confirm the kiosk login. Please scan the code on the kiosk again.';

  @override
  String get qlExpired =>
      'The login code has expired. Generate a new one on the kiosk and scan again.';

  @override
  String get qlUsed =>
      'This login code has already been used. Generate a new one on the kiosk.';

  @override
  String get qlInvalid => 'The kiosk login code is invalid or no longer valid.';

  @override
  String get qlInactive =>
      'Your account is locked or not activated, so it can\'t log in on the kiosk.';

  @override
  String get qlSessionExpired =>
      'Your app session has expired. Please log in again and scan the code.';

  @override
  String get qlTooFast =>
      'Too many attempts. Please try again in a few minutes.';

  @override
  String get qlNoConnection =>
      'Couldn\'t reach the server. Check your network and try again.';

  @override
  String get qlNotSupported =>
      'The server doesn\'t support kiosk login by QR code yet. Please log in with your phone number on the kiosk.';

  @override
  String get dnTitleEnRoute => 'Drone delivering';

  @override
  String get dnTitleApproaching => 'Drone approaching';

  @override
  String get dnTitleArrived => 'Drone arrived';

  @override
  String get dnTitleDelivered => 'Delivered';

  @override
  String get dnTitleDelayed => 'Order delayed';

  @override
  String get dnTitleFailed => 'Delivery failed';

  @override
  String get dnTitleUpdate => 'Order update';

  @override
  String get dnBodyEnRoute => 'The drone is on its way with your parcel';

  @override
  String get dnBodyApproaching =>
      'The drone is almost there, please get ready to collect';

  @override
  String get dnBodyArrived =>
      'The drone has arrived, please collect your parcel';

  @override
  String get dnBodyDelivered => 'Delivered successfully. Thank you!';

  @override
  String dnBodyDelayedEta(Object eta) {
    return 'Your order is delayed, now expected in $eta';
  }

  @override
  String get dnBodyDelayed => 'Your order is running behind schedule';

  @override
  String get dnBodyFailed => 'Delivery failed, the drone is returning';

  @override
  String get dnBodyUpdate => 'Your order has a new update';

  @override
  String get nlSubtitle => 'Latest updates from Lock.R';

  @override
  String get nlLoginRequired => 'You need to log in to see notifications';

  @override
  String get nlReadAll => 'Mark all as read';

  @override
  String get nlLoading => 'Loading notifications...';

  @override
  String get nlAllSeen => 'You\'re all caught up';

  @override
  String get nlEmpty => 'No notifications yet';

  @override
  String get nlEmptyHint => 'New notifications will appear here';

  @override
  String get nlLoadFailed => 'Couldn\'t load notifications';

  @override
  String get nlDeleteAllQuestion => 'Delete all notifications?';

  @override
  String get nlDeleteAllBody =>
      'All notifications on your account will be deleted and can\'t be recovered.';

  @override
  String get nlDeleteAll => 'Delete all';

  @override
  String get nlDeletedAll => 'All notifications deleted';

  @override
  String get nlJustNow => 'Just now';

  @override
  String nlMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String nlHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String nlDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get npLoadFailed => 'Couldn\'t load notifications. Please try again.';

  @override
  String get npLoadMoreFailed =>
      'Couldn\'t load more notifications. Please try again.';

  @override
  String get npDeleteNotFound =>
      'Notification not found or the server doesn\'t support deleting yet.';

  @override
  String get npDeleteFailed =>
      'Couldn\'t delete the notification. Please try again.';

  @override
  String get npDeleteNotSupported =>
      'The server doesn\'t support deleting notifications yet. Please try again later.';

  @override
  String get crNoLockers => 'No lockers found to report.';

  @override
  String get crNetworkError => 'Network connection error';

  @override
  String get crSessionExpired =>
      'Your session has expired, please log in again.';

  @override
  String get crEnterTitle => 'Please enter a title';

  @override
  String get crEnterDescription => 'Please enter a detailed description';

  @override
  String get crChooseLocker => 'Please choose the affected locker';

  @override
  String get crAttachPhoto => 'Please attach at least 1 photo of the issue';

  @override
  String get crSending => 'Sending report...';

  @override
  String get crSent => 'Report sent';

  @override
  String crSendFailed(Object error) {
    return 'Couldn\'t send the report: $error';
  }

  @override
  String crFirstPhotosOnly(Object count, Object max) {
    return 'Only the first $count photos were added (max $max)';
  }

  @override
  String get crTitle => 'Report an issue';

  @override
  String get crTitleField => 'Title';

  @override
  String get crTitleHint => 'Enter a title for the issue';

  @override
  String get crDescriptionField => 'Detailed description';

  @override
  String get crDescriptionHint => 'Describe the problem clearly';

  @override
  String get crCancelOrList => 'Cancel / List';

  @override
  String get crBack => 'Back';

  @override
  String get crSubmit => 'Send report';

  @override
  String get crFaultyLocker => 'Faulty locker';

  @override
  String get crTapToChoose => 'Tap to choose the affected locker';

  @override
  String get crChooseBox => 'Choose the affected compartment ';

  @override
  String get crOptional => '(Optional)';

  @override
  String get crLayout => 'Layout';

  @override
  String get crCards => 'Cards';

  @override
  String get crDeselect => 'Deselect';

  @override
  String get crNoBoxes =>
      'No compartment list found, or the issue affects the whole station.';

  @override
  String crSelectedBox(Object number, Object type, Object status) {
    return 'Selected: Box #$number • $type • $status';
  }

  @override
  String get crDoorOpenWarning =>
      '⚠️ This compartment\'s door is currently OPEN in the system.';

  @override
  String get crSelectedKiosk =>
      'Selected: 7\" kiosk touchscreen (station-wide issue)';

  @override
  String get crKioskHint =>
      'Report a frozen/off screen, touch problems, or issues not tied to a specific compartment.';

  @override
  String get crKioskTitle => '7-inch kiosk touchscreen issue';

  @override
  String get crKioskScreen => 'Kiosk screen';

  @override
  String get crTapToReport => 'Tap to report';

  @override
  String get crSuitcaseBayUpper => 'LARGE SUITCASE BAY';

  @override
  String get crOpen => 'Open';

  @override
  String get crPhotos => 'On-site photos of the issue';

  @override
  String crPhotoCount(Object count) {
    return '$count photos';
  }

  @override
  String crPhotosHint(Object max) {
    return 'You can add several photos from the gallery at once or take them one by one with the camera (up to $max photos)';
  }

  @override
  String get crPickMany => 'Choose several photos';

  @override
  String get cdiLoadFailed => 'Couldn\'t load the order\'s incident details';

  @override
  String get cdiInProgress => 'The parcel drop incident is being handled';

  @override
  String get cdiResolved => 'The parcel drop incident has been resolved';

  @override
  String get cdiStallInProgress =>
      'The abnormal drone stop incident is being handled';

  @override
  String get cdiStallResolved =>
      'The abnormal drone stop incident has been resolved';

  @override
  String get cdiCode => 'Incident code';

  @override
  String get cdiRecovery => 'Parcel recovery';

  @override
  String get cdiParcelState => 'Parcel condition';

  @override
  String get cdiFieldNote => 'On-site note';

  @override
  String get cdiRecoveryPhotos => 'Parcel photos at recovery';

  @override
  String get cdiLastUpdate => 'Last update';

  @override
  String get cdiProposal => 'Proposed resolution';

  @override
  String cdiProposalVersion(Object version) {
    return ' (version $version)';
  }

  @override
  String cdiContent(Object note) {
    return 'Details: $note';
  }

  @override
  String get cdiPolicy =>
      'The incident policy at the time of your order applies';

  @override
  String get cdiNoBank => 'No bank account for compensation yet';

  @override
  String get cdiNoBankBody =>
      'The resolution includes a refund/compensation. Please link a bank account so the system can transfer it.';

  @override
  String get cdiUpdateBank => 'Update bank account';

  @override
  String get cdiSenderDecides =>
      'The sender will accept or request a review of this proposal.';

  @override
  String get cdiRequestReview => 'Request review';

  @override
  String get cdiAccept => 'Accept';

  @override
  String get cdiAcceptQuestion => 'Accept the proposal?';

  @override
  String get cdiReviewQuestion => 'Ask Lock.R to review it again?';

  @override
  String get cdiNoteOptional => 'Note (optional)';

  @override
  String get cdiReviewReason => 'Reason for review *';

  @override
  String get cdiEnterReason => 'Please enter the reason for the review.';

  @override
  String get cdiAccepted => 'Your choice has been recorded.';

  @override
  String get cdiReviewSent => 'Review request sent.';

  @override
  String cdiCompensation(Object amount) {
    return 'Compensation $amount';
  }

  @override
  String get cdiFreeRedelivery => 'free redelivery';

  @override
  String get cdiRefundShipping => 'shipping fee refunded';

  @override
  String get crSelectLocker => 'Please choose the affected locker.';

  @override
  String aiErrLength(Object max) {
    return 'Questions must be 1 to $max characters.';
  }

  @override
  String get aiErrBadResponse => 'Invalid response from the server.';

  @override
  String get aiErrGeneric => 'Something went wrong, please try again.';

  @override
  String get aiErrNotFound =>
      'Conversation not found; it may have been deleted.';

  @override
  String get aiErrLength2000 => 'Questions must be 1 to 2000 characters.';

  @override
  String get aiErrServer => 'Server error, please try again later.';

  @override
  String get aiErrConnectTimeout =>
      'The connection took too long, please try again.';

  @override
  String get aiErrReplyTimeout =>
      'The assistant took too long to reply, please try again.';

  @override
  String get aiErrNoConnection =>
      'Can\'t connect to the server. Check your network connection.';

  @override
  String get aiErrCancelled => 'Request cancelled.';

  @override
  String get aiErrSession => 'Your session has expired. Please log in again.';

  @override
  String get aiErrForbidden => 'You don\'t have access to the Q&A assistant.';

  @override
  String get aiErrRateLimit =>
      'You\'ve asked too many questions, please try again later.';

  @override
  String get aiErrBusy =>
      'The assistant is busy or having problems, please try again later.';

  @override
  String get aiDocument => 'Document';

  @override
  String get aiConversation => 'Conversation';

  @override
  String get aiEyebrow => 'LOCK.R • ASSISTANT';

  @override
  String get aiTitle => 'Q&A assistant';

  @override
  String get aiSubtitle => 'Answers from official documents, with sources';

  @override
  String get aiHistory => 'Q&A history';

  @override
  String get aiNewConversation => 'New conversation';

  @override
  String get aiDisabledTitle => 'The assistant is temporarily off';

  @override
  String get aiDisabledBody =>
      'The Q&A feature is temporarily off. Please come back later.';

  @override
  String get aiNotReadyTitle => 'The assistant isn\'t ready';

  @override
  String get aiNotReadyBody =>
      'The Q&A assistant isn\'t fully set up yet. Please come back later or contact Lock.R support.';

  @override
  String get aiWaiting => 'Waiting for the assistant…';

  @override
  String get aiInputHint => 'Type your question…';

  @override
  String get aiSend => 'Send question';

  @override
  String get aiDeleteQuestion => 'Delete conversation?';

  @override
  String aiDeleteBody(Object title) {
    return 'The conversation “$title” will be permanently deleted and can\'t be recovered.';
  }

  @override
  String get aiDeleted => 'Conversation deleted';

  @override
  String get aiHistorySubtitle => 'Your conversations with the assistant';

  @override
  String get aiNoConversations => 'No conversations yet';

  @override
  String get aiNoConversationsBody =>
      'Questions you ask the assistant are saved here to revisit.';

  @override
  String get aiAsk => 'Ask a question';

  @override
  String aiMessageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '1 message',
    );
    return '$_temp0';
  }

  @override
  String aiTodayAt(Object time) {
    return 'Today, $time';
  }

  @override
  String aiYesterdayAt(Object time) {
    return 'Yesterday, $time';
  }

  @override
  String get aiQTechInspection =>
      'What do I do if a periodic inspection fails?';

  @override
  String get aiQTechDoor =>
      'What should I check when a compartment reports a door error?';

  @override
  String get aiQTechTicket => 'What\'s the incident ticket process?';

  @override
  String get aiQTechIot =>
      'What do I do if the locker\'s IoT device disconnects?';

  @override
  String get aiQDroneLaunch => 'How are drone orders accepted and launched?';

  @override
  String get aiQDroneCancel => 'When can a mission be cancelled before flight?';

  @override
  String get aiQDronePad =>
      'What do I do if the drone landing pad reports an error?';

  @override
  String get aiQSend => 'How do I send a parcel via a locker?';

  @override
  String get aiQPay => 'How can I pay?';

  @override
  String get aiQRentEnd => 'What happens when my rental time runs out?';

  @override
  String get aiQCantOpen => 'What should I do if a compartment won\'t open?';

  @override
  String get aiDocsStaff => 'operating procedures, technical guides, policies';

  @override
  String get aiDocsCustomer => 'user guides, policies, FAQ';

  @override
  String get aiHello => 'Hi! I\'m the Lock.R assistant';

  @override
  String aiIntro(Object docs) {
    return 'I answer from Lock.R\'s official documents ($docs) and always cite my sources. If the documents don\'t cover something, I\'ll say so so you can contact support.';
  }

  @override
  String get aiOfficialDocs => 'Official documents';

  @override
  String get aiWithSources => 'With sources';

  @override
  String get aiYouCanAsk => 'You can ask';

  @override
  String get aiNotSent => 'Not sent';

  @override
  String get aiNotInDocs => 'Not in the documents';

  @override
  String get aiTyping => 'The assistant is replying';

  @override
  String aiSources(Object count) {
    return 'Sources ($count)';
  }

  @override
  String get aiCitationsUpper => 'SOURCE CITATIONS';

  @override
  String get aiNoExcerpt => 'No excerpt.';

  @override
  String get aiVerbatim => 'Quoted verbatim from Lock.R\'s official documents.';

  @override
  String get tagAccepted => '[ACCEPTED]';

  @override
  String get tagFieldNote => '[ON-SITE NOTE]';

  @override
  String get tagSlaExtended => '[SLA EXTENDED]';

  @override
  String get tagRepairProgress => '[REPAIR PROGRESS]';

  @override
  String get tagAdditionalInfo => '[ADDITIONAL INFO]';

  @override
  String get tagSceneConfirm => '[ON-SITE CONFIRMATION]';

  @override
  String get urdInspectionPhotos =>
      'The technician took on-site inspection photos.';

  @override
  String get urdProgressPhotos => 'The technician updated progress photos.';

  @override
  String urdSlaExtended(Object hours) {
    return 'The ticket was extended by $hours hours.';
  }

  @override
  String urdNewDeadline(Object time) {
    return '- New deadline: $time';
  }

  @override
  String urdReason(Object reason) {
    return '- Reason: $reason';
  }

  @override
  String get urdTechResolved => 'The technician resolved the ticket.';

  @override
  String get urdTechSentAcceptance => 'The technician sent acceptance photos.';

  @override
  String get urdKioskNoLocation => 'The kiosk station has no map location yet.';

  @override
  String get urdPhotosAdded => 'Photos added!';

  @override
  String get urdKioskStation => 'Kiosk station';

  @override
  String get urdRecordTitle => 'Technical incident ticket details';

  @override
  String urdCreatedAt(Object time) {
    return 'Created: $time';
  }

  @override
  String urdTechInCharge(Object name) {
    return 'Technician: $name';
  }

  @override
  String get urdDispatching => 'Assigning a technician';

  @override
  String urdResolvedAt(Object time) {
    return 'Resolved: $time';
  }

  @override
  String urdDeadline(Object time) {
    return 'Due: $time';
  }

  @override
  String urdBoxIncident(Object box) {
    return 'Compartment #$box incident';
  }

  @override
  String get urdKioskIncident => 'Kiosk station incident';

  @override
  String urdOrder(Object code) {
    return 'Order: $code';
  }

  @override
  String get urdDirectionsKiosk => 'Directions to the kiosk';

  @override
  String get urdCopyPhone => 'Copy phone number';

  @override
  String get urdPhoneCopied => 'Phone number copied';

  @override
  String get urdReportContent => 'Issue description:';

  @override
  String get urdMorePhotos => 'Add more photos';

  @override
  String get urdYourPhotos => 'On-site photos you sent';

  @override
  String get urdProgressTitle => 'Incident handling progress:';

  @override
  String get urdTeamResponse => 'Response from the technical team:';

  @override
  String urdTechId(Object id) {
    return 'Technician #$id';
  }

  @override
  String get urdDispatchingAccept => 'Assigning a technician to accept';

  @override
  String urdTechAcceptedAt(Object tech, Object time) {
    return '$tech · Accepted: $time';
  }

  @override
  String urdTechAccepted(Object tech) {
    return '$tech accepted the assignment';
  }

  @override
  String get urdTechInspected =>
      'The technician inspected and handled it on site';

  @override
  String urdHandledAt(Object time, Object desc) {
    return 'Handled at $time$desc';
  }

  @override
  String get urdCheckedHandled => 'Inspected & handled';

  @override
  String urdFixedAt(Object time) {
    return 'Fixed at $time';
  }

  @override
  String get urdFixed => 'Fully fixed';

  @override
  String get urdTechInspecting =>
      'The technician is inspecting and handling it on site';

  @override
  String get urdWaitingTech => 'Waiting for a technician to visit the kiosk';

  @override
  String urdClosedAt(Object time, Object feedback) {
    return 'Closed at $time$feedback';
  }

  @override
  String urdFeedback(Object text) {
    return 'Response: $text';
  }

  @override
  String get urdCheckedNormal =>
      'The technician checked it; the compartment works normally';

  @override
  String urdAcceptedAt(Object time, Object note) {
    return 'Accepted: $time$note';
  }

  @override
  String urdAcceptedDone(Object note) {
    return 'Accepted and completed$note';
  }

  @override
  String urdExpectedBy(Object time) {
    return 'Expected by: $time';
  }

  @override
  String get urdAwaitingAcceptance => 'Awaiting acceptance & closure';

  @override
  String urdSentAt(Object time) {
    return 'Sent: $time';
  }

  @override
  String get urdRecorded => 'The system recorded the incident';

  @override
  String get urdStepTechAccepts => 'Technician accepts';

  @override
  String get urdStepInspect => 'Inspect & handle at the kiosk';

  @override
  String get urdStepRejected => 'Technician didn\'t confirm the issue';

  @override
  String get urdStepAccept => 'Acceptance & closure';

  @override
  String get urdTechProgress => 'Technician\'s progress:';

  @override
  String get urdAcceptingTech => 'Accepting technician';

  @override
  String get urdNoTechNotes =>
      'The technician hasn\'t logged any steps yet. Their actions will appear here.';

  @override
  String get urdSlaApproval => 'SLA extension approval';

  @override
  String urdRepairPhotos(Object count) {
    return 'Repair photos ($count photos):';
  }

  @override
  String get urdKioskTech => 'Kiosk technician';

  @override
  String get urdCustomerView =>
      'Customer view · Technicians update the log & evidence in the mobile app';

  @override
  String urdSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get urdThanksRating => 'Thanks for your rating!';

  @override
  String urdRatingError(Object error) {
    return 'Couldn\'t send the rating: $error';
  }

  @override
  String get urdYourRating => 'Your rating of the technician';

  @override
  String get urdRateTech => 'Rate the technician\'s service';

  @override
  String urdComment(Object text) {
    return 'Comment: \"$text\"';
  }

  @override
  String get urdRatePrompt =>
      'The incident ticket is resolved. Please rate your satisfaction:';

  @override
  String get urdRateHint =>
      'Any comments on the technician\'s attitude or speed (optional)...';

  @override
  String get urdSendRating => 'Send rating';

  @override
  String get urdChoosePhoto => 'Please choose at least 1 photo.';

  @override
  String get urdAddPhotosTitle => 'Add incident photos';

  @override
  String urdAddPhotosHint(Object max) {
    return 'Up to $max photos at a time. Photos help the maintenance team bring the right parts.';
  }

  @override
  String get urdSendPhotos => 'Send photos';

  @override
  String get mrUnknownTime => 'Unknown time';

  @override
  String get mrAwaiting => 'Awaiting';

  @override
  String get mrNone => 'No reports yet';

  @override
  String get mrNoneHint =>
      'Issues reported from order details or the \"New report\" tab will appear here.';

  @override
  String get mrReportNow => 'Report an issue now';

  @override
  String get mrNoMatch => 'No matching reports';

  @override
  String mrNoMatchFilter(Object filter) {
    return 'No incident tickets match the \"$filter\" filter.';
  }

  @override
  String get mrViewAll => 'View all reports';

  @override
  String get mrEyebrow => 'LOCK.R • REPORTS';

  @override
  String get mrSubtitle => 'Track progress and report compartment issues';

  @override
  String get mrNewReport => 'New report';

  @override
  String mrTicketHash(Object id) {
    return 'Incident ticket #$id';
  }

  @override
  String get mrLockerPoint => 'Locker location';

  @override
  String get mrBox => 'Compartment';

  @override
  String get fbDamaged => 'Damaged goods';

  @override
  String get fbMissing => 'Missing / lost items';

  @override
  String get fbLocker => 'Locker / compartment issue';

  @override
  String get fbPayment => 'Payment / fees';

  @override
  String get fbService => 'Service quality';

  @override
  String get fbStPending => 'Pending';

  @override
  String get fbStProcessing => 'Processing';

  @override
  String get fbStResolved => 'Resolved';

  @override
  String get fbStRejected => 'Rejected';

  @override
  String get fbStRecorded => 'Recorded';

  @override
  String get fbRateOrder => 'Rate the order';

  @override
  String get fbRateHint => 'Share your experience (optional)';

  @override
  String get fbRateNotSupported =>
      'The server doesn\'t support order ratings yet.';

  @override
  String get fbThanks => 'Thanks for rating your order.';

  @override
  String get fbComplain => 'File a complaint';

  @override
  String get fbIssue => 'Issue';

  @override
  String get fbIssueHint => 'Describe the problem in detail';

  @override
  String get fbDescribe => 'Please describe the issue.';

  @override
  String get fbComplainNotSupported =>
      'The server doesn\'t support order complaints yet.';

  @override
  String get fbComplaintSent =>
      'Complaint sent — support will reply via notification.';

  @override
  String get fbRateAndComplain => 'Rating & complaints';

  @override
  String get fbComplaint => 'Complaint';

  @override
  String get fbEditRating => 'Edit rating';

  @override
  String fbSentAt(Object time) {
    return 'Sent at $time';
  }

  @override
  String get fbAdminReply => 'Reply from Lock.R';

  @override
  String fbRepliedAt(Object time) {
    return 'Replied at $time';
  }

  @override
  String get fbNotSupported =>
      'The server doesn\'t support order ratings / complaints yet. Please try again later.';

  @override
  String btBoxOccupied(Object box) {
    return 'Compartment $box has items';
  }

  @override
  String get btBoxOccupiedBody =>
      'This compartment holds an order\'s items. Only open it if you\'re assigned to inspect the locker, and close it right after testing.';

  @override
  String get btOpenAnyway => 'Open anyway';

  @override
  String get btFetchingCode => 'Getting the opening code from the server…';

  @override
  String get btScanning => 'Searching for the locker via Bluetooth…';

  @override
  String get btConnecting => 'Connecting to the locker…';

  @override
  String get btSending => 'Sending the open command…';

  @override
  String get btWaiting => 'Waiting for the locker to unlock…';

  @override
  String get btSubtitle =>
      'Stand next to the locker, choose a compartment and tap open';

  @override
  String get btChooseBox => 'Choose a compartment to open';

  @override
  String btOpenBox(Object box) {
    return 'Open compartment $box via Bluetooth';
  }

  @override
  String get btLoadFailed => 'Couldn\'t load lockers';

  @override
  String get btNotAllowed => 'Not allowed yet';

  @override
  String get btNotAllowedBody =>
      'An admin hasn\'t allowed this account to test Bluetooth opening at any locker.';

  @override
  String get btHint =>
      'Turn on Bluetooth and stand within 2 m of the locker. Every opening is recorded in the locker\'s log.';

  @override
  String get btChooseBoxLabel => 'Choose compartment';

  @override
  String btOpened(Object box) {
    return 'Opened compartment $box';
  }

  @override
  String get btNotOpened => 'Couldn\'t open';

  @override
  String get btCloseAfter => 'Remember to close the door after testing.';

  @override
  String btErrorCode(Object code) {
    return 'Error code: $code';
  }

  @override
  String get btNoBoxes => 'The locker has no compartments.';

  @override
  String btBox(Object number) {
    return 'Box $number';
  }

  @override
  String get apiErrValidation =>
      'The submitted data is invalid, please check it again.';

  @override
  String get apiErrInternal =>
      'The server had an error or doesn\'t support this action yet. Please try again later.';

  @override
  String get apiErrNotFound =>
      'Data not found (it may have been deleted or changed).';

  @override
  String get apiErrLockerServiceUnavailable =>
      'The locker service is temporarily unavailable, please try again later.';

  @override
  String get dbHeight => 'Height';

  @override
  String get commonView => 'View';

  @override
  String get ordFilterDrone => 'Drone delivery';

  @override
  String get recvDroneDelivery => 'Drone delivery';

  @override
  String get holderNameHint => 'JOHN SMITH';

  @override
  String techHomeScheduleNotFound(Object id) {
    return 'Inspection schedule #$id not found (it may have been deleted or belong to a locker you can\'t view).';
  }

  @override
  String techHomeLoadPartialFailed(Object details) {
    return 'Couldn\'t load all data: $details';
  }

  @override
  String get techHomeLogoutShiftTitle => 'Log out of shift';

  @override
  String get techHomeLogoutShiftConfirm =>
      'End your shift and log out of the locker technician account?';

  @override
  String get techHomeLockerTechnician => 'Locker technician';

  @override
  String get techHomePhoneNotSet => 'No phone number yet';

  @override
  String get techHomeLockerTechnicianRole =>
      'Locker technician (compartments & hardware)';

  @override
  String get techHomeStatReceived => 'Tickets taken';

  @override
  String get techHomeStatInProgress => 'In progress';

  @override
  String get techHomeQualityRatingLabel => 'Quality rating: ';

  @override
  String get techHomeNoRatingYet => 'No ratings yet';

  @override
  String get techHomeSlaPolicyLabel => 'SLA status: ';

  @override
  String get techHomeTechPhoneLabel => 'Technician phone: ';

  @override
  String get techHomeViewEditProfile => 'View & edit profile';

  @override
  String get techHomeSlaRestrictedTitle => 'New work restricted';

  @override
  String get techHomeSlaRestrictedBody =>
      'SLA policy: when your overdue tickets exceed the limit set by admins, you temporarily can\'t take new work. Go to the \"My work\" tab and finish your pending jobs.';

  @override
  String get techHomeViewMyWork => 'View my work';

  @override
  String get techHomeOpenTicket => 'Open ticket';

  @override
  String get techHomeBoxBackOnline => 'Compartment is back in service';

  @override
  String techHomeTicketLoadFailed(Object id) {
    return 'Couldn\'t load ticket RPT-$id';
  }

  @override
  String techHomeTicketAlreadyClosed(Object id) {
    return 'Ticket RPT-$id has been closed.';
  }

  @override
  String techHomeTicketHandledByOther(Object id, Object assignee) {
    return 'Ticket RPT-$id is being handled by $assignee — only the assignee can complete it.';
  }

  @override
  String techHomeTicketUnassignedTitle(Object id) {
    return 'Ticket RPT-$id is unassigned';
  }

  @override
  String get techHomeTicketUnassignedBody =>
      'This compartment/landing pad has an open incident ticket. Take the ticket, then do the acceptance (photos after repair) to bring it back into service.';

  @override
  String get techHomeClaimAndAccept => 'Take & accept';

  @override
  String get techHomeLockerNoLocation =>
      'This locker has no location for directions yet.';

  @override
  String get techHomeGreetingMorning => '☀️ Good morning';

  @override
  String get techHomeGreetingNoon => '🌤️ Good day';

  @override
  String get techHomeGreetingAfternoon => '🌅 Good afternoon';

  @override
  String get techHomeGreetingEvening => '🌙 Good evening';

  @override
  String techHomeSlaSuspended(Object count) {
    return 'SLA: Suspended ($count overdue)';
  }

  @override
  String techHomeSlaRestricted(Object count) {
    return 'SLA: Restricted ($count overdue)';
  }

  @override
  String techHomeSlaWarning(Object count) {
    return 'SLA: Warning ($count overdue)';
  }

  @override
  String techHomeSlaNormalWithCount(Object count) {
    return 'SLA: Normal ($count in progress)';
  }

  @override
  String get techHomeSlaNormal => 'SLA: Normal';

  @override
  String techHomeSlaUnknownWithOverdue(Object count) {
    return 'SLA: $count overdue · penalty level not loaded';
  }

  @override
  String get techHomeSlaUnknown => 'SLA: status not loaded';

  @override
  String get techHomeProfileAndEdit => 'Profile & edit';

  @override
  String get techHomeHudRoutine => 'Routine';

  @override
  String get techHomeHudStations => 'Stations';

  @override
  String get techHomeTabInspect => 'Inspect';

  @override
  String techHomeTabIncidents(Object count) {
    return 'Incidents ($count)';
  }

  @override
  String techHomeTabMyWork(Object count) {
    return 'My work ($count)';
  }

  @override
  String techHomeTabRoutine(Object count) {
    return 'Routine ($count)';
  }

  @override
  String techHomeTabIotDevices(Object count) {
    return 'IoT devices ($count)';
  }

  @override
  String techHomeTabParcelRecovery(Object count) {
    return 'Parcel recovery ($count)';
  }

  @override
  String techHomeRecoveryBannerTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dropped-parcel recovery tasks',
      one: '1 dropped-parcel recovery task',
    );
    return '$_temp0';
  }

  @override
  String get techHomeRecoveryBannerHint =>
      'Tap to open the \"Parcel recovery\" tab.';

  @override
  String get techHomePickLockerToInspect => 'Pick a locker to inspect';

  @override
  String get techHomeLockersLoadFailed => 'Couldn\'t load the locker list';

  @override
  String get techHomeNoLockers => 'No lockers yet';

  @override
  String techHomeLayoutLoadFailed(Object error) {
    return 'Couldn\'t load the locker layout: $error';
  }

  @override
  String get techHomeKioskPhysicalLayout => 'Kiosk station physical layout';

  @override
  String get techHomeTapBoxHint =>
      'Tap a compartment to report a fault, emergency-open it, or reopen it after repair.';

  @override
  String get techHomeWorkingWell => 'Working';

  @override
  String get techHomeDroneLandingPad => 'Drone landing pad';

  @override
  String techHomeTicketOpenPill(Object id) {
    return 'Ticket RPT-$id open';
  }

  @override
  String get techHomeLandingPadHint =>
      'Broken/Maintenance ⇒ opens a landing-pad ticket assigned to you. Back to \"Working\" with an open ticket ⇒ do the ticket acceptance (photos after repair).';

  @override
  String get techHomeLandingPadBackOnline => 'Landing pad is back in service';

  @override
  String techHomeLandingPadStatus(Object status) {
    return 'Landing pad: $status';
  }

  @override
  String techHomeLandingPadStatusTicketOpened(Object status) {
    return 'Landing pad: $status — an incident ticket was opened and assigned to you';
  }

  @override
  String get techHomeReasonLabel => 'Reason';

  @override
  String get techHomeLandingPadFaultHint =>
      'E.g. marker peeling, cracked pad surface...';

  @override
  String get techHomeLandingPadMaintenanceHint =>
      'E.g. cleaning, repainting the marker...';

  @override
  String get techHomeReasonRequired => 'Please enter a reason.';

  @override
  String get techHomeNoBoxesConfigured => 'No compartments configured yet.';

  @override
  String get techHomeXlColumn => 'XL suitcase column';

  @override
  String techHomeRowLabel(Object row) {
    return 'Row $row';
  }

  @override
  String get techHomeBoxHardwareTitle => 'Compartment hardware status';

  @override
  String techHomeNeedsAttentionCount(Object count) {
    return '$count need attention';
  }

  @override
  String get techHomeNoDoorSensorData =>
      'No door sensor data for this locker yet (the cabinet hasn\'t reported or the IoT service is off).';

  @override
  String techHomeDoorOpenNotOccupied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count compartments need a door check: OPEN while empty, or open longer than allowed (stuck or left open).',
      one:
          '1 compartment needs a door check: OPEN while empty, or open longer than allowed (stuck or left open).',
    );
    return '$_temp0';
  }

  @override
  String get techHomeNoDoorSignal => 'No door signal yet';

  @override
  String get techHomeDoorOpenCaps => 'Door OPEN';

  @override
  String techHomeReportedAt(Object time) {
    return 'Reported at $time';
  }

  @override
  String get techHomeControllerOnline => 'Controller: online';

  @override
  String get techHomeControllerOffline => 'Controller: disconnected';

  @override
  String techHomeReservedCount(Object count) {
    return 'Reserved: $count';
  }

  @override
  String techHomeOccupiedCount(Object count) {
    return 'Occupied: $count';
  }

  @override
  String get techHomeYourLocker => 'Your locker';

  @override
  String techHomeYourLockersSection(Object count) {
    return 'Your assigned lockers ($count)';
  }

  @override
  String techHomeAssignedTechBadge(Object name) {
    return 'Assigned tech: $name';
  }

  @override
  String get techHomeVisualCheckHint =>
      'Visually check each compartment and only report a fault once you\'ve confirmed a physical issue at the locker.';

  @override
  String get techHomeReportWholeLocker => 'Report whole-locker incident';

  @override
  String get techHomeOtherTechLockerHint =>
      'This locker is assigned to another technician — you can still report individual box faults if noticed on site.';

  @override
  String techHomeViewInstallationRecord(Object status) {
    return 'Installation dossier ($status)';
  }

  @override
  String get techHomeMaintainWholeLocker => 'Maintain locker';

  @override
  String techHomeMaintainLockerDefaultTitle(Object code) {
    return 'Maintenance for Kiosk $code';
  }

  @override
  String get techHomeLockerMaintenanceTitleHint =>
      'E.g. power servicing, door inspection, reader cleanup...';

  @override
  String get techHomeLockerIncidentTitleHint =>
      'E.g. kiosk screen won\'t turn on, power loss...';

  @override
  String techHomeScenePhotosOptional(Object max) {
    return 'On-site photos (optional, up to $max)';
  }

  @override
  String get techHomeBlockWholeLocker =>
      'Block whole locker (stop taking orders)';

  @override
  String get techHomeBlockWholeLockerHint =>
      'The locker goes into maintenance until the ticket is completed.';

  @override
  String get techHomeTitleAndDescRequired =>
      'Please enter a title and description.';

  @override
  String techHomeLockerTicketCreated(Object id, Object locker) {
    return 'Created ticket RPT-$id for $locker.';
  }

  @override
  String techHomeLockerTicketCreatedBlocked(Object id, Object locker) {
    return 'Created ticket RPT-$id for $locker — the locker has stopped taking orders.';
  }

  @override
  String techHomeScheduleCreated(Object id, Object locker) {
    return 'Created maintenance ticket #$id for $locker.';
  }

  @override
  String techHomeScheduleCreatedBlocked(Object id, Object locker) {
    return 'Created maintenance ticket #$id for $locker — the locker is paused until inspection passes.';
  }

  @override
  String get techHomeScheduleOneTime => 'One-time maintenance';

  @override
  String techHomeLockerIncidentSent(Object locker) {
    return 'Incident report sent for $locker.';
  }

  @override
  String get techHomeTotalBoxes => 'Total';

  @override
  String get techHomeFaultyBoxes => 'Faulty';

  @override
  String get techHomeXlTallBay => 'XL tall bay';

  @override
  String techHomeFixedAcceptTicket(Object id) {
    return 'Fixed — accept ticket RPT-$id';
  }

  @override
  String get techHomeFixedReopenBox => 'Fixed — reopen compartment';

  @override
  String get techHomeConfirmBoxFaulty => 'Confirm compartment faulty (lock it)';

  @override
  String techHomeViewTicketToCheck(Object id) {
    return 'View ticket RPT-$id to check';
  }

  @override
  String get techHomeFinishCleaning => 'Finish cleaning';

  @override
  String get techHomeRestoreBox => 'Restore compartment';

  @override
  String get techHomeReportBoxFault => 'Report compartment fault';

  @override
  String get techHomeTakeBoxOutOfService => 'Take compartment out of service';

  @override
  String get techHomeMarkCleaning => 'Mark as cleaning';

  @override
  String get techHomeBoxCleaning => 'Compartment is being cleaned';

  @override
  String get techHomeEmergencyOpen => 'Emergency open';

  @override
  String techHomeBoxNumberWithType(Object number, Object type) {
    return 'Compartment #$number · $type';
  }

  @override
  String techHomeStatusLine(Object status) {
    return 'Status: $status';
  }

  @override
  String get techHomeDefaultFaultReason => 'Broken lock';

  @override
  String techHomeReportBoxFaultTitle(Object number) {
    return 'Report fault: compartment #$number';
  }

  @override
  String get techHomeFaultReasonLabel => 'Fault reason';

  @override
  String get techHomeFaultReasonRequired => 'Please enter the fault reason.';

  @override
  String get techHomeReportFaultAction => 'Report fault';

  @override
  String get techHomeBoxFaultReported => 'Compartment fault reported';

  @override
  String techHomeBoxFaultReportedWithPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compartment fault reported with $count photos',
      one: 'Compartment fault reported with 1 photo',
    );
    return '$_temp0';
  }

  @override
  String techHomeOutOfServiceTitle(Object number) {
    return 'Take compartment #$number out of service';
  }

  @override
  String get techHomeOutOfServiceHint =>
      'The compartment won\'t be assigned to customers until it\'s restored.';

  @override
  String get techHomeReasonOptionalLabel => 'Reason (optional)';

  @override
  String get techHomeBoxOutOfServiceDone => 'Compartment taken out of service';

  @override
  String get techHomeHardwareAlertsTitle =>
      'Hardware alerts (doors open unexpectedly)';

  @override
  String techHomeDoorOpenEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count compartments have their doors OPEN abnormally — empty, or open longer than allowed (stuck or left open).',
      one:
          '1 compartment has its door OPEN abnormally — empty, or open longer than allowed (stuck or left open).',
    );
    return '$_temp0';
  }

  @override
  String techHomeAnomalyBoxTitle(Object locker, Object number, Object type) {
    return '$locker · Compartment #$number ($type)';
  }

  @override
  String techHomeDoorOpenReportedAt(Object time) {
    return 'Door OPEN · reported at $time';
  }

  @override
  String get techHomeDoorOpenShort => 'Door OPEN';

  @override
  String techHomeDoorLeftOpenSince(Object time) {
    return 'Door OPEN too long · open since $time';
  }

  @override
  String techHomeAllWithCount(Object count) {
    return 'All ($count)';
  }

  @override
  String techHomeMyLockersWithCount(Object count) {
    return 'My lockers ($count)';
  }

  @override
  String get techHomeFilterAllStatuses => 'All statuses';

  @override
  String get techHomeFilterUnclaimed => 'Unclaimed';

  @override
  String get techHomeFilterInProgress => 'In progress';

  @override
  String get techHomeNoAssignedLockers =>
      'You haven\'t been assigned any lockers — new tickets go to all locker technicians.';

  @override
  String techHomeAssignedLockersBanner(int count, Object names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You\'re in charge of $count lockers: $names. New tickets at these lockers are routed straight to you.',
      one:
          'You\'re in charge of 1 locker: $names. New tickets there are routed straight to you.',
    );
    return '$_temp0';
  }

  @override
  String get techHomePhysicalFaultsTitle => 'Compartments with physical faults';

  @override
  String techHomeLockerBoxTitle(Object locker, Object number) {
    return '$locker · Compartment #$number';
  }

  @override
  String get techHomeUnknownReason => 'Unknown reason';

  @override
  String techHomeFixedWithTicket(Object id) {
    return 'Fixed · ticket RPT-$id';
  }

  @override
  String get techHomeFixed => 'Fixed';

  @override
  String techHomeRoutedTicketsTitle(Object count) {
    return 'Tickets waiting for you ($count)';
  }

  @override
  String get techHomeNoRoutedTickets => 'No tickets waiting for you';

  @override
  String get techHomeNoRoutedTicketsHint =>
      'Your lockers have no new incidents.';

  @override
  String techHomeSystemWideTickets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'SYSTEM-WIDE: $count KIOSK INCIDENT TICKETS',
      one: 'SYSTEM-WIDE: 1 KIOSK INCIDENT TICKET',
    );
    return '$_temp0';
  }

  @override
  String techHomeCountUnclaimed(Object count) {
    return '$count unclaimed';
  }

  @override
  String techHomeCountInProgress(Object count) {
    return '$count in progress';
  }

  @override
  String techHomeCountDone(Object count) {
    return '$count done';
  }

  @override
  String techHomeIncidentsAwaitingTech(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count incidents waiting for a technician to take them',
      one: '1 incident waiting for a technician to take it',
    );
    return '$_temp0';
  }

  @override
  String get techHomeIncidentsAwaitingTitle => 'Incidents awaiting pickup';

  @override
  String get techHomeBeingHandledTitle => 'Being handled';

  @override
  String get techHomeRecentlyDoneTitle => 'Recently completed';

  @override
  String get techHomeNoIncidents => 'No incidents';

  @override
  String get techHomeNoIncidentsHint =>
      'No incident tickets or faulty compartments in the system.';

  @override
  String get techHomeShiftOverview => 'Shift overview';

  @override
  String get techHomeMetricReceived => 'Tickets\ntaken';

  @override
  String get techHomeMetricInProgress => 'In\nprogress';

  @override
  String get techHomeMetricDone => 'Tickets\ndone';

  @override
  String get techHomeMetricSlaOverdue => 'SLA\noverdue';

  @override
  String techHomeYourRating(Object rating) {
    return 'Your rating: $rating';
  }

  @override
  String get techHomeNoCustomerRatings =>
      'No customer ratings yet for the tickets you\'ve handled.';

  @override
  String get techHomeStandardProcedure =>
      'Standard procedure: check the locker location, take the ticket, go to the right compartment, take acceptance photos, then complete to clear the fault.';

  @override
  String get techHomeSlaCardRestricted => 'Restricted from taking new work';

  @override
  String get techHomeSlaCardWarning => 'SLA time violation warning';

  @override
  String get techHomeSlaCardSuspended => 'Account suspended';

  @override
  String get techHomeSlaCardNormal => 'Technician record in good standing';

  @override
  String get techHomeSlaCardUnknown => 'Couldn\'t load SLA status';

  @override
  String get techHomeSlaPullToReload =>
      'Pull down to reload the penalty status from the server.';

  @override
  String techHomeCompletedCount(Object count) {
    return 'Completed: $count';
  }

  @override
  String techHomeInProgressCount(Object count) {
    return 'In progress: $count';
  }

  @override
  String techHomeSlaOverdueCount(Object count) {
    return 'SLA overdue: $count';
  }

  @override
  String get techHomeNoWorkYet => 'You haven\'t taken any work yet';

  @override
  String get techHomeNoWorkYetHint =>
      'Go to the \"Incidents\" tab to browse and take new work.';

  @override
  String techHomeActiveIncidentsTitle(Object count) {
    return 'Incidents in progress ($count)';
  }

  @override
  String techHomeCompletedHistoryTitle(Object count) {
    return 'Completed history ($count)';
  }

  @override
  String get techHomeScheduleIntro =>
      'Kiosk routine inspection schedules are created by admins and assigned to technicians. When one is due, tap \"Inspect\" and rate each item: all pass ⇒ moved to the next cycle; any fail ⇒ the system opens a ticket assigned to you and the due date only moves once the ticket is completed.';

  @override
  String techHomeMineWithCount(Object count) {
    return 'Mine ($count)';
  }

  @override
  String techHomeAnyDueWithCount(Object count) {
    return 'Any due date ($count)';
  }

  @override
  String techHomeDueWithCount(Object count) {
    return 'Due ($count)';
  }

  @override
  String techHomeUpcomingWithCount(Object count) {
    return 'Upcoming ($count)';
  }

  @override
  String get techHomeNoDueSchedules => 'No Kiosk inspections due';

  @override
  String get techHomeNoUpcomingSchedules => 'No upcoming Kiosk inspections';

  @override
  String get techHomeNoAssignedSchedules =>
      'You haven\'t been assigned any inspection schedules';

  @override
  String get techHomeNoSchedulesAtAll =>
      'No Kiosk routine inspection plans yet';

  @override
  String get techHomeNoAssignedSchedulesHint =>
      'Choose \"All\" to see other technicians\' schedules.';

  @override
  String get techHomeNoSchedulesHint =>
      'All Kiosk devices are within their normal maintenance cycle.';

  @override
  String techHomeOverdueByDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Overdue by $days days',
      one: 'Overdue by 1 day',
    );
    return '$_temp0';
  }

  @override
  String get techHomeDueToday => 'Due today';

  @override
  String techHomeDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Due in $days days',
      one: 'Due in 1 day',
    );
    return '$_temp0';
  }

  @override
  String techHomeLastFailedCompleteTicket(Object id) {
    return 'Last inspection failed — complete ticket RPT-$id before inspecting again.';
  }

  @override
  String get techHomeScheduleOwnedByOther =>
      'This schedule belongs to another technician.';

  @override
  String get techHomeRoutineScheduleDefault => 'Routine inspection';

  @override
  String get techHomeDueBadge => 'Due';

  @override
  String techHomeDueAt(Object date) {
    return 'Due: $date';
  }

  @override
  String techHomeCycleEveryDays(Object days) {
    return 'Cycle: every $days days';
  }

  @override
  String get techHomeAssignedBadge => 'Assigned';

  @override
  String techHomeLastFailedBanner(Object id) {
    return 'Last inspection FAILED · Complete ticket RPT-$id before inspecting again';
  }

  @override
  String techHomeHandleTicket(Object id) {
    return 'Handle ticket RPT-$id';
  }

  @override
  String get techHomeInspectAction => 'Inspect';

  @override
  String techHomeInspectionFailedTicket(Object id) {
    return 'Inspection FAILED — ticket RPT-$id was opened and assigned to you. The next due date only moves once the ticket is completed.';
  }

  @override
  String get techHomeKioskLocker => 'Kiosk locker';

  @override
  String techHomeInspectionFailedRecorded(Object title) {
    return 'Recorded FAIL for \"$title\".';
  }

  @override
  String techHomeInspectionPassedRecorded(Object title) {
    return 'Recorded PASS for \"$title\".';
  }

  @override
  String techHomeInspectionPassedNextDue(Object title, Object date) {
    return 'Recorded PASS for \"$title\" — next due $date.';
  }

  @override
  String get techHomeViewWork => 'View work';

  @override
  String get techHomeSlaExtendAssigneeOnly =>
      'Only the assigned technician can extend the SLA.';

  @override
  String techHomeSlaExtendLimitReached(Object id, Object used, Object max) {
    return 'Ticket RPT-$id has been extended $used/$max times — contact an admin if you need more time.';
  }

  @override
  String techHomeSlaExtended(Object id) {
    return 'Extended the SLA of ticket RPT-$id';
  }

  @override
  String techHomeSlaExtendedNewDue(Object id, Object due) {
    return 'Extended the SLA of ticket RPT-$id — new due $due';
  }

  @override
  String techHomeReleaseTicketTitle(Object id) {
    return 'Release ticket RPT-$id';
  }

  @override
  String get techHomeReleaseTicketHint =>
      'The ticket goes back to the queue for another technician; the reason is written to the ticket log.';

  @override
  String get techHomeReleaseReasonLabel => 'Reason for releasing (required)';

  @override
  String get techHomeReleaseReasonHint =>
      'E.g. parts not in stock, shift change...';

  @override
  String get techHomeReleaseReasonRequired =>
      'Please enter the reason for releasing the ticket.';

  @override
  String get techHomeReleaseTicketAction => 'Release ticket';

  @override
  String techHomeTicketReleased(Object id) {
    return 'Ticket RPT-$id returned to the queue.';
  }

  @override
  String techHomeRejectIncidentTitle(Object id) {
    return 'Reject incident RPT-$id';
  }

  @override
  String get techHomeRejectIncidentHint =>
      'Use this when you\'ve checked at the locker and the compartment works normally. The ticket is closed, the compartment goes back into service and the feedback below is sent to the reporter.';

  @override
  String get techHomeReporterFeedbackLabel =>
      'Feedback to the reporter (required)';

  @override
  String get techHomeReporterFeedbackHint =>
      'E.g. opened/closed the compartment 3 times, the door and lock work normally.';

  @override
  String get techHomeReporterFeedbackRequired =>
      'Please write feedback for the reporter.';

  @override
  String get techHomeRejectPhotosLabel => 'On-site photos';

  @override
  String get techHomeCloseAndReply => 'Close ticket & reply';

  @override
  String techHomeTicketRejectedDone(Object id) {
    return 'Closed ticket RPT-$id and sent feedback to the reporter.';
  }

  @override
  String techHomeDevicesLoadFailed(Object error) {
    return 'Couldn\'t load the device list: $error';
  }

  @override
  String get techHomeIotDevices => 'IoT devices';

  @override
  String get techHomeNoDevices => 'No devices';

  @override
  String get techHomeNoDevicesHint =>
      'No controllers are attached to your lockers yet.';

  @override
  String techHomeDeviceNumber(Object id) {
    return 'Device #$id';
  }

  @override
  String techHomeLastSignal(Object time) {
    return 'Last signal: $time';
  }

  @override
  String get techHomeNoSignalYet => 'No signal received yet';

  @override
  String get techHomeDevicesHint =>
      'Status is computed by the server from the device\'s latest signal. Tap a device to view its log or restart the controller.';

  @override
  String get techHomeLandingPadPill => 'Landing pad';

  @override
  String get techHomeLockerLevelPill => 'Locker-level';

  @override
  String get techHomeBlocksLockerPill => 'Whole locker blocked';

  @override
  String techHomeFromRoutineInspection(Object id) {
    return 'From routine inspection · SCH-$id';
  }

  @override
  String get techHomeNewBadge => 'NEW';

  @override
  String techHomeLockerBoxShort(Object locker, Object box) {
    return '$locker · Compartment $box';
  }

  @override
  String get techHomeClaimSuccess => 'Ticket taken';

  @override
  String get techHomeClaimAction => 'Take';

  @override
  String get techHomeNoExtensionsLeft => 'No extensions left';

  @override
  String get techHomeAddPhotosShort => 'Photos (+)';

  @override
  String get techHomeAcceptanceAction => 'Acceptance';

  @override
  String techHomeTicketJustUpdated(Object id) {
    return 'Ticket RPT-$id was just updated.';
  }

  @override
  String techHomeSlaExtendedHours(Object hours) {
    return 'SLA extended (+$hours h)';
  }

  @override
  String techHomeOverdueAfterExtension(Object hours) {
    return 'Overdue (after +$hours h extension)';
  }

  @override
  String get techHomeSlaOverdueBadge => 'SLA overdue';

  @override
  String techHomeAssigneeYou(Object name) {
    return '$name (you)';
  }

  @override
  String techHomeSlaDueAt(Object time) {
    return 'SLA due: $time';
  }

  @override
  String techHomeExtensionReason(Object reason) {
    return 'Extension reason: $reason';
  }

  @override
  String get techHomeCustomerComplaint => 'Customer\'s report:';

  @override
  String get techHomeCustomerScenePhotos => 'On-site photos from the customer';

  @override
  String get techHomeClaimNow => 'Take it now';

  @override
  String get techHomeInspectAndLockBox =>
      'Check compartment & lock incident at Kiosk';

  @override
  String get techHomeAcceptAndComplete => 'Accept & complete';

  @override
  String get techHomeNotAsDescribed =>
      'Not as described — close ticket & reply';

  @override
  String get techHomeReleaseToQueue => 'Return ticket to the queue';

  @override
  String techHomeTicketHandledByName(Object assignee) {
    return 'This ticket is being handled by $assignee — only the assignee can complete it.';
  }

  @override
  String get techHomeTicketBeingHandled => 'This ticket is being handled.';

  @override
  String get techHomeTicketNoKiosk =>
      'This incident ticket isn\'t linked to any Kiosk station.';

  @override
  String get techHomeBoxIncidentResolved =>
      'Compartment status updated and incident resolved!';

  @override
  String get techHomeScenePhotosSaved => 'On-site confirmation photos saved';

  @override
  String techHomeOpenForDays(Object count) {
    return 'Open ${count}d';
  }

  @override
  String techHomeOpenForHours(Object count) {
    return 'Open ${count}h';
  }

  @override
  String techHomeOpenForMinutes(Object count) {
    return 'Open ${count}m';
  }

  @override
  String get techHomeJustOpened => 'Just opened';

  @override
  String get techHomeMarkDeviceErrorTitle => 'Mark device as faulty';

  @override
  String get techHomeMarkDeviceOfflineTitle => 'Mark device as disconnected';

  @override
  String techHomeMarkDeviceErrorBody(Object device) {
    return 'Device \"$device\" will be marked as faulty until the controller sends a signal again. Continue?';
  }

  @override
  String techHomeMarkDeviceOfflineBody(Object device) {
    return 'Device \"$device\" will be marked as disconnected until the controller sends a signal again. Continue?';
  }

  @override
  String get techHomeMarkAction => 'Mark';

  @override
  String get techHomeDeviceMarkedError => 'Device marked as faulty.';

  @override
  String get techHomeDeviceMarkedOffline => 'Device marked as disconnected.';

  @override
  String get techHomeRestartControllerTitle => 'Restart controller';

  @override
  String techHomeRestartControllerBody(Object device) {
    return 'Controller \"$device\" will restart the locker control process (not the machine). Compartments can\'t be opened in the meantime. Continue?';
  }

  @override
  String get techHomeRestartAction => 'Restart';

  @override
  String get techHomeDeviceIdLabel => 'Device ID';

  @override
  String get techHomeLastSignalLabel => 'Last signal';

  @override
  String get techHomeNoSignalShort => 'No signal yet';

  @override
  String get techHomeConnectionLabel => 'Connection';

  @override
  String techHomeDeviceLoadFailed(Object error) {
    return 'Couldn\'t load the device: $error';
  }

  @override
  String get techHomeDeviceStatusHint =>
      'Status is computed by the server from the latest signal; only mark it manually when you\'re sure the device is disconnected or broken.';

  @override
  String get techHomeWaitingForLocker => 'Waiting for the locker to respond...';

  @override
  String get techHomeMarkOffline => 'Mark disconnected';

  @override
  String get techHomeMarkError => 'Mark faulty';

  @override
  String get techHomeActivityLog => 'Activity log';

  @override
  String techHomeLogLoadFailed(Object error) {
    return 'Couldn\'t load the log: $error';
  }

  @override
  String get techHomeNoLogsYet => 'No log entries yet.';

  @override
  String get techHomeQuickChipInspectScene => '📸 Inspected the site';

  @override
  String get techHomeQuickChipReplacePart => '🔧 Replaced a part';

  @override
  String get techHomeQuickChipCheckPowerBoard => '⚡ Checked the power board';

  @override
  String get techHomeQuickChipCleanBox => '🧹 Cleaned the compartment';

  @override
  String get techHomeQuickChipAdjustLatch => '🚪 Adjusted latch & bolt';

  @override
  String get techHomeTechLogTitle => 'Technician log & history:';

  @override
  String techHomeTechLogLoadFailed(Object error) {
    return 'Couldn\'t load the work log: $error';
  }

  @override
  String get techHomeNoTechLogsHint =>
      'No work notes yet. \"Check compartment & lock incident\" or \"Acceptance\" actions are saved here automatically.';

  @override
  String techHomeTechNumber(Object id) {
    return 'Tech #$id';
  }

  @override
  String techHomeLogViewerTitle(Object time) {
    return 'Log · $time';
  }

  @override
  String get techHomeAddLogStep => 'Add a work step / quick note...';

  @override
  String get techHomeLogNoteHint => 'Enter a work note...';

  @override
  String get techHomeQuickNoteReplacedLock =>
      'Replaced the electronic lock part';

  @override
  String get techHomeQuickNoteAdjustedHinge =>
      'Adjusted the compartment door bolt & hinge';

  @override
  String get techHomeQuickNoteCheckedBoard =>
      'Checked the control board & power';

  @override
  String get techHomeQuickNoteCleanedTested =>
      'Cleaned, tested open/close 3 times';

  @override
  String get techHomeBoxNotInLayout =>
      'Compartment not found in the locker layout.';

  @override
  String get techHomeBoxHoldsOrderNoTest =>
      'The compartment holds a customer\'s items/order — no test open.';

  @override
  String techHomeBoxCheckFailed(Object error) {
    return 'Couldn\'t check the compartment ($error).';
  }

  @override
  String get techHomeAfterPhotoRequired =>
      'Please take at least 1 after-repair photo for the acceptance.';

  @override
  String techHomeBoxLabelLower(Object number) {
    return 'compartment #$number';
  }

  @override
  String get techHomeLandingPadRestored =>
      'The landing pad is back in service.';

  @override
  String get techHomeLockerRestored => 'The locker is back in service.';

  @override
  String techHomeBoxRestoredTestOpened(Object box) {
    return 'The compartment is back in service; test-open command sent to $box.';
  }

  @override
  String get techHomeBoxRestored => 'The compartment is back in service.';

  @override
  String techHomeResolvedWithRestored(Object restored) {
    return 'Incident accepted and completed! $restored';
  }

  @override
  String techHomeResolvedTestOpenFailed(Object box, Object error) {
    return 'Incident accepted and completed, but couldn\'t test-open $box: $error';
  }

  @override
  String get techHomeRequiredBadge => 'Required';

  @override
  String techHomeIncidentRpt(Object id) {
    return 'Incident RPT-$id';
  }

  @override
  String get techHomeResolveSheetTitle => 'Repair acceptance';

  @override
  String techHomeResolveSheetSubtitleWithBox(
    Object locker,
    Object box,
    Object id,
    Object title,
  ) {
    return '$locker · Compartment $box · RPT-$id · $title';
  }

  @override
  String get techHomeScenePhotosBeforeAfter =>
      'On-site photos (before & after repair)';

  @override
  String get techHomeBeforeRepair => 'Before repair';

  @override
  String techHomeExistingScenePhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count on-site / reporter photos for comparison',
      one: '1 on-site / reporter photo for comparison',
    );
    return '$_temp0';
  }

  @override
  String get techHomeBeforeRepairOptional =>
      'Optional · saved as on-site confirmation photos';

  @override
  String get techHomeScenePhotosBeforeRepair => 'On-site photos before repair';

  @override
  String get techHomeTakeMorePhotos => 'Take more photos';

  @override
  String get techHomeDuringRepair => 'During repair';

  @override
  String get techHomeDuringRepairHint =>
      'Photos of the technical work, part replacement (optional)';

  @override
  String get techHomeTakeRepairPhotos => 'Take repair photos';

  @override
  String get techHomeAfterRepair => 'After repair';

  @override
  String get techHomeAcceptancePhotoRequired =>
      'Acceptance photos — at least 1 required';

  @override
  String get techHomeAcceptancePhotoOptional => 'Acceptance photos (optional)';

  @override
  String get techHomeTechNotesTitle => 'Technical notes & parts';

  @override
  String get techHomeTechNotesHint =>
      'Describe the replaced parts and the steps taken...';

  @override
  String get techHomeCheckingTestOpen =>
      'Checking the compartment before allowing a test open...';

  @override
  String get techHomeTestOpenAfterRepair => 'Test-open after repair';

  @override
  String techHomeTestOpenHintWithBox(Object box) {
    return 'After completing the ticket, send an open command to compartment #$box to check the latch.';
  }

  @override
  String get techHomeTestOpenHint =>
      'After completing the ticket, send an open command to the compartment to check the latch.';

  @override
  String techHomeTestOpenNotSuggested(Object reason) {
    return 'Test open not suggested: $reason';
  }

  @override
  String get techHomeSavingAcceptance => 'Saving acceptance...';

  @override
  String get techHomeConfirmAndCompleteRepair => 'Confirm & complete repair';

  @override
  String get techHomeScenePhotoRequired =>
      'Please take at least 1 on-site photo.';

  @override
  String get techHomeSceneConfirmTitle => 'On-site confirmation';

  @override
  String get techHomeSceneConfirmHint =>
      'Photograph the compartment\'s condition as soon as you arrive (door, lock, board...). Photos are saved to the ticket as pre-repair evidence.';

  @override
  String get techHomeSceneNoteHint => 'Condition note (optional)...';

  @override
  String techHomeCapturedScenePhotos(Object count) {
    return 'On-site photos captured by technician ($count):';
  }

  @override
  String get techHomeTakeMoreScenePhotos =>
      'Take more on-site photos (optional):';

  @override
  String get techHomeSaveScenePhotos => 'Save on-site photos';

  @override
  String get techHomeCustomerShort => 'Customer';

  @override
  String techHomeOpenBoxError(Object error) {
    return 'Couldn\'t open the compartment: $error';
  }

  @override
  String get techHomeInvalidTicket => 'Invalid ticket.';

  @override
  String get techHomeBoxIncidentSheetTitle =>
      'Check compartment & resolve incident';

  @override
  String get techHomeStep1PickBox =>
      '1. Pick the faulty compartment at the Kiosk:';

  @override
  String techHomeBoxIncidentOnlyReportedBox(Object number) {
    return 'The ticket reports box #$number, so only this box can be checked and opened here. To test other boxes, use the Inspect tab.';
  }

  @override
  String get techHomeKioskNoBoxes => 'This Kiosk has no compartment list yet.';

  @override
  String techHomeOrderLookupFailed(Object error) {
    return 'Couldn\'t look up the order in this compartment ($error). Check it in person (emergency open) before choosing an option — for now you can only lock the compartment.';
  }

  @override
  String get techHomeEmergencyOpenShort => 'Emergency open';

  @override
  String get techHomeBoxHasCustomerItems => 'COMPARTMENT HOLDS CUSTOMER ITEMS!';

  @override
  String techHomeActiveOrderLine(Object code, Object customer) {
    return 'Order: $code · Customer: $customer';
  }

  @override
  String get techHomeBoxNoActiveOrder => 'NO ACTIVE ORDER IN THIS COMPARTMENT';

  @override
  String get techHomeBoxNoActiveOrderHint =>
      'No order was found in this compartment. The customer may have already collected the items, a sensor may be stuck, or the wrong compartment was reported. Emergency-open it to check in person.';

  @override
  String get techHomeBoxCurrentlyEmpty =>
      'The compartment is empty (nothing inside)';

  @override
  String get techHomeStep2PickGoodsOption =>
      '2. Choose how to handle the items in the compartment:';

  @override
  String get techHomeStep2PickOption => '2. Choose a resolution:';

  @override
  String get techHomeOptionRelocateTitle =>
      'Move to a new empty compartment (Recommended)';

  @override
  String get techHomeOptionRelocateHint =>
      'Move the items to another empty compartment at the same Kiosk, issue a new PIN to the customer & lock the old compartment.';

  @override
  String get techHomeNoFreeBoxes =>
      '⚠️ This Kiosk has no empty compartments left! Choose direct handover or seal instead.';

  @override
  String get techHomePickTargetBox => 'Choose the target empty compartment';

  @override
  String techHomeTargetBoxOption(Object number, Object type) {
    return 'Compartment #$number ($type)';
  }

  @override
  String get techHomeOptionHandoverTitle =>
      'Customer present - Hand over directly';

  @override
  String get techHomeOptionHandoverHint =>
      'The customer is at the station and takes the items directly; complete the order & lock the old compartment.';

  @override
  String get techHomeHandoverCodeLabel =>
      '6-digit PIN or order QR code (required)';

  @override
  String get techHomeHandoverCodeHint =>
      'The customer reads/shows the pickup code to confirm the handover';

  @override
  String get techHomeOptionHubTitle => 'Kiosk full - Seal and take to Hub';

  @override
  String get techHomeOptionHubHint =>
      'Pack the items in a seal bag, scan the seal code, take it to the Hub for storage & lock the old compartment.';

  @override
  String get techHomeSealCodeLabel => 'Seal code (required)';

  @override
  String get techHomeSealCodeHint =>
      'Enter the code printed on the seal bag exactly';

  @override
  String get techHomeOptionQuickFixKeepTitle =>
      'Check & fix on site (don\'t move items)';

  @override
  String get techHomeOptionQuickFixKeepHint =>
      'Check the sensor, close the door firmly or help the customer on site without moving the items.';

  @override
  String get techHomeOptionQuickFixTitle => 'Check & fix on site (Recommended)';

  @override
  String get techHomeOptionQuickFixHint =>
      'Physical check (sensor, latch, cleaning). If the user reported by mistake or a minor issue is already fixed, no need to lock the compartment.';

  @override
  String get techHomeOptionLockFaultTitle =>
      'Confirm hardware fault & lock for maintenance (FAULT)';

  @override
  String get techHomeOptionLockFaultHint =>
      'Needs replacement parts or deep maintenance. The compartment is suspended so a technician can repair it.';

  @override
  String get techHomeLockForMaintenance =>
      'Lock compartment for maintenance (Status: FAULT)';

  @override
  String get techHomeKeepActiveWithGoods =>
      'Keep compartment active (holding customer items)';

  @override
  String get techHomeKeepActiveNormal =>
      'Keep compartment active as normal (AVAILABLE)';

  @override
  String get techHomeLockOnlyHint =>
      'The maintenance lock (FAULT) option always locks the compartment for servicing. If you don\'t need to lock it, choose \"Check & fix on site\".';

  @override
  String get techHomeLockedHint =>
      'The compartment will be suspended and won\'t take new orders until the repair is completed.';

  @override
  String get techHomeNotLockedWithGoodsHint =>
      'The compartment isn\'t locked. The customer\'s items stay safely inside and it won\'t be returned to empty.';

  @override
  String get techHomeNotLockedHint =>
      'The compartment isn\'t locked. Suitable when the customer reported by mistake or the issue was fixed on site.';

  @override
  String get techHomeStep3ReasonNotes => '3. Reason & work notes:';

  @override
  String get techHomeSystemRecordedIncident =>
      'Compartment incident recorded by the system';

  @override
  String get techHomeFailedInspectionContent =>
      'Failed routine inspection details:';

  @override
  String get techHomeCustomerReportedReason => 'Customer\'s reported reason:';

  @override
  String get techHomeTechFieldNotesLabel =>
      'Technician\'s on-site notes (separate):';

  @override
  String get techHomeTechFieldNotesHint =>
      'Enter what you found and your assessment...';

  @override
  String get techHomeStep4ScenePhotos =>
      '4. On-site / comparison photos (technician check):';

  @override
  String techHomeExistingScenePhotosColon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count on-site / reporter photos for comparison:',
      one: '1 on-site / reporter photo for comparison:',
    );
    return '$_temp0';
  }

  @override
  String get techHomeComparisonScenePhotos => 'On-site comparison photos';

  @override
  String get techHomeStep5RepairPhotos => '5. Repair progress photos:';

  @override
  String get techHomeStep5RepairPhotosHint =>
      'Photograph part removal/installation, technical work, sensor checks or item handling:';

  @override
  String techHomeExistingRepairPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repair progress photos:',
      one: '1 repair progress photo:',
    );
    return '$_temp0';
  }

  @override
  String get techHomeTakeMoreRepairPhotos =>
      'Take more repair photos (optional):';

  @override
  String get techHomeUpdating => 'Updating...';

  @override
  String get techHomeConfirmAndUpdate => 'Confirm & update system';

  @override
  String get techHomeCellTypeStandard => 'Standard';

  @override
  String get techHomeForceOpenReasonForgotPin =>
      'Customer forgot the PIN / can\'t be reached';

  @override
  String get techHomeForceOpenReasonJammed =>
      'Door mechanically stuck / magnetic latch fault';

  @override
  String get techHomeForceOpenReasonTicketCheck =>
      'Compartment check while handling an incident ticket';

  @override
  String get techHomeForceOpenReasonManagement =>
      'Check requested by management';

  @override
  String get techHomeForceOpenReasonEmergency =>
      'Emergency / suspected leak or foreign object';

  @override
  String get techHomeForceOpenReasonOther => 'Other reason…';

  @override
  String techHomeForceOpenSent(Object box) {
    return 'Emergency open command sent to $box.';
  }

  @override
  String techHomeForceOpenConfirmed(Object box) {
    return 'The locker confirmed $box is open.';
  }

  @override
  String techHomeForceOpenTitle(Object box) {
    return 'Emergency open $box';
  }

  @override
  String techHomeForceOpenHintWithTicket(Object id) {
    return 'The compartment is opened with a Master command and written to the access log. The reason, note and photos are saved to the log of ticket RPT-$id.';
  }

  @override
  String get techHomeForceOpenHint =>
      'The compartment is opened with a Master command and written to the access log with the reason.';

  @override
  String get techHomeForceOpenReasonLabel =>
      'Reason for intervention (required):';

  @override
  String get techHomeEnterReason => 'Enter a reason';

  @override
  String get techHomeNoteOptional => 'Note (optional)';

  @override
  String get techHomeForceOpenReasonRequired =>
      'Please enter the reason for the emergency open.';

  @override
  String get techHomeConfirmOpen => 'Confirm open';

  @override
  String get techHomeSlaReasonWaitingParts => 'Waiting for replacement parts';

  @override
  String get techHomeSlaReasonDeepCircuitCheck =>
      'Circuit needs an in-depth check';

  @override
  String get techHomeSlaReasonHardToReach => 'Locker hard to access';

  @override
  String get techHomeSlaReasonBuildingOps =>
      'Coordinating with building operations';

  @override
  String get techHomeSlaReasonRequired =>
      'Please enter the reason for the SLA extension.';

  @override
  String techHomeMaxExtensionsPerTicket(Object count) {
    return 'Max $count times per ticket';
  }

  @override
  String techHomeExtendSlaTitle(Object id) {
    return 'Extend SLA of ticket RPT-$id';
  }

  @override
  String get techHomeCurrentDueLabel => 'Current due:';

  @override
  String get techHomeNewDueLabel => 'New due (estimated):';

  @override
  String get techHomePickExtensionHours => 'Choose extension time:';

  @override
  String techHomePickExtensionHoursCapped(Object hours) {
    return 'Choose extension time (max $hours h each):';
  }

  @override
  String techHomePlusHours(Object hours) {
    return '+$hours h';
  }

  @override
  String get techHomeExtensionReasonLabel => 'Extension reason (required):';

  @override
  String get techHomeExtensionReasonHint => 'Enter why you need more time...';

  @override
  String get techHomeConfirmExtendSla => 'Confirm SLA extension';

  @override
  String get techHomeDeletePhotoTitle => 'Delete this photo?';

  @override
  String techHomeDeletePhotoBody(Object stage, Object id) {
    return '$stage will be removed from ticket RPT-$id.';
  }

  @override
  String get techHomePhotoDeleted => 'Photo removed from the ticket.';

  @override
  String techHomeTicketPhotosLoadFailed(Object error) {
    return 'Couldn\'t load the ticket photos: $error';
  }

  @override
  String techHomeYourAttachedPhotos(Object count) {
    return 'Your attached photos ($count) — tap ✕ to delete a wrong upload';
  }

  @override
  String get techHomeStageOnSite => 'On site';

  @override
  String get techHomeStageRepairing => 'Repairing';

  @override
  String techHomeSlaRemainingExtended(Object time, Object hours) {
    return '$time left (+${hours}h)';
  }

  @override
  String techHomeSlaRemaining(Object time) {
    return '$time left';
  }

  @override
  String techHomeSlaOverdueByExtended(Object time, Object hours) {
    return 'Overdue $time (+${hours}h)';
  }

  @override
  String techHomeSlaOverdueBy(Object time) {
    return 'Overdue $time';
  }

  @override
  String techHomeTechName(Object name) {
    return 'Tech $name';
  }

  @override
  String get techUiRestartUnconfirmed =>
      'Restart command sent, but the server hasn\'t confirmed it yet — check the device status in a few minutes.';

  @override
  String get techUiRestartAccepted =>
      'The locker controller accepted the command and is restarting.';

  @override
  String get techUiRestartTimeout =>
      'The locker didn\'t respond to the restart command — check its connection.';

  @override
  String get techUiRestartFailed => 'Restart failed — please try again.';

  @override
  String get techUiAdminAccountTitle => 'Admin account';

  @override
  String get techUiAdminWebOnly =>
      'The admin console (dashboard, statistics, users, orders, promotions...) is only available on the web.\nPlease sign in from a browser to continue.';

  @override
  String get techUiRoleDrone => 'drone technician';

  @override
  String get techUiRoleLocker => 'locker technician';

  @override
  String techUiSlaExtensionUsage(int used, int max) {
    return 'Extended $used/$max';
  }

  @override
  String techUiSlaExtensionLimit(int used, int max) {
    return 'No extensions left ($used/$max)';
  }

  @override
  String get techUiExtendSla => 'Extend SLA';

  @override
  String get techUiSlaSuspended => 'Suspended';

  @override
  String get techUiSlaRestricted => 'Restricted';

  @override
  String get techUiSlaWarning => 'Warning';

  @override
  String get techUiSlaNormal => 'Normal';

  @override
  String get techUiSlaNotLoaded => 'Not loaded';

  @override
  String techUiRatingSummary(String average, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ratings',
      one: '1 rating',
    );
    return '$average/5 ($_temp0)';
  }

  @override
  String get techUiSelectIncidentBox => 'Please select the faulty compartment.';

  @override
  String get techUiSelectTargetBox =>
      'Please select an empty compartment to move the items to.';

  @override
  String get techUiEnterHandoverCode =>
      'Enter the order\'s 6-digit PIN or QR code to confirm the handover.';

  @override
  String get techUiPinSixDigits => 'The pickup PIN must be exactly 6 digits.';

  @override
  String get techUiEnterSealCode =>
      'Enter the seal code printed on the sealed bag.';

  @override
  String get techUiLocationDeniedForever =>
      'Location permission was permanently denied. Please open Settings to turn on location.';

  @override
  String get techUiLocationAccessTitle => 'Location access';

  @override
  String get techUiForTechnicianAccounts => 'For technician accounts';

  @override
  String get techUiLocationRationale =>
      'To dispatch the nearest locker incidents and drone tasks to you accurately, the app needs your device location while you\'re on shift.';

  @override
  String get techUiBenefitDispatchTitle => 'Location-based dispatch';

  @override
  String get techUiBenefitDispatchBody =>
      'Automatically assigns tickets, routine inspections and drone rescues at lockers near you.';

  @override
  String get techUiBenefitAutoOffTitle => 'Turns off when your shift ends';

  @override
  String get techUiBenefitAutoOffBody =>
      'Location is only accessed after you start your shift. When you end it, location tracking turns off completely to protect your privacy.';

  @override
  String get techUiBenefitBatteryTitle => 'Battery & data friendly';

  @override
  String get techUiBenefitBatteryBody =>
      'Location updates adapt to how far you move, so your battery isn\'t drained.';

  @override
  String get techUiAllowLocation => 'Allow location access';

  @override
  String get techUiGpsServiceOff =>
      'GPS is turned off. Please turn on GPS on your device.';

  @override
  String get techUiLocationBlockedForever =>
      'Location access is permanently blocked. Please open Settings to grant permission.';

  @override
  String get techUiGpsUpdated => 'GPS location updated.';

  @override
  String techUiLocationUpdateFailed(String error) {
    return 'Couldn\'t update location: $error';
  }

  @override
  String get techUiEndShiftQuestion => 'End your shift?';

  @override
  String get techUiEndShiftBody =>
      'You\'ll stop receiving new incidents and location access will be turned off completely.';

  @override
  String get techUiEndShift => 'End shift';

  @override
  String get techUiShiftStarted => 'Shift started and GPS location turned on.';

  @override
  String get techUiShiftEnded => 'Shift ended and GPS location turned off.';

  @override
  String techUiShiftUpdateFailed(String error) {
    return 'Couldn\'t update shift: $error';
  }

  @override
  String get techUiNoLocationYet => 'No location yet';

  @override
  String get techUiOnShift => 'On shift';

  @override
  String get techUiOffShift => 'Off shift';

  @override
  String get techUiOnShiftLocationNote =>
      'Your location is used to dispatch the nearest jobs to you';

  @override
  String get techUiOffShiftLocationNote => 'GPS location is fully turned off';

  @override
  String get techUiDeviceGpsInfo => 'DEVICE GPS INFO';

  @override
  String get techUiViewOnMap => 'View on map';

  @override
  String get techUiShiftLocationTitle => 'Your location';

  @override
  String get techUiGpsCoordinates => 'GPS coordinates';

  @override
  String get techUiGpsAccuracy => 'GPS accuracy';

  @override
  String techUiAccuracyMeters(String meters) {
    return '±$meters m';
  }

  @override
  String get techUiNotYet => 'Not yet';

  @override
  String get techUiUpdateGps => 'Update GPS';

  @override
  String get techUiNoGpsYet =>
      'No GPS coordinates yet. Start your shift or tap Update GPS.';

  @override
  String get techUiGetCurrentLocation => 'Get current location';

  @override
  String get techUiPrivacyCommitment =>
      'Privacy promise: your location is only accessed while you\'re on shift. When your shift ends, location tracking turns off completely.';

  @override
  String get techUiLoadingShift => 'Loading shift status...';

  @override
  String get techUiOnShiftBadge => 'ON SHIFT';

  @override
  String get techUiOffShiftBadge => 'OFF SHIFT';

  @override
  String techUiGpsActive(String accuracy, String time) {
    return 'GPS: Active$accuracy · $time';
  }

  @override
  String get techUiGpsSearching => 'Searching for GPS signal...';

  @override
  String get techUiGpsOffHint =>
      'GPS off · Start your shift to turn on location';

  @override
  String get techUiRefreshGps => 'Refresh GPS';

  @override
  String get techUiEndShiftShort => 'End shift';

  @override
  String get techUiStartShift => 'Start shift';

  @override
  String get techUiNotApplicable => 'N/A';

  @override
  String get techUiInvalidScheduleId => 'Invalid inspection schedule ID.';

  @override
  String get techUiDroneRoutineMaintenance => 'Drone routine maintenance';

  @override
  String get techUiKioskRoutineInspection => 'Kiosk routine inspection';

  @override
  String get techUiKioskLocker => 'Kiosk locker';

  @override
  String get techUiConfirmRoutineInspection => 'Confirm routine inspection';

  @override
  String techUiCycleDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Cycle: $_temp0';
  }

  @override
  String techUiChecklistProgress(int answered, int total) {
    return 'Checklist items ($answered/$total)';
  }

  @override
  String get techUiNoChecklistPickOverall =>
      'This schedule has no checklist — choose an overall result:';

  @override
  String get techUiInspectionNoteLabel => 'Inspection notes (optional)';

  @override
  String get techUiInspectionNoteHintDrone =>
      'Battery, motors, propellers, sensors or parts replaced...';

  @override
  String get techUiInspectionNoteHintKiosk =>
      'General condition, compartment cleaning, parts replaced if any...';

  @override
  String get techUiFieldPhotosOptional => 'On-site photos (optional):';

  @override
  String get techUiFieldPhotosHintDrone =>
      'Photograph the drone, battery or parts you checked for the record.';

  @override
  String get techUiFieldPhotosHintKiosk =>
      'Photograph the whole locker, locks or parts you checked for the record.';

  @override
  String get techUiUpdating => 'Updating...';

  @override
  String get techUiConfirmComplete => 'Confirm completion';

  @override
  String get techUiFaultDescOptional => 'Describe the fault found (optional)';

  @override
  String get techUiNoteOptional => 'Note (optional)';

  @override
  String techUiItemsRemaining(int remaining, int total) {
    return '$remaining/$total items not rated yet.';
  }

  @override
  String get techUiPickPassOrFail =>
      'Choose Passed or Failed for this inspection.';

  @override
  String get techUiResultFailWithTicket =>
      'Result: FAILED — an incident ticket will be opened and assigned to you. The next inspection date only moves once the ticket is completed.';

  @override
  String get techUiResultFail => 'Result: FAILED.';

  @override
  String techUiResultPass(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Result: PASSED — the next inspection is due in $_temp0.';
  }

  @override
  String get techUiFaultyBoxOptional => 'Faulty compartment (optional)';

  @override
  String get techUiFaultyBoxHint =>
      'Pick a compartment ⇒ it\'s marked Broken and the ticket is linked to it; none ⇒ locker-level ticket.';

  @override
  String get techUiNoBoxLockerLevel => 'No compartment — locker-level incident';

  @override
  String techUiBoxWithStatus(String number, String status) {
    return 'Compartment #$number · $status';
  }

  @override
  String get techUiIncidentDescOptional => 'Incident description (optional)';

  @override
  String get techUiIncidentDescHint =>
      'Leave blank ⇒ the ticket lists the failed items';

  @override
  String techUiOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Overdue by $_temp0';
  }

  @override
  String get techUiDueToday => 'Due today';

  @override
  String techUiDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Due in $_temp0';
  }

  @override
  String techUiPrevFailedFinishTicket(Object id) {
    return 'Last inspection failed — complete ticket RPT-$id before re-inspecting.';
  }

  @override
  String get techUiScheduleOtherTech =>
      'This schedule is assigned to another technician.';

  @override
  String get techUiPriorityUrgent => 'Urgent';

  @override
  String get techUiPriorityHigh => 'High';

  @override
  String get techUiPriorityLow => 'Low';

  @override
  String get techUiPriorityNormalDrone => 'Normal (standard drone)';

  @override
  String get techUiPriorityNormalStation => 'Normal (standard station)';

  @override
  String get techUiRoutineSchedule => 'Routine inspection schedule';

  @override
  String get techUiDroneRoutine => 'Drone routine';

  @override
  String get techUiKioskRoutine => 'Kiosk routine';

  @override
  String get techUiSchedulePlanRecord => 'Routine maintenance plan details';

  @override
  String get techUiDroneMaintenancePlan => 'Drone routine maintenance plan';

  @override
  String get techUiKioskInspectionPlan => 'Kiosk routine inspection plan';

  @override
  String get techUiDronePlanNote =>
      'This is a recurring drone maintenance schedule set by an admin; checklist results are saved to the operations record.';

  @override
  String get techUiKioskPlanNote =>
      'This is a recurring routine inspection of the kiosk station set by an admin (not an incident ticket).';

  @override
  String get techUiInspectionDue => 'Inspection due';

  @override
  String techUiPriorityLabel(String priority) {
    return 'Priority: $priority';
  }

  @override
  String techUiCycleEveryDays(String days) {
    return 'Cycle: every $days days';
  }

  @override
  String techUiShiftSlot(String slot) {
    return 'Slot: $slot';
  }

  @override
  String get techUiNoTechAssigned => 'No technician assigned';

  @override
  String get techUiTechInChargeYou => 'Technician: You';

  @override
  String techUiPlacementInBuilding(String note) {
    return 'Location in building: $note';
  }

  @override
  String get techUiDirectionsDroneStation => 'Directions to drone station';

  @override
  String get techUiPlanAndDeadline => 'Plan & deadline:';

  @override
  String get techUiDueDateLabel => 'Next due date:';

  @override
  String get techUiStartTimeLabel => 'Scheduled start time:';

  @override
  String get techUiTimeSlotLabel => 'Time slot / shift:';

  @override
  String get techUiFlexibleSlot => 'Flexible time';

  @override
  String get techUiRepeatCycleLabel => 'Repeats:';

  @override
  String techUiEveryDaysOnce(String days) {
    return 'Once every $days days';
  }

  @override
  String get techUiPriorityLevelLabel => 'Priority:';

  @override
  String get techUiTechnicianLabel => 'Assigned technician:';

  @override
  String get techUiUnassignedWaiting => 'Unassigned (waiting)';

  @override
  String get techUiYouAssigned => 'You (assigned to me)';

  @override
  String get techUiLastInspectionLabel => 'Last inspection:';

  @override
  String get techUiNoInspectionHistory => 'No inspection history yet';

  @override
  String techUiChecklistCriteria(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Inspection checklist ($_temp0 to complete):';
  }

  @override
  String get techUiDroneFullCheck =>
      'Full check of the drone\'s operating condition.';

  @override
  String get techUiKioskFullCheck => 'Full check of the kiosk locker station.';

  @override
  String get techUiSopGuide => 'Procedure (SOP notes from admin):';

  @override
  String get techUiPrevResultLabel => 'Previous inspection result:';

  @override
  String techUiInspectionLogsFailed(String error) {
    return 'Couldn\'t load inspection logs: $error';
  }

  @override
  String get techUiCheckedNoOverall =>
      'Inspected — no overall result in the log';

  @override
  String get techUiPassedAllCriteria => 'PASSED — all criteria met';

  @override
  String get techUiFailedHasIssues => 'FAILED — some items need fixing';

  @override
  String techUiLogTime(String time) {
    return 'Time: $time';
  }

  @override
  String techUiLogTimeWithTech(String time, String name) {
    return 'Time: $time · Technician: $name';
  }

  @override
  String techUiItemDetails(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Item-by-item results ($_temp0):';
  }

  @override
  String techUiTechNote(String note) {
    return 'Technician note: $note';
  }

  @override
  String get techUiNoItemResultsInLog =>
      'The last log has no per-item results — only the overall result above.';

  @override
  String techUiTechNoteQuoted(String note) {
    return 'Technician note: \"$note\"';
  }

  @override
  String techUiFieldPhotosCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return 'On-site photos by the technician ($_temp0):';
  }

  @override
  String get techUiPrevInspectionPhotos => 'Previous inspection photos';

  @override
  String techUiRelatedTicket(Object id) {
    return 'Related incident ticket: RPT-$id';
  }

  @override
  String get techUiFailedTicketOpenedNote =>
      'Because the last inspection failed, an incident ticket was opened. Resolve it and complete the acceptance to reopen this schedule for the next inspection.';

  @override
  String techUiOpenTicketToHandle(Object id) {
    return 'Open ticket RPT-$id to resolve';
  }

  @override
  String get techUiNoPrevInspection =>
      'No previous inspection data (new schedule).';

  @override
  String techUiHandleTicket(Object id) {
    return 'Resolve ticket RPT-$id';
  }

  @override
  String get techUiScheduleOtherTechShort => 'Assigned to another technician';

  @override
  String get techUiStartInspectionDue => 'Start inspection now (due)';

  @override
  String get techUiInspectNow => 'Inspect now';

  @override
  String get techUiIncidentReport => 'Incident report';

  @override
  String get techUiSavingChanges => 'Saving changes...';

  @override
  String get techUiProfileUpdated => 'Profile updated!';

  @override
  String get techUiAvatar => 'Profile photo';

  @override
  String get techUiTakeNewPhoto => 'Take a new photo';

  @override
  String get techUiChooseFromGallery => 'Choose from gallery';

  @override
  String get techUiDeleteAvatar => 'Remove profile photo';

  @override
  String get techUiUploadingAvatar => 'Uploading profile photo...';

  @override
  String get techUiAccountIdUnknown => 'Couldn\'t determine your account ID';

  @override
  String techUiPhotoUploadFailed(String error) {
    return 'Photo upload failed: $error';
  }

  @override
  String get techUiAvatarUpdated => 'Profile photo updated';

  @override
  String techUiPhotoUploadError(String error) {
    return 'Photo upload error: $error';
  }

  @override
  String get techUiDeleteAvatarQuestion => 'Remove profile photo?';

  @override
  String get techUiDeleteAvatarBody =>
      'Are you sure you want to remove your current profile photo?';

  @override
  String get techUiDelete => 'Remove';

  @override
  String get techUiDeletingPhoto => 'Removing photo...';

  @override
  String techUiPhotoDeleteFailed(String error) {
    return 'Couldn\'t remove photo: $error';
  }

  @override
  String get techUiAvatarDeleted => 'Profile photo removed';

  @override
  String techUiPhotoDeleteError(String error) {
    return 'Error removing photo: $error';
  }

  @override
  String get techUiLogoutShift => 'Log out of shift';

  @override
  String techUiLogoutConfirm(String role) {
    return 'Are you sure you want to end your shift and log out of your $role account?';
  }

  @override
  String get techUiLockerTechnician => 'Locker technician';

  @override
  String get techUiSaving => 'Saving...';

  @override
  String get techUiSaveProfileChanges => 'Save changes';

  @override
  String get techUiLogoutAccount => 'Log out of account';

  @override
  String get techUiTechnicianProfile => 'Technician profile';

  @override
  String get techUiRoleBadgeDrone => 'DRONE · Drone technician';

  @override
  String get techUiRoleBadgeLocker => 'KIOSK · Locker technician';

  @override
  String techUiStatsLoadFailed(String error) {
    return 'Couldn\'t load all stats: $error';
  }

  @override
  String get techUiShiftMetrics => 'Shift performance';

  @override
  String get techUiMetricReceived => 'Assigned';

  @override
  String get techUiMetricInProgress => 'In progress';

  @override
  String get techUiQualityRating => 'Quality rating: ';

  @override
  String get techUiNoRatingYet => 'No ratings yet';

  @override
  String get techUiEditPersonalInfo => 'Edit personal info';

  @override
  String get techUiFullNameLabel => 'Technician full name *';

  @override
  String get techUiFullNameHint => 'Enter your full name';

  @override
  String get techUiFullNameMin => 'Full name must be at least 2 characters';

  @override
  String get techUiContactPhone => 'Contact phone';

  @override
  String get techUiPhoneHint => 'e.g. 0912345678';

  @override
  String get techUiPhoneMin => 'Phone number must have at least 9 digits';

  @override
  String get techUiAccountEmailFixed => 'Account email (fixed)';

  @override
  String get techUiIdentity => 'ID';

  @override
  String get techUiRoleDroneLong => 'Drone technician (flight team)';

  @override
  String get techUiRoleLockerLong =>
      'Locker technician (compartments & hardware)';

  @override
  String get techUiRoleDroneDesc =>
      'Dispatches and maintains drones and resolves drone incident tickets.';

  @override
  String get techUiRoleLockerDesc =>
      'Maintains compartments and IoT devices and resolves locker incident tickets.';

  @override
  String techRecLoadError(Object error) {
    return 'Couldn\'t load recovery tasks: $error';
  }

  @override
  String get techRecEmptyTitle => 'No parcel recovery tasks yet';

  @override
  String get techRecEmptyHint => 'Tasks assigned to you will appear here.';

  @override
  String get techRecBanner =>
      'Recover parcels at the verified drop location. Take real photos and record GPS and parcel condition before sending to the admin for review.';

  @override
  String get techRecUrgentTag => 'Urgent search task · Drone down';

  @override
  String get techRecStallTag => 'Drone stopped abnormally · go to the site';

  @override
  String get techRecStallOfferedTag =>
      'Drone stopped abnormally near you · tap to claim';

  @override
  String techRecIncidentHash(Object id) {
    return 'Incident #$id';
  }

  @override
  String get techRecNoGps => 'No GPS · check the evidence before heading out';

  @override
  String get techRecSituation => 'Situation';

  @override
  String get techRecDataAccuracy => 'Data accuracy';

  @override
  String techRecAccuracyLine(Object source, Object accuracy, Object telemetry) {
    return 'Location source: $source · accuracy $accuracy · telemetry $telemetry';
  }

  @override
  String get techRecUnknown => 'unknown';

  @override
  String get techRecTelemetryStale => 'stale';

  @override
  String get techRecTelemetryLive => 'live';

  @override
  String get techRecGpsSourceDrone => 'drone GPS';

  @override
  String get techRecGpsSourceLast => 'last position sent by the drone';

  @override
  String get techRecGpsSourceFlightPath => 'estimated from flight path';

  @override
  String get techRecGpsSourceNone => 'none yet';

  @override
  String get techRecDirectionsToDrop => 'Directions to drop location';

  @override
  String get techRecDirectionsToStall => 'Directions to the stopped drone';

  @override
  String get techRecEvidence => 'Existing evidence';

  @override
  String get techRecImageLoadError => 'Can\'t load image';

  @override
  String get techRecAccept => 'Accept task';

  @override
  String get techRecClaim => 'Claim job';

  @override
  String techRecOfferDistance(Object distance) {
    return 'You are about $distance from the drone';
  }

  @override
  String techRecOfferHint(Object radius) {
    return 'Every on-duty technician within $radius was notified. The first to tap Claim gets the job.';
  }

  @override
  String get techRecStartSearch => 'Start searching';

  @override
  String get techRecRecordResult => 'Record search result';

  @override
  String get techRecConfirmHubHandover => 'Confirm handover to Warehouse';

  @override
  String techRecConfirmStationHandover(Object station) {
    return 'Confirm parcel delivered to Kiosk $station';
  }

  @override
  String get techRecSubmittedTitle => 'Result submitted';

  @override
  String get techRecSubmittedBody =>
      'The admin will verify the evidence and decide the next step.';

  @override
  String get techRecClosedTitle => 'Recovery completed';

  @override
  String get techRecClosedHubBody =>
      'The admin has verified it and the parcel is at the Warehouse. Nothing more for you to do.';

  @override
  String techRecClosedStationBody(Object station) {
    return 'The parcel was delivered to Kiosk $station. Nothing more for you to do.';
  }

  @override
  String techRecBoxAndPin(Object box, Object pin) {
    return 'Custody cell: #$box · Locker PIN: $pin';
  }

  @override
  String techRecOpenBox(Object box) {
    return 'Open cell #$box';
  }

  @override
  String get techRecBoxOpened => 'Unlocked locker cell for parcel drop-off.';

  @override
  String get techRecNoGpsTitle => 'Couldn\'t get GPS location';

  @override
  String get techRecNoGpsBody =>
      'Recovery results need the coordinates where photos were taken so the admin can cross-check. Turn on location and grant location permission, then try again. Only send without GPS if location is truly unavailable — the admin will see that the evidence has no coordinates.';

  @override
  String get techRecRetryLater => 'Try later';

  @override
  String get techRecSendWithoutGps => 'Send without GPS';

  @override
  String techRecStationTitle(Object station) {
    return 'Kiosk $station';
  }

  @override
  String get techRecHandoverHubTitle =>
      'Hand the parcel over to the Warehouse?';

  @override
  String techRecHandoverStationTitle(Object station) {
    return 'Parcel delivered to Kiosk $station?';
  }

  @override
  String get techRecHandoverHubBody =>
      'Only confirm once the parcel is at the Warehouse and someone has received it. After this step the Warehouse is responsible for the parcel.';

  @override
  String techRecHandoverStationBody(Object station) {
    return 'Only confirm once the parcel is at Kiosk $station (inside the custody cell or handed over to station staff). After this step the parcel awaits resolution or redelivery.';
  }

  @override
  String get techRecHandedOver => 'Handed over';

  @override
  String get techRecHubHandoverDone => 'Parcel confirmed at the Warehouse.';

  @override
  String techRecStationHandoverDone(Object station) {
    return 'Delivery to Kiosk $station confirmed.';
  }

  @override
  String get techRecTagIntact => 'Parcel intact, seal OK';

  @override
  String get techRecTagPackagingDamaged =>
      'Packaging slightly torn/dented from impact';

  @override
  String get techRecTagDroneStuck => 'Drone arm broken, stuck in a tree';

  @override
  String get techRecTagNotFound => 'Searched the whole area, parcel not found';

  @override
  String get techRecTagUnsafe => 'Area unsafe, can\'t be reached';

  @override
  String get techRecSheetTitle => 'Field report & recovery result';

  @override
  String get techRecSheetHint =>
      'Locker technicians must confirm their actual coordinates at the search point, add a condition note and take evidence photos.';

  @override
  String get techRecGpsConfirmed => 'Field coordinates confirmed';

  @override
  String get techRecConfirmGpsTitle => 'Confirm GPS coordinates on site';

  @override
  String get techRecConfirmGpsHint =>
      'Tap the button below to get the exact GPS coordinates where you are standing, to compare with the drone drop point.';

  @override
  String get techRecGpsUnavailable =>
      'Couldn\'t get GPS coordinates. Please turn on location and grant location permission.';

  @override
  String get techRecReadingGps => 'Reading GPS signal...';

  @override
  String get techRecConfirmGpsButton => 'Confirm field coordinates';

  @override
  String techRecCoordinates(Object lat, Object lng, Object accuracy) {
    return 'Coordinates: $lat, $lng (accuracy: ±$accuracy m)';
  }

  @override
  String techRecWithinRange(Object meters) {
    return '✓ Within the site (~$meters m from the drop point)';
  }

  @override
  String techRecOutOfRange(Object meters) {
    return '⚠️ ~$meters m from the drop point (move closer if you can)';
  }

  @override
  String get techRecRefreshGps => 'Refresh GPS';

  @override
  String get techRecSearchResult => 'Search result';

  @override
  String get techRecOutcomeFound => 'Parcel found';

  @override
  String get techRecOutcomeNotFound => 'Parcel not found';

  @override
  String get techRecOutcomeUnsafe => 'Area unsafe to search';

  @override
  String get techRecCondIntact => 'Intact';

  @override
  String get techRecCondMinor => 'Minor damage';

  @override
  String get techRecCondMajor => 'Major damage';

  @override
  String get techRecCondUnusable => 'Unusable';

  @override
  String get techRecNoteLabel => 'Field note (description required)';

  @override
  String get techRecNoteHint =>
      'Where it was found, drone state, parcel condition, temporary storage...';

  @override
  String get techRecPhotoHelper =>
      'At least 1 photo taken on site is required (with coordinates).';

  @override
  String get techRecPhotoRequired => 'Please take at least 1 photo on site.';

  @override
  String get techRecNoteRequired => 'Please enter a field note.';

  @override
  String get techRecSubmit => 'Send for admin verification';

  @override
  String techRecBringToStation(Object name) {
    return 'Take the parcel to station $name';
  }

  @override
  String techRecDistanceFromFound(Object km) {
    return '~$km km from where it was found';
  }

  @override
  String get techRecStationNoDrone =>
      'Station is out of drones — the parcel waits there for one';

  @override
  String get techRecStationHasDrone => 'Station has a drone ready to redeliver';

  @override
  String get techRecDirectionsToStation => 'Directions to station';

  @override
  String get techRecErrHandoverFailed =>
      'Direct handover failed — check the order\'s 6-digit PIN or QR code and try again.';

  @override
  String get techRecErrInvalidOtp => 'The order\'s PIN/QR code is incorrect.';

  @override
  String get techRecErrRelocateFailed =>
      'Couldn\'t move the order to the new compartment. The items are still in the old one — try again or choose another option.';

  @override
  String get techRecErrSlaNotAssignee =>
      'Only the technician assigned to the ticket can extend its SLA.';

  @override
  String get techRecErrSlaLimitReached =>
      'This ticket has no SLA self-extensions left — contact an admin if you need more time.';

  @override
  String get techRecErrSlaHoursExceeded =>
      'The extension exceeds the hours allowed per extension.';

  @override
  String get techRecErrSlaReasonRequired =>
      'Please give a reason for the SLA extension.';

  @override
  String get techRecErrInvalidExtensionHours =>
      'The extension must be at least 1 hour.';

  @override
  String get techRecErrSlaRestricted =>
      'You have too many tickets past their SLA, so you can\'t take new jobs for now.';

  @override
  String get techRecErrReleaseReasonRequired =>
      'Please give a reason for returning the ticket to the queue.';

  @override
  String get techRecErrReportNotClaimed =>
      'The ticket is still in the queue — no technician has taken it.';

  @override
  String get techRecErrReportResolved => 'This ticket is already completed.';

  @override
  String get techRecErrReportOpen =>
      'This compartment/landing pad has an open incident ticket — complete that ticket first.';

  @override
  String get techRecErrTargetBoxRequired =>
      'Choose an empty target compartment to move the items to.';

  @override
  String get techRecErrTargetBoxUnavailable =>
      'The target compartment is no longer empty — reload the layout and choose another.';

  @override
  String get techRecErrBoxNotFault =>
      'The compartment is no longer in a fault state.';

  @override
  String get techRecErrHandoverOtpRequired =>
      'The order\'s 6-digit PIN or QR code is required for handover.';

  @override
  String get techRecErrHandoverOtpUnavailable =>
      'The order has no pickup code yet, so it can\'t be handed over directly.';

  @override
  String get techRecErrSealRequired =>
      'Enter the seal number printed on the seal bag.';

  @override
  String get techRecErrIncidentActionInvalid => 'Invalid resolution option.';

  @override
  String get techRecErrIncidentBoxNotInLocker =>
      'The selected compartment isn\'t in this ticket\'s locker.';

  @override
  String get techRecErrForceOpenReportRequired =>
      'Emergency-open photos can only be saved when opening from an incident ticket.';

  @override
  String get techRecErrForceOpenReportMismatch =>
      'The incident ticket doesn\'t belong to this compartment\'s locker.';

  @override
  String get techRecErrDroneReportRequired => 'This isn\'t a drone ticket.';

  @override
  String get techRecErrDeviceNotPaired =>
      'The device isn\'t paired with any locker.';

  @override
  String get techRecErrDeviceNotInScope =>
      'The device isn\'t in a locker you\'re responsible for.';

  @override
  String get techRecErrDeviceOnlineNotAllowed =>
      'Online status is computed by the server and can\'t be set manually.';

  @override
  String dtLoadDronesFailed(Object error) {
    return 'Couldn\'t load the drone fleet: $error';
  }

  @override
  String dtLoadDeliveriesFailed(Object error) {
    return 'Couldn\'t load the drone order queue: $error';
  }

  @override
  String dtLoadSchedulesFailed(Object error) {
    return 'Couldn\'t load drone maintenance schedules: $error';
  }

  @override
  String dtLoadIncidentsFailed(Object error) {
    return 'Couldn\'t load parcel drop incidents: $error';
  }

  @override
  String get dtPerformanceUnsupported =>
      'The server doesn\'t provide performance stats for drone technicians yet.';

  @override
  String get dtSharedQueueFailedShowingMine =>
      'Couldn\'t load the shared incident queue — showing tickets assigned to you.';

  @override
  String get dtLoadReportsFailedPull =>
      'Couldn\'t load drone incident tickets. Pull down to try again.';

  @override
  String dtScheduleNotFound(Object id) {
    return 'Maintenance schedule #$id isn\'t in the drone schedule list.';
  }

  @override
  String get dtLogoutShiftTitle => 'End shift & sign out';

  @override
  String get dtLogoutShiftConfirm =>
      'Are you sure you want to end your shift and sign out of your drone technician account?';

  @override
  String get dtGreetingMorning => '☀️ Good morning';

  @override
  String get dtGreetingNoon => '🌤️ Good afternoon';

  @override
  String get dtGreetingAfternoon => '🌅 Good afternoon';

  @override
  String get dtGreetingEvening => '🌙 Good evening';

  @override
  String get dtDefaultName => 'Drone technician';

  @override
  String get dtRoleFlightTeam => 'Drone technician (Flight team)';

  @override
  String get dtStatReceived => 'Tickets received';

  @override
  String get dtStatInProgress => 'In progress';

  @override
  String get dtStatDone => 'Completed';

  @override
  String get dtStatOverdue => 'SLA overdue';

  @override
  String get dtQualityRatingLabel => 'Quality rating:';

  @override
  String get dtSlaPolicyLabel => 'SLA policy:';

  @override
  String get dtNoData => 'No data yet';

  @override
  String get dtTechPhoneLabel => 'Technician phone:';

  @override
  String get dtViewEditProfile => 'View & edit profile';

  @override
  String get dtRatingLoadFailed => 'Couldn\'t load rating';

  @override
  String get dtNoRatingYet => 'No ratings yet';

  @override
  String dtRatingValue(Object value, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ratings',
      one: '1 rating',
    );
    return '$value/5 ($_temp0)';
  }

  @override
  String get dtSlaNormal => 'Normal';

  @override
  String get dtSlaWarning => 'SLA warning';

  @override
  String get dtSlaRestricted => 'Restricted from new jobs';

  @override
  String get dtSlaSuspended => 'Suspended';

  @override
  String dtHeaderSla(Object level) {
    return 'SLA: $level';
  }

  @override
  String dtHeaderWorking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets in progress',
      one: '1 ticket in progress',
    );
    return '$_temp0';
  }

  @override
  String get dtHeaderNoWorking => 'No tickets in progress';

  @override
  String get dtAssistant => 'Q&A assistant';

  @override
  String get dtProfileAndEdit => 'Profile & edit';

  @override
  String get dtHudWaiting => 'Pending';

  @override
  String get dtHudWorking => 'Working';

  @override
  String get dtHudRoutine => 'Routine';

  @override
  String get dtHudFleet => 'Fleet';

  @override
  String dtDronesInFlight(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count drones in flight',
      one: '1 drone in flight',
    );
    return '$_temp0';
  }

  @override
  String dtTabDispatch(Object count) {
    return 'Dispatch ($count)';
  }

  @override
  String dtTabFleet(Object count) {
    return 'Fleet ($count)';
  }

  @override
  String dtTabIncidents(Object count) {
    return 'Incidents ($count)';
  }

  @override
  String dtTabMyWork(Object count) {
    return 'My work ($count)';
  }

  @override
  String dtTabRoutine(Object count) {
    return 'Routine ($count)';
  }

  @override
  String get dtTabFlightTools => 'Flight tools';

  @override
  String dtSecParcelReturns(Object count) {
    return 'Awaiting return to sender ($count)';
  }

  @override
  String dtSecAwaitingDispatch(Object count) {
    return 'Awaiting acceptance ($count)';
  }

  @override
  String dtSecAwaitingLoading(Object count) {
    return 'Awaiting loading ($count)';
  }

  @override
  String dtSecReadyToLaunch(Object count) {
    return 'Ready to launch ($count)';
  }

  @override
  String dtSecLaunching(Object count) {
    return 'Launching ($count)';
  }

  @override
  String dtSecInFlight(Object count) {
    return 'In flight ($count)';
  }

  @override
  String dtSecDelivered(Object count) {
    return 'Delivered · awaiting pickup ($count)';
  }

  @override
  String dtSecOtherAssigned(Object count) {
    return 'Assigned work ($count)';
  }

  @override
  String dtSecCanceled(Object count) {
    return 'Canceled ($count)';
  }

  @override
  String get dtDispatchEmptyTitle => 'No drone orders waiting';

  @override
  String get dtDispatchEmptySubtitle =>
      'New orders will appear in the Dispatch tab.';

  @override
  String get dtFilterAllStatuses => 'All statuses';

  @override
  String get dtFilterWaiting => 'Unclaimed';

  @override
  String get dtFilterWorking => 'In progress';

  @override
  String get dtFilterFlying => 'In flight';

  @override
  String get dtFilterDelivered => 'Delivered';

  @override
  String get dtFilterCanceled => 'Canceled';

  @override
  String dtFilterWithCount(Object label, Object count) {
    return '$label ($count)';
  }

  @override
  String dtIncidentsWaitingBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count drone incidents are waiting to be claimed.',
      one: '1 drone incident is waiting to be claimed.',
    );
    return '$_temp0';
  }

  @override
  String get dtIncidentsQueueBanner =>
      'Drone incident queue. New tickets are shown first so the flight team can claim them quickly.';

  @override
  String get dtReportSearchHint =>
      'Search ticket ID, title, drone, reporter...';

  @override
  String get dtFilterResolved => 'Resolved';

  @override
  String dtSecParcelDrop(Object count) {
    return 'Parcel drop incidents ($count)';
  }

  @override
  String dtSecRoutedToYou(Object count) {
    return 'Sent directly to you ($count)';
  }

  @override
  String get dtSecSharedQueue => 'Shared technical queue';

  @override
  String dtSecDroneTechnical(Object count) {
    return 'Drone technical incidents ($count)';
  }

  @override
  String get dtReportsEmptyTitle => 'No drone incident tickets';

  @override
  String get dtReportsEmptySubtitle =>
      'The flight team has no incidents matching the filters.';

  @override
  String get dtNoOtherInSharedQueue => 'No other tickets in the shared queue.';

  @override
  String dtSeeMore(Object count) {
    return 'Show more ($count)';
  }

  @override
  String get dtMyWorkBanner =>
      'Assigned work includes incident tickets and drone maintenance schedules. Changes are only recorded once the server confirms them.';

  @override
  String get dtMetricPending => 'To do';

  @override
  String get dtMetricWorking => 'Working';

  @override
  String get dtMetricDone => 'Done';

  @override
  String get dtMyWorkSearchHint => 'Search jobs, drones, ticket IDs...';

  @override
  String get dtTypeAll => 'All types';

  @override
  String get dtTypeIncident => 'Incident';

  @override
  String get dtTypeMaintenance => 'Maintenance';

  @override
  String get dtStatusActive => 'To do';

  @override
  String get dtStatusDone => 'Completed';

  @override
  String get dtSortDue => 'Due soonest';

  @override
  String get dtSortNewest => 'Newest';

  @override
  String get dtMyWorkEmptyTitle => 'No matching jobs';

  @override
  String get dtTryOtherFilters => 'Try other filters or pull down to reload.';

  @override
  String get dtClearSearch => 'Clear search';

  @override
  String get dtAssignAll => 'Any assignee';

  @override
  String get dtAssignMine => 'Assigned to me';

  @override
  String get dtAssignNone => 'Unassigned';

  @override
  String get dtAllDrones => 'All drones';

  @override
  String get dtTimeAll => 'Any time';

  @override
  String get dtTime7d => '7 days';

  @override
  String get dtTime30d => '30 days';

  @override
  String get dtSortOldest => 'Oldest';

  @override
  String get dtSortSla => 'SLA due';

  @override
  String get dtReset => 'Reset';

  @override
  String get dtSort => 'Sort';

  @override
  String get dtDroneIncidentFallback => 'Drone incident';

  @override
  String get dtSlaOverdue => 'SLA overdue';

  @override
  String get dtClaim => 'Claim';

  @override
  String get dtUpdateProgress => 'Update progress';

  @override
  String get dtClaimReportTitle => 'Claim this drone incident?';

  @override
  String dtClaimReportBody(Object id, Object drone) {
    return 'You will become the technician in charge of ticket RPT-$id for drone $drone.';
  }

  @override
  String get dtConfirmClaim => 'Confirm claim';

  @override
  String dtClaimedReport(Object id) {
    return 'Claimed drone ticket RPT-$id';
  }

  @override
  String get dtFleetBanner =>
      'Battery updates automatically when the drone sends telemetry; for drones that aren\'t connected, the latest update is shown (it may have been entered by a technician). Live flight telemetry is in the mission details.';

  @override
  String get dtFleetEmptyTitle => 'You\'re not in charge of any drone yet';

  @override
  String get dtFleetEmptyAssigned => 'Drones assigned to you will appear here.';

  @override
  String get dtFleetEmptyPickBelow =>
      'Pick an unassigned drone below to take charge of it.';

  @override
  String dtUnassignedDrones(Object count) {
    return 'Drones without a technician ($count)';
  }

  @override
  String get dtScheduleBanner =>
      'Drone maintenance schedules are created by admins. Rate every checklist item; if any item fails, the drone switches to fault and the system opens an incident ticket.';

  @override
  String get dtScheduleSearchHint =>
      'Search schedules, drone codes, technicians...';

  @override
  String dtAllWithCount(Object count) {
    return 'All ($count)';
  }

  @override
  String dtDueWithCount(Object count) {
    return 'Due ($count)';
  }

  @override
  String dtUpcomingWithCount(Object count) {
    return 'Upcoming ($count)';
  }

  @override
  String get dtPriorityAll => 'Any priority';

  @override
  String get dtPriorityUrgent => 'Urgent';

  @override
  String get dtPriorityHighShort => 'High';

  @override
  String get dtPriorityNormal => 'Normal';

  @override
  String get dtPriorityLowShort => 'Low';

  @override
  String get dtSortPriority => 'Priority';

  @override
  String get dtSortNewlyCreated => 'Newly created';

  @override
  String get dtSchedulesEmptyTitle => 'No routine maintenance schedules yet';

  @override
  String get dtSchedulesNoMatch => 'No matching drone maintenance schedules';

  @override
  String get dtSchedulesEmptySubtitle =>
      'Drone maintenance schedules assigned to you will appear here.';

  @override
  String get dtToolMissionTitle => 'Flight planning (Mission Planner)';

  @override
  String get dtToolMissionSubtitle =>
      'Draw waypoints, set altitude/commands, export mission files';

  @override
  String get dtToolFlightTitle => 'Telemetry & control (Flight Data)';

  @override
  String get dtToolFlightSubtitle =>
      'Connect via MAVLink, view live position/HUD, send flight commands — only with SITL or a dedicated control link';

  @override
  String get dtDueBadge => 'Due';

  @override
  String dtEveryDays(Object days) {
    return 'Every $days days';
  }

  @override
  String dtDueAt(Object date) {
    return 'Due: $date';
  }

  @override
  String dtLastDone(Object date) {
    return 'Last done: $date';
  }

  @override
  String dtFinishTicketBeforeNext(Object id) {
    return 'Ticket RPT-$id must be completed before the next inspection.';
  }

  @override
  String get dtInspectNow => 'Inspect now';

  @override
  String get dtInspect => 'Inspect';

  @override
  String get dtPriorityHigh => 'High priority';

  @override
  String get dtPriorityLow => 'Low priority';

  @override
  String get dtInspectionFailedSnack =>
      'Maintenance recorded as FAILED. The drone has been switched to fault and an incident ticket was opened per the server response.';

  @override
  String get dtInspectionPassedSnack =>
      'PASSED record submitted and the next cycle has been scheduled. The drone stays in Maintenance until an admin accepts the result.';

  @override
  String get dtScheduleNoAddress =>
      'This schedule has no drone station address.';

  @override
  String get dtSourceLocker => 'Source locker';

  @override
  String get dtDestinationLocker => 'Destination locker';

  @override
  String dtReceiveBoxNumber(Object number) {
    return 'Receiving box #$number';
  }

  @override
  String get dtReceiveBoxHeld => 'Receiving box reserved';

  @override
  String get dtActionAccept => 'Accept';

  @override
  String get dtActionLoad => 'Confirm loading';

  @override
  String get dtActionLaunch => 'Launch';

  @override
  String get dtActionLaunching => 'Launching';

  @override
  String get dtActionTrack => 'Track';

  @override
  String get dtCancelBeforeFlight => 'Cancel before flight';

  @override
  String dtRouteGroundedCantAccept(Object reason) {
    return '$reason — this order can\'t be accepted yet.';
  }

  @override
  String dtRouteGroundedCantLaunch(Object reason) {
    return '$reason — this order can\'t be launched yet.';
  }

  @override
  String dtGoods(Object description) {
    return 'Goods: $description';
  }

  @override
  String dtParcel(Object summary) {
    return 'Parcel: $summary';
  }

  @override
  String get dtLiveTrackingPill =>
      'Drone is sending signal · flight stages update automatically';

  @override
  String dtConfirmStage(Object label) {
    return 'Confirm: $label';
  }

  @override
  String dtBlockedBy(Object reason) {
    return 'Issue: $reason';
  }

  @override
  String dtBlockedTicket(Object id) {
    return ' · ticket #$id';
  }

  @override
  String get dtChangeDrone => 'Change drone';

  @override
  String get dtFailDelivery => 'Delivery not completed';

  @override
  String get dtReportFlightFailure => 'Report flight failure';

  @override
  String get dtUnpaidCantAccept => 'Unpaid · can\'t accept yet';

  @override
  String get dtNotDroppedCantAccept =>
      'Sender hasn\'t put the parcel in the box · can\'t accept yet';

  @override
  String get dtOverweightAwaitingPayment =>
      'Parcel heavier than declared · awaiting extra payment';

  @override
  String dtStageLine(Object stage) {
    return 'Stage: $stage';
  }

  @override
  String dtMissionLine(Object status) {
    return 'Mission: $status';
  }

  @override
  String dtUpdatedTapDetail(Object time) {
    return 'Updated $time · tap for details';
  }

  @override
  String dtGroundedPaused(Object reason) {
    return 'flights paused ($reason)';
  }

  @override
  String get dtGroundedPausedByAdmin => 'stopped by admin';

  @override
  String get dtGroundedNoForecast => 'no weather forecast yet';

  @override
  String get dtGroundedWeather => 'weather doesn\'t allow flying';

  @override
  String dtGroundedTakeoffStation(Object status) {
    return 'Takeoff station: $status';
  }

  @override
  String dtGroundedReceivingLocker(Object status) {
    return 'Receiving locker: $status';
  }

  @override
  String get dtNextStageLaunching => 'drone has left the station';

  @override
  String get dtNextStageDeparted => 'drone is on its way';

  @override
  String get dtNextStageEnRoute => 'drone is approaching the receiving locker';

  @override
  String get dtNextStageApproaching => 'drone has reached the receiving locker';

  @override
  String get dtNextStageArrived => 'parcel is in the receiving box';

  @override
  String get dtStageDropReported => 'Parcel drop reported';

  @override
  String get dtStageReadyToLaunch => 'Ready to launch';

  @override
  String get dtNoOtherIdleDrone =>
      'No other drone is ready at the sending locker. Confirm the delivery as not completed if it can\'t be fixed.';

  @override
  String get dtChangeDroneHint =>
      'Pick another drone that\'s ready at the sending locker. The parcel must be loaded and checked again on the new drone.';

  @override
  String get dtChangedDrone => 'Drone changed · reload the parcel, then launch';

  @override
  String get dtFailDeliveryIntro =>
      'The order will be closed, the sender refunded, and you\'ll return the parcel to the sender. This can\'t be undone.';

  @override
  String get dtFailedDeliveryDone =>
      'Order closed · return the parcel to the sender';

  @override
  String get dtConfirmStageTitle => 'Confirm flight stage';

  @override
  String dtConfirmStageBody(Object label) {
    return 'Confirm: $label?\n\nThe customer will see the new stage right away and this can\'t be undone.';
  }

  @override
  String dtConfirmedStage(Object label) {
    return 'Confirmed: $label';
  }

  @override
  String dtDeclaredValue(Object price) {
    return 'declared $price';
  }

  @override
  String get dtFragileUpper => 'FRAGILE';

  @override
  String dtOrderNumber(Object id) {
    return 'Order #$id';
  }

  @override
  String get dtFlightFailedLower => 'flight failed';

  @override
  String get dtDeliveryNotCompletedLower => 'delivery not completed';

  @override
  String get dtCanceledLower => 'canceled';

  @override
  String dtParcelInSourceBox(Object locker) {
    return 'Parcel is still in the sending box · $locker';
  }

  @override
  String dtParcelInSourceBoxNumber(Object box, Object locker) {
    return 'Parcel is still in sending box #$box · $locker';
  }

  @override
  String get dtSendingLocker => 'Sending locker';

  @override
  String get dtParcelHeldByTeam => 'The flight team is holding the parcel';

  @override
  String dtSender(Object sender) {
    return 'Sender: $sender';
  }

  @override
  String get dtConfirmParcelReturned => 'Confirm parcel returned';

  @override
  String get dtParcelReturnHint =>
      'Only confirm once the parcel is back with the sender. If the old order still holds a box at the sending locker, that box is released.';

  @override
  String get dtNoteOptional => 'Note (optional)';

  @override
  String get dtParcelReturned => 'Parcel returned';

  @override
  String get dtParcelReturnRecorded => 'Parcel return to sender recorded';

  @override
  String get dtReceivingLocker => 'Receiving locker';

  @override
  String get dtLaunchCommandSent => 'Mission launch command sent';

  @override
  String get dtConfirmLoadingTitle => 'Confirm loading';

  @override
  String dtSourceBoxCustody(Object box, Object pin) {
    return 'Pick up parcel from cell #$box · Locker PIN: $pin';
  }

  @override
  String get dtOpenSourceBox => 'Open source cell';

  @override
  String get dtSourceBoxOpened =>
      'Unlocked source cell to load parcel onto drone.';

  @override
  String get dtConfirmLoadingIntro =>
      'Weigh the parcel and complete the whole checklist before launch is allowed.';

  @override
  String get dtActualWeightLabel => 'Actual weighed weight (grams) *';

  @override
  String get dtActualWeightHint => 'Enter the grams shown on the scale';

  @override
  String get dtActualWeightInvalid =>
      'Please enter an actual weight greater than 0';

  @override
  String get dtNoDeclaredWeight => 'The customer didn\'t declare a weight.';

  @override
  String dtDeclaredWeight(Object weight) {
    return 'Customer declared $weight.';
  }

  @override
  String dtDeclaredWeightWithFee(Object weight, Object price) {
    return 'Customer declared $weight · fee charged $price.';
  }

  @override
  String dtOverweightSurcharge(Object price) {
    return 'Heavier than declared: the customer must pay an extra $price. The drone can only launch after the customer pays.';
  }

  @override
  String get dtSealCode => 'Seal code';

  @override
  String get dtSealCodeHint =>
      'The system issues a code after loading is confirmed — write that code on the parcel\'s seal.';

  @override
  String get dtCheckParcelMatched => 'Correct parcel for the correct order';

  @override
  String get dtCheckPayloadSecured => 'Parcel is secured';

  @override
  String get dtCheckCompartmentLocked => 'Cargo compartment is locked';

  @override
  String get dtChecklistIncomplete => 'Please complete the whole checklist';

  @override
  String get dtConfirmLoaded => 'Confirm loaded';

  @override
  String dtSealSuffix(Object seal) {
    return ' (seal $seal)';
  }

  @override
  String dtLoadedOverweight(Object seal, Object price) {
    return 'Parcel loaded$seal. It\'s heavier than declared — wait for the customer to pay an extra $price before launching.';
  }

  @override
  String dtLoadedReady(Object seal) {
    return 'Loading confirmed$seal — mission ready to launch';
  }

  @override
  String get dtCancelMissionBeforeFlight => 'Cancel mission before flight';

  @override
  String get dtFlightFailureIntro =>
      'The order will be closed and the customer refunded; the drone switches to fault until you finish checking it. This can\'t be undone.';

  @override
  String get dtCancelMissionIntro =>
      'The order will be closed, the sender refunded, and you\'ll return the parcel to the sender. Choosing \"Drone fault\" switches the drone to fault so it takes no new orders until it\'s checked.';

  @override
  String get dtNoteRequired => 'Note (required)';

  @override
  String get dtPickReason => 'Pick a reason';

  @override
  String get dtNoteRequiredForOther => 'A note is required when choosing Other';

  @override
  String get dtConfirmFailure => 'Confirm failure';

  @override
  String get dtConfirmCancel => 'Confirm cancel';

  @override
  String get dtFlightFailureReported =>
      'Flight failure reported · customer refunded';

  @override
  String get dtMissionCanceled => 'Drone mission canceled';

  @override
  String get dtIneligibleInactive => 'inactive';

  @override
  String get dtIneligibleUnknownBattery => 'battery level unknown';

  @override
  String dtIneligibleLowBattery(Object battery, Object min) {
    return 'battery $battery% (needs above $min%)';
  }

  @override
  String get dtNoDroneAtSource => 'The order\'s sending locker has no drones.';

  @override
  String dtNoEligibleDroneAtSource(Object list) {
    return 'No eligible drone at the sending locker: $list.';
  }

  @override
  String get dtAssignDroneTitle => 'Assign a drone to the order';

  @override
  String dtAssignDroneRoute(Object route) {
    return 'Route $route.';
  }

  @override
  String dtAssignDroneRouteBox(Object route, Object box) {
    return 'Route $route · receiving box #$box.';
  }

  @override
  String get dtAssignDronePick =>
      'Pick a drone that\'s ready at the sending locker:';

  @override
  String dtIneligibleDronesHint(Object min) {
    return 'Greyed-out drones can\'t take the order (inactive, not Ready, battery unknown or battery ≤ $min%).';
  }

  @override
  String get dtAssignDrone => 'Assign drone';

  @override
  String get dtAcceptedAndAssigned =>
      'Accepted and assigned a drone to the mission';

  @override
  String dtLockerNumber(Object id) {
    return 'Locker $id';
  }

  @override
  String get dtNoBatteryData => 'No battery data';

  @override
  String dtBatteryPercentPin(Object battery) {
    return '$battery% battery';
  }

  @override
  String get dtNotClaimed => 'Unclaimed';

  @override
  String dtBatteryPercent(Object battery) {
    return 'Battery $battery%';
  }

  @override
  String get dtYouAreInCharge => ' · you\'re in charge';

  @override
  String get dtClaimDrone => 'Take charge';

  @override
  String get dtClaimedDrone => 'You\'re now in charge of the drone';

  @override
  String get dtReleaseDrone => 'Release';

  @override
  String get dtReleasedDrone => 'Released the drone';

  @override
  String get dtChangeStatus => 'Change status';

  @override
  String get dtUpdateBattery => 'Update battery %';

  @override
  String get dtMaintenanceLog => 'Maintenance log';

  @override
  String get dtDroneInFlightTitle => 'Drone in flight';

  @override
  String get dtDroneInFlightBody =>
      'A drone\'s status can\'t be changed while it\'s flying. If the flight has a problem, use \"Report flight failure\" on the mission: the order is closed, the customer refunded and the drone switched to Fault.';

  @override
  String get dtViewInFlightMission => 'View in-flight mission';

  @override
  String get dtChangeDroneStatusTitle => 'Change drone status';

  @override
  String dtDroneHasOpenReports(Object tickets) {
    return 'The drone still has open tickets $tickets: complete them before switching to Ready or Charging.';
  }

  @override
  String get dtReasonRequired => 'Reason (required)';

  @override
  String get dtMaintenanceReasonOptional => 'Maintenance details / reason';

  @override
  String get dtMaintenanceReasonHint =>
      'E.g. inspect battery, replace propellers, calibrate sensors...';

  @override
  String get dtMaintenanceTicketHint =>
      'Switching to Maintenance creates a maintenance ticket assigned to you.';

  @override
  String get dtFaultTicketHint =>
      'Switching to Fault creates a repair/incident ticket assigned to you.';

  @override
  String get dtStatusChangedWithTicket =>
      'Drone status updated and ticket created for you';

  @override
  String dtOpenReportTile(Object id) {
    return 'View ticket RPT-$id';
  }

  @override
  String dtHandleReportTile(Object id) {
    return 'Handle ticket RPT-$id';
  }

  @override
  String dtOpenScheduleTile(Object id) {
    return 'Inspect maintenance #$id';
  }

  @override
  String dtMaintenanceScheduleCreated(Object id) {
    return 'Drone moved to Maintenance and maintenance ticket #$id created';
  }

  @override
  String dtMaintenanceScheduleDefaultTitle(Object code) {
    return 'Maintenance for Drone $code';
  }

  @override
  String get dtMaintenanceDefaultDesc =>
      'Put drone into maintenance for operational check';

  @override
  String get dtStatusUnchanged => 'Status unchanged';

  @override
  String get dtFaultReasonRequired =>
      'A reason is required when switching to FAULT';

  @override
  String get dtStatusChanged => 'Drone status changed';

  @override
  String get dtBatteryRemaining => 'Battery remaining (0-100)';

  @override
  String get dtBatteryRange => 'Battery must be between 0 and 100';

  @override
  String get dtBatteryUpdated => 'Drone battery updated';

  @override
  String dtTechnicianNumber(Object id) {
    return ' · Technician #$id';
  }

  @override
  String dtMaintenanceLogTitle(Object drone) {
    return 'Maintenance log · $drone';
  }

  @override
  String dtLogLoadFailed(Object error) {
    return 'Couldn\'t load the log: $error';
  }

  @override
  String get dtLogEmptyTitle => 'No notes yet';

  @override
  String get dtLogEmptyCanWrite => 'Add the first step below.';

  @override
  String get dtLogEmptyReadOnly => 'This drone has no maintenance log yet.';

  @override
  String get dtLogReadOnlyHint =>
      'Only the technician in charge of the drone can add log entries. Take charge of the drone to record steps.';

  @override
  String get dtLogInputHint => 'Add a step / note...';

  @override
  String get dtMissionDetailTitle => 'Drone mission details';

  @override
  String get dtRealtimeUpdates => 'Updates in real time';

  @override
  String get dtDropReportedBanner =>
      'A parcel drop was reported for this order and delivery has stopped. Follow progress under \"Parcel drop incidents\" in the Dispatch tab.';

  @override
  String get dtCancelReasonWeather => 'Bad weather';

  @override
  String get dtCancelReasonDroneFault => 'Drone fault';

  @override
  String get dtCancelReasonLandingPad => 'Landing pad not ready';

  @override
  String get dtCancelReasonOperational => 'Operational reason';

  @override
  String get dtCancelReasonOther => 'Other';

  @override
  String get dtDroneStatusIdle => 'Ready';

  @override
  String get dtDroneStatusReserved => 'Reserved for mission';

  @override
  String get dtDroneStatusCharging => 'Charging';

  @override
  String get dtDroneStatusInFlight => 'In flight';

  @override
  String get dtDroneStatusReturning => 'Returning to station';

  @override
  String get dtReturnHomeStation => 'home station';

  @override
  String dtReturnInProgress(Object station) {
    return 'Drone returning to $station';
  }

  @override
  String dtReturnInProgressBy(Object station, Object time) {
    return 'Drone returning to $station · due $time';
  }

  @override
  String dtReturnOverdue(Object station) {
    return 'Drone not back at $station — overdue, incident reported';
  }

  @override
  String dtReturnDone(Object station) {
    return 'Drone back at $station';
  }

  @override
  String dtReturnBattery(Object battery) {
    return 'battery $battery%';
  }

  @override
  String get dtReturnBySimulator =>
      'auto-confirmed by the simulator (DEMO order, nobody pressed)';

  @override
  String get dtReturnByTelemetry => 'auto-confirmed by telemetry';

  @override
  String get dtReturnByTechnician => 'confirmed by the drone technician';

  @override
  String get dtReturnByStationTechnician =>
      'confirmed by the station locker technician';

  @override
  String get dtReturnByAdmin => 'confirmed by an admin';

  @override
  String dtReturnByPerson(Object role, Object name) {
    return '$role: $name';
  }

  @override
  String get dtReturnConfirmAction => 'Drone is back';

  @override
  String get dtReturnConfirmTitle => 'Confirm drone is back at station';

  @override
  String dtReturnConfirmHint(int min) {
    return 'Enter the battery level shown on the drone. At $min% or less the drone goes to charging, otherwise it is ready for new orders.';
  }

  @override
  String get dtReturnConfirmHintOverdue =>
      'The drone came back late, so it is marked Fault with an incident ticket. Confirm to record its return; resolve the ticket to put it back in service.';

  @override
  String dtReturnConfirmHintLive(int min) {
    return 'Battery is read automatically from the drone, just confirm. At $min% or below the drone goes to charging, otherwise it is ready for new orders.';
  }

  @override
  String dtReturnLiveBatteryValue(int percent) {
    return 'Current battery: $percent%';
  }

  @override
  String get dtReturnLiveBatterySourcePixhawk => 'Read from the Pixhawk';

  @override
  String get dtReturnLiveBatterySourceVoltage =>
      'Estimated from battery voltage';

  @override
  String dtReturnLiveBatteryAt(Object time) {
    return 'at $time';
  }

  @override
  String get dtReturnEditBattery =>
      'Drone shows a different level? Edit battery';

  @override
  String get dtReturnUseLiveBattery => 'Use battery read from the drone';

  @override
  String get dtReturnBatteryLabel => 'Current battery';

  @override
  String get dtReturnBatteryInvalid => 'Enter a number from 0 to 100';

  @override
  String get dtReturnConfirmed => 'Drone return recorded';

  @override
  String get dtDroneStatusMaintenance => 'Under maintenance';

  @override
  String get dtDroneStatusFault => 'Fault';

  @override
  String get dtErrDroneHasOpenReport =>
      'The drone still has open incident tickets. Complete them before switching the drone to Ready or Charging.';

  @override
  String get dtErrDroneInFlightUseFail =>
      'The drone is flying: use \"Report flight failure\" on the in-flight mission instead of changing its status.';

  @override
  String get dtErrStageChanged =>
      'The flight stage just changed (the drone updated it or someone already confirmed). The list has been reloaded — check it and confirm again.';

  @override
  String get dtErrSlaNotAssignee =>
      'Only the technician assigned to the ticket can extend its SLA.';

  @override
  String get dtErrSlaLimitReached =>
      'This ticket has used all its SLA extensions. Contact an admin if you need more time.';

  @override
  String get dtErrSlaHoursExceeded =>
      'The extension exceeds the maximum hours allowed per extension.';

  @override
  String get dtErrSlaReasonRequired =>
      'Please enter a reason for the SLA extension.';

  @override
  String get dtErrInvalidExtensionHours =>
      'The extension must be at least 1 hour.';

  @override
  String get dtErrReportNotAssigned =>
      'Only the technician holding the ticket can release it.';

  @override
  String get dtErrReportNotClaimed =>
      'The ticket is in the queue and hasn\'t been claimed yet.';

  @override
  String get dtErrReleaseReasonRequired =>
      'Please enter a reason for releasing the ticket.';

  @override
  String get dtErrReportAlreadyResolved =>
      'The ticket is already resolved and can\'t be changed.';

  @override
  String get dtErrDroneReportRequired =>
      'This ticket isn\'t a drone incident ticket.';

  @override
  String get dtErrJourneyForbidden =>
      'Only the technician who accepted the mission can view the flight camera.';

  @override
  String get dtErrMissionNotFound => 'This order has no flight mission yet.';

  @override
  String get dtErrIncidentNotFound => 'Incident not found.';

  @override
  String get dtErrTechnicianRequired =>
      'This feature is only for drone technicians.';

  @override
  String get dtErrIncidentForbidden =>
      'You don\'t have permission to view this incident.';

  @override
  String get dtErrServerUnsupported =>
      'The server doesn\'t support this feature yet.';

  @override
  String dtRdClaimBody(Object id) {
    return 'Confirm claiming ticket RPT-$id and taking responsibility for updating its work log.';
  }

  @override
  String get dtRdTakeJob => 'Take job';

  @override
  String get dtRdLogUpdated => 'Work log updated';

  @override
  String get dtRdResolved => 'Drone incident signed off and resolved';

  @override
  String dtRdSlaExtended(Object hours) {
    return 'SLA extended by $hours h.';
  }

  @override
  String dtRdSlaExtendedUsed(Object hours, Object used, Object max) {
    return 'SLA extended by $hours h ($used/$max extensions used).';
  }

  @override
  String dtRdReleased(Object id) {
    return 'Ticket RPT-$id returned to the queue.';
  }

  @override
  String get dtRdSubtitle => 'Drone technical incident ticket details';

  @override
  String dtRdLoadPartial(Object error) {
    return 'Couldn\'t load the full record: $error';
  }

  @override
  String get dtRdInfoSection => 'Incident information';

  @override
  String get dtRdStation => 'Station/Kiosk';

  @override
  String get dtRdReporter => 'Reporter';

  @override
  String dtRdUserNumber(Object id) {
    return 'User #$id';
  }

  @override
  String get dtRdAssignee => 'Technician in charge';

  @override
  String dtRdYouSuffix(Object name) {
    return '$name (you)';
  }

  @override
  String get dtRdNoAssignee => 'No technician has claimed it yet';

  @override
  String get dtRdYou => 'You';

  @override
  String dtRdTechNumber(Object id) {
    return 'Technician #$id';
  }

  @override
  String get dtRdSlaDue => 'SLA due';

  @override
  String dtRdSlaOverdueSuffix(Object date) {
    return '$date · overdue';
  }

  @override
  String get dtRdSlaExtensions => 'SLA extensions';

  @override
  String dtRdExtendedCount(Object used) {
    return 'Extended $used times';
  }

  @override
  String dtRdExtendedCountMax(Object used, Object max) {
    return 'Extended $used/$max times';
  }

  @override
  String get dtRdCreatedAt => 'Created at';

  @override
  String get dtRdDescriptionSection => 'Scene description';

  @override
  String get dtRdNoDescription => 'No detailed description yet.';

  @override
  String get dtRdPhotosSection => 'Photos by stage';

  @override
  String get dtRdLogsSection => 'Technician work log & history';

  @override
  String get dtRdResolveButton => 'Sign off & resolve incident';

  @override
  String dtRdExtendSlaCount(Object used, Object max) {
    return 'Extend SLA ($used/$max)';
  }

  @override
  String get dtRdExtendSla => 'Extend SLA';

  @override
  String get dtRdReleaseTicket => 'Release ticket';

  @override
  String get dtRdNoLogs =>
      'No work notes yet. Each inspection or repair step will be saved here.';

  @override
  String dtRdLogViewerTitle(Object date) {
    return 'Drone log · $date';
  }

  @override
  String get dtRdTechnician => 'Technician';

  @override
  String get dtRdAddStep => 'Add a step / progress photo';

  @override
  String get dtRdAddPhoto => 'Add photo';

  @override
  String get dtRdPhotoHelper => 'Inspection or repair progress photos';

  @override
  String get dtRdNoteHint => 'Enter what you inspected or repaired...';

  @override
  String get dtRdSaveLog => 'Save log';

  @override
  String get dtRdSlaUnsupported =>
      'The server doesn\'t support SLA extensions for drone tickets yet.';

  @override
  String dtRdExtendTitle(Object id) {
    return 'Extend SLA · RPT-$id';
  }

  @override
  String dtRdExtendIntroUsed(Object used, Object max) {
    return 'Extended $used/$max times. Each extension is recorded in the ticket log.';
  }

  @override
  String get dtRdExtendIntro =>
      'Each extension is recorded in the ticket log; the maximum count and hours follow the configuration.';

  @override
  String get dtRdAddTime => 'Add time';

  @override
  String dtRdHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String get dtRdExtendReason => 'Extension reason *';

  @override
  String get dtRdExtend => 'Extend';

  @override
  String get dtRdReleaseUnsupported =>
      'The server doesn\'t support releasing drone tickets yet.';

  @override
  String dtRdReleaseTitle(Object id) {
    return 'Release ticket RPT-$id?';
  }

  @override
  String get dtRdReleaseIntro =>
      'The ticket goes back to the queue for another technician; you\'ll no longer be in charge of it.';

  @override
  String get dtRdReleaseReason => 'Release reason *';

  @override
  String get dtRdRelease => 'Release';

  @override
  String get dtRdNeedResolutionPhoto =>
      'Please take at least 1 photo after the repair to sign off.';

  @override
  String get dtRdResolveTitle => 'Sign off drone incident';

  @override
  String get dtRdResolveIntro =>
      'Save progress photos and after-repair photos, same as the locker incident sign-off process.';

  @override
  String get dtRdResolutionResult => 'Repair result';

  @override
  String get dtRdResolutionHint => 'Describe the parts or actions handled...';

  @override
  String get dtRdProgressPhotos => 'Photos during repair';

  @override
  String get dtRdProgressPhotosHint =>
      'Optional, used to record technical work.';

  @override
  String get dtRdResolutionPhotosRequired => 'After-repair photos *';

  @override
  String get dtRdResolutionPhotos => 'After-repair photos';

  @override
  String get dtRdResolutionPhotosRequiredHint =>
      'At least 1 photo is required to sign off.';

  @override
  String get dtRdResolutionPhotosOptionalHint =>
      'Optional, used to keep sign-off photos.';

  @override
  String get dtRdConfirmResolve => 'Confirm resolved';

  @override
  String get dtPqNoteRequiredForReason => 'A note is required for this reason';

  @override
  String get dtPqDeclineTitle => 'Decline this pickup invitation?';

  @override
  String dtPqDeclineBody(Object order) {
    return 'Order $order will be offered to someone else and you won\'t be invited to it again for a while.';
  }

  @override
  String get dtPqDecline => 'Decline';

  @override
  String get dtPqDeclined => 'Declined · the system is inviting someone else';

  @override
  String get dtPqConfirmPickupTitle => 'Confirm pickup';

  @override
  String dtPqDeclaredParcelAsk(Object summary) {
    return 'Declared parcel: $summary.\nAsk the sender to read out the pickup code from their order.';
  }

  @override
  String get dtPqPickupCode => 'Pickup code (6 digits)';

  @override
  String get dtPqParcelMatches =>
      'The parcel matches the declaration (category, size, weight) and contains no items banned from flight.';

  @override
  String get dtPqPhotoRequired =>
      'A photo of the parcel at the pickup point is required.';

  @override
  String get dtPqCameraFailed =>
      'Couldn\'t open the camera. Check the camera permission.';

  @override
  String get dtPqTakePhoto => 'Take parcel photo';

  @override
  String get dtPqPhotoHint =>
      'Take a clear photo of the whole parcel before confirming pickup.';

  @override
  String get dtPqEnterSixDigits => 'Enter all 6 digits';

  @override
  String get dtPqConfirmMatchOrFail =>
      'Confirm the parcel matches the declaration, or report that it couldn\'t be picked up';

  @override
  String get dtPqNeedPhoto => 'Take a parcel photo before confirming';

  @override
  String get dtPqUploadFailed =>
      'Couldn\'t upload the parcel photo. Try again.';

  @override
  String get dtPqNoGps =>
      'Couldn\'t get your current GPS location. Turn on location and try again.';

  @override
  String get dtPqPickedUp => 'Picked up';

  @override
  String get dtPqPickedUpDone =>
      'Picked up and parcel photo saved. Take the parcel to the assigned drone and load it directly; don\'t put it in a flight locker box.';

  @override
  String get dtPqFailPickupTitle => 'Couldn\'t pick up';

  @override
  String get dtPqFailPickupIntro =>
      'The order will end as \"delivery not completed\" and the sender refunded. This can\'t be undone.';

  @override
  String get dtPqFailPickupDone => 'Reported pickup failure · sender refunded';

  @override
  String get dtPqExpired => 'expired';

  @override
  String dtPqTimeLeft(Object time) {
    return '$time left';
  }

  @override
  String dtPqSecOffers(Object count) {
    return 'Pickup invitations ($count)';
  }

  @override
  String dtPqSecAccepted(Object count) {
    return 'Going to pick up ($count)';
  }

  @override
  String dtPqSecCarrying(Object count) {
    return 'Picked up · awaiting direct loading onto drone ($count)';
  }

  @override
  String dtPqOffersWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitations are waiting for your reply.',
      one: '1 invitation is waiting for your reply.',
    );
    return '$_temp0';
  }

  @override
  String get dtPqNeedShift =>
      'Tap \"Start shift\" on the Shift card above to take pickup jobs — you\'ll be invited to waiting orders near you right away.';

  @override
  String get dtPqBusy =>
      'Taking jobs · busy with a job, so no more invitations for now.';

  @override
  String get dtPqFree =>
      'Taking jobs · free, you\'ll be invited when there\'s an order near you.';

  @override
  String dtPqFreeWithLocation(Object time) {
    return 'Taking jobs · free, you\'ll be invited when there\'s an order near you · location at $time.';
  }

  @override
  String get dtPqOnDutyTitle => 'On shift · taking pickup jobs';

  @override
  String get dtPqOffDutyTitle => 'Off shift · not taking pickup jobs';

  @override
  String dtPqPickupAt(Object address) {
    return 'Pick up at: $address';
  }

  @override
  String dtPqDistanceParcel(Object distance, Object summary) {
    return '$distance away · parcel $summary';
  }

  @override
  String dtPqReplyIn(Object countdown) {
    return 'Reply: $countdown';
  }

  @override
  String get dtPqAccepted =>
      'Accepted. Go to the pickup point and ask the sender for the pickup code.';

  @override
  String get dtPqAcceptPickup => 'Accept pickup';

  @override
  String dtPqInstructions(Object note) {
    return 'Instructions: $note';
  }

  @override
  String dtPqDeclaredParcel(Object summary) {
    return 'Declared parcel: $summary';
  }

  @override
  String get dtPqDirections => 'Directions';

  @override
  String get dtPqNoLocation =>
      'This place has no coordinates or address for directions.';

  @override
  String get dtPqCantPickUp => 'Can\'t pick up';

  @override
  String dtPqSendingLockerNumber(Object id) {
    return 'Sending locker #$id';
  }

  @override
  String dtPqBringToDrone(Object locker) {
    return 'Take the parcel to the drone at: $locker';
  }

  @override
  String get dtPqDirectionsToDrone => 'Directions to drone';

  @override
  String get dtRtlRequested => 'Drone return requested (RTL)';

  @override
  String get dtRtlAccepted => 'Drone accepted the RTL command';

  @override
  String get dtRtlReturning => 'Drone is flying back to the station';

  @override
  String get dtRtlCompleted => 'Drone is back at the station';

  @override
  String get dtRtlFailed =>
      'Waiting for the technician to bring the drone back';

  @override
  String get dtRtlManual =>
      'Waiting for the technician to bring the drone back';

  @override
  String get dtConfirmReturnAction => 'Confirm drone is back at the station';

  @override
  String get dtConfirmReturnHint =>
      'Bring the drone back to the station, then confirm. Only then does the system open the post-drop drone safety inspection ticket.';

  @override
  String dtConfirmReturnTitle(Object drone) {
    return 'Is drone $drone back at the station?';
  }

  @override
  String get dtConfirmReturnBody =>
      'Only confirm once the drone has landed safely at the station. After you confirm, the post-drop drone safety inspection ticket is created.';

  @override
  String get dtConfirmReturnDone =>
      'Drone return confirmed — safety inspection ticket created.';

  @override
  String dtIncidentNumber(Object id) {
    return 'Incident #$id';
  }

  @override
  String dtIncDroneStatus(Object drone, Object status) {
    return 'Drone $drone · $status';
  }

  @override
  String dtIncReturn(Object status) {
    return 'Return: $status';
  }

  @override
  String dtIncReportedAt(Object time) {
    return 'Reported at $time';
  }

  @override
  String get dtIncDetailUnsupported =>
      'The server doesn\'t support incident details yet.';

  @override
  String dtIncSheetTitle(Object code) {
    return 'Parcel drop incident $code';
  }

  @override
  String get dtIncStatusRow => 'Status';

  @override
  String get dtIncReturnRow => 'Return';

  @override
  String get dtIncParcelRow => 'Parcel';

  @override
  String get dtIncRecoveryRow => 'Parcel recovery';

  @override
  String get dtIncDescriptionRow => 'Description';

  @override
  String get dtIncDropLocationRow => 'Reported drop location';

  @override
  String get dtIncTelemetryStale => ' (stale telemetry)';

  @override
  String get dtIncNoCoordinates => 'No coordinates';

  @override
  String get dtIncRecoveryStationRow => 'Recovery station';

  @override
  String get dtIncWaitingDrone => ' (waiting for drone)';

  @override
  String dtIncRecoveryTitle(Object code) {
    return 'Recover incident $code';
  }

  @override
  String get dtIncOpenRecovery => 'Open search & recovery task';

  @override
  String get dtIncTimeline => 'Timeline';

  @override
  String get dtCamTitle => 'Live camera monitoring';

  @override
  String get dtCamGatewayUnavailable =>
      'The camera gateway isn\'t available. You can still report an incident manually and take real photos.';

  @override
  String get dtCamBattery => 'Battery';

  @override
  String get dtCamFlightMode => 'Flight mode';

  @override
  String get dtCamAltitude => 'Altitude';

  @override
  String get dtCamArucoHeight => 'Height to ArUco marker';

  @override
  String dtCamArucoReleaseAt(Object max) {
    return 'release at ≤ $max m';
  }

  @override
  String get dtCamArucoOk => 'Low enough — the drone may release';

  @override
  String dtCamArucoTooHigh(Object delta) {
    return 'Too high — descend $delta m more';
  }

  @override
  String get dtCamArucoNotVisible => 'Camera does not see an ArUco marker';

  @override
  String dtCamArucoOtherMarker(Object id) {
    return 'Not the target box marker #$id';
  }

  @override
  String get dtCamArucoDisabled => 'Release height check is off';

  @override
  String get dtCamArucoNoData => 'Drone Pi is not sending the marker height';

  @override
  String get dtCamSpeed => 'Speed';

  @override
  String get dtCamHeading => 'Heading';

  @override
  String get dtCamMeasuredAt => 'Measured at';

  @override
  String get dtCamReportDrop => 'Report parcel drop';

  @override
  String get dtCamNoData => 'No data';

  @override
  String get dtCamNoTelemetry => 'No telemetry received';

  @override
  String get dtCamOnline => 'Online';

  @override
  String get dtCamStale => 'Stale / disconnected';

  @override
  String dtCamSatellites(Object count) {
    return '$count satellites';
  }

  @override
  String get dtCamNoFix => 'no fix';

  @override
  String get dtCamConfirmDropTitle => 'Confirm parcel drop report';

  @override
  String get dtCamDropWarning =>
      'This stops the current delivery. RTL is only requested when telemetry and safety conditions are valid.';

  @override
  String get dtCamObservation => 'Observation *';

  @override
  String get dtCamPhotoLabel => 'Camera / scene photo';

  @override
  String get dtCamPhotoHelper =>
      'Optional when the camera is disconnected; don\'t use fake photos.';

  @override
  String get dtCamEnterObservation => 'Describe what you observed.';

  @override
  String get dtCamHandledElsewhere =>
      'This flight was already reported as a parcel drop (or stopped) elsewhere. Follow it under \"Parcel drop incidents\" in the Dispatch tab.';

  @override
  String get dtCamDropCreated =>
      'Parcel drop incident created and delivery stopped. Follow it under \"Parcel drop incidents\" in the Dispatch tab.';

  @override
  String get dtCamOrder => 'Order';

  @override
  String get dtCamNoDataYet => 'No data yet';

  @override
  String get dtCamJourneyStage => 'Flight stage';

  @override
  String get dtCamStaleNotConnected => 'Stale / not connected';

  @override
  String get dtCamSavedLocation => 'Location saved to ticket';

  @override
  String get dtCamSimulated => ' · FPT HCM simulation';

  @override
  String get dtCamEstimatedLocation =>
      'Estimated from the flight route (no reliable GPS yet)';

  @override
  String get dtCamAutoRecorded => 'Data recorded on the ticket automatically';

  @override
  String get dtCamOfflineHint =>
      'Telemetry is offline: the ticket stores a location estimated from the flight route, and the recovery technician confirms the real coordinates on site.';

  @override
  String get dtCamLive => 'Live';

  @override
  String get dtCamUnavailable => 'Unavailable';

  @override
  String get dtCamError => 'Connection error';

  @override
  String get dtCamConnecting => 'Connecting';

  @override
  String get dtCamStageLaunching => 'Launching';

  @override
  String get dtCamStageDeparted => 'Left the station';

  @override
  String get dtCamStageEnRoute => 'Flying to the receiving locker';

  @override
  String get dtCamStageApproaching => 'Approaching the receiving locker';

  @override
  String get dtCamStageArrived => 'Arrived at the receiving locker';

  @override
  String get dtMavTakeoff => 'Takeoff';

  @override
  String get dtMavWaypoint => 'Fly to point';

  @override
  String get dtMavLoiterTime => 'Loiter (time)';

  @override
  String get dtMavLoiterTurns => 'Loiter (turns)';

  @override
  String get dtMavLoiterUnlim => 'Loiter indefinitely';

  @override
  String get dtMavRtl => 'Return to launch (RTL)';

  @override
  String get dtMavLand => 'Land';

  @override
  String get dtMavChangeSpeed => 'Change speed';

  @override
  String get dtMavHoldAtPoint => 'Hold at point';

  @override
  String get dtMavDuration => 'Duration';

  @override
  String get dtMavTurns => 'Turns';

  @override
  String get dtMavSpeed => 'Speed';

  @override
  String get dtMavSeconds => 's';

  @override
  String get dtMavTurnsUnit => 'turns';

  @override
  String get dtFcConfirmArm => 'Arm the motors? The propellers will spin.';

  @override
  String get dtFcConfirmDisarm =>
      'Disarm the motors? If the drone is flying, it will fall.';

  @override
  String get dtFcConfirmRtl =>
      'Switch to RTL: the drone flies back to the launch point?';

  @override
  String get dtFcConfirmLoiter =>
      'Switch to LOITER: the drone holds its position?';

  @override
  String get dtFcConfirmGuided =>
      'Switch to GUIDED: the drone takes control commands from the app?';

  @override
  String get dtFcConfirmAuto =>
      'Switch to AUTO: the drone runs the loaded mission?';

  @override
  String get dtFcConfirmTakeoff => 'Take off to the entered altitude?';

  @override
  String get dtFcNotConnected => 'Not connected to a flight controller.';

  @override
  String get dtFcPeerUnknown =>
      'Drone address unknown — waiting for the drone\'s first packet.';

  @override
  String get dtFcNoHeartbeat => 'No heartbeat received from the drone yet.';

  @override
  String get dtFcHeartbeatLost =>
      'Lost heartbeat from the drone (over 3 seconds).';

  @override
  String get dtFcMissionLocked =>
      'The drone you\'re in charge of is on a delivery mission — manual commands are locked.';

  @override
  String get dtFcPending =>
      'Waiting for the drone to respond to the previous command.';

  @override
  String get dtFcAlreadyArmed => 'The drone is already armed.';

  @override
  String get dtFcNotArmed => 'The drone isn\'t armed.';

  @override
  String get dtFcTakeoffNeedsArm => 'Take off only when the drone is armed.';

  @override
  String dtFcTakeoffNeedsGuided(Object mode) {
    return 'Take off only in GUIDED mode (current: $mode).';
  }

  @override
  String get dtFcEnterAltitude => 'Enter an altitude (m).';

  @override
  String dtFcMinAltitude(Object value) {
    return 'Minimum altitude is $value m.';
  }

  @override
  String dtFcMaxAltitude(Object value) {
    return 'Maximum altitude is $value m.';
  }

  @override
  String get dtFcResultAccepted => 'Accepted (ACCEPTED)';

  @override
  String get dtFcResultTempRejected =>
      'Temporarily rejected (TEMPORARILY_REJECTED)';

  @override
  String get dtFcResultDenied => 'Denied (DENIED)';

  @override
  String get dtFcResultUnsupported => 'Unsupported (UNSUPPORTED)';

  @override
  String get dtFcResultFailed => 'Failed (FAILED)';

  @override
  String get dtFcResultInProgress => 'In progress (IN_PROGRESS)';

  @override
  String get dtFcResultCancelled => 'Cancelled (CANCELLED)';

  @override
  String dtFcResultCode(Object code) {
    return 'Result code $code';
  }

  @override
  String get dtFcLinkClosed => 'Link closed.';

  @override
  String dtFcDone(Object command) {
    return '$command: the drone carried it out';
  }

  @override
  String dtFcSwitched(Object command, Object mode) {
    return '$command: the drone switched to $mode';
  }

  @override
  String dtFcTimeout(Object command) {
    return '$command: timed out — no response from the drone';
  }

  @override
  String dtFcSent(Object command) {
    return '$command: sent, waiting for the drone to respond…';
  }

  @override
  String dtFdBusyDrone(Object drone, Object order) {
    return '$drone (order $order)';
  }

  @override
  String dtFdMissionCheckFailed(Object error) {
    return 'Couldn\'t check the missions of the drone you\'re in charge of ($error). Only send commands if you\'re sure this connection isn\'t a drone that\'s delivering.';
  }

  @override
  String get dtFdUnlockTitle => 'Unlock manual commands?';

  @override
  String dtFdUnlockBody(Object drones) {
    return 'The drone you\'re in charge of is on a delivery mission: $drones.\n\nOnly unlock if you\'re sure the current connection is SITL or a different drone, NOT the drone that\'s delivering.';
  }

  @override
  String get dtFdKeepLocked => 'Keep locked';

  @override
  String get dtFdConfirmUnlock => 'I confirm, unlock';

  @override
  String get dtFdConnectTitle => 'Connect flight controller';

  @override
  String get dtFdConnectSubtitle =>
      'MAVLink over UDP/TCP — works with real ArduPilot/PX4 and SITL.';

  @override
  String get dtFdDroneAddressUdp =>
      'Drone address (leave empty = wait for the drone to send)';

  @override
  String get dtFdDroneAddress => 'Drone address';

  @override
  String get dtFdAddressHintUdp => '192.168.4.1 or empty';

  @override
  String get dtFdPort => 'Port';

  @override
  String get dtFdLocalPort => 'Local port';

  @override
  String get dtFdConnect => 'Connect';

  @override
  String get dtFdReceiving => 'Receiving telemetry';

  @override
  String get dtFdLinkedWaiting => 'Linked · waiting for data';

  @override
  String get dtFdConnecting => 'Connecting...';

  @override
  String get dtFdConnectionError => 'Connection error';

  @override
  String get dtFdDisconnected => 'Not connected';

  @override
  String get dtFdSitlOnlyBanner =>
      'Only use with SITL or a dedicated control link — the system doesn\'t control drones';

  @override
  String get dtFdAltRel => 'Alt (rel)';

  @override
  String get dtFdGroundSpeed => 'Ground speed';

  @override
  String get dtFdClimb => 'Climb';

  @override
  String get dtFdHeading => 'Heading';

  @override
  String get dtFdBattery => 'Battery';

  @override
  String dtFdConflictAcknowledged(Object drones) {
    return 'Warning: the drone you\'re in charge of is delivering ($drones). You confirmed this connection isn\'t that drone.';
  }

  @override
  String dtFdConflictLocked(Object drones) {
    return 'The drone you\'re in charge of is on a delivery mission ($drones). Manual commands are locked so the flight isn\'t disturbed.';
  }

  @override
  String get dtFdNotThatDrone => 'This connection isn\'t that drone';

  @override
  String dtFdSendCommandTitle(Object command) {
    return 'Send $command command?';
  }

  @override
  String dtFdSendCommandBody(Object message) {
    return '$message\n\nOnly send while connected to SITL or the flight team\'s dedicated control link.';
  }

  @override
  String get dtFdSendCommand => 'Send command';

  @override
  String dtFdNotSent(Object command, Object reason) {
    return '$command not sent: $reason';
  }

  @override
  String get dtFdTakeoffTitle => 'Confirm takeoff (GUIDED)';

  @override
  String dtFdTakeoffBody(Object min, Object max) {
    return 'The drone is armed and in GUIDED mode. Enter the takeoff altitude ($min–$max m):';
  }

  @override
  String get dtFdTakeoff => 'Take off';

  @override
  String dtMpTapToMovePoint(Object index) {
    return 'Tap the map to reposition point $index.';
  }

  @override
  String get dtMpRenameTitle => 'Flight plan name';

  @override
  String get dtMpRenameHint => 'E.g. Patrol zone A';

  @override
  String get dtMpSettingsTitle => 'Plan settings';

  @override
  String get dtMpDefaultAltitude => 'Default altitude for new points (m)';

  @override
  String get dtMpCruiseSpeed => 'Estimated cruise speed (m/s)';

  @override
  String get dtMpApply => 'Apply';

  @override
  String dtMpSavedToLibrary(Object name) {
    return 'Saved \"$name\" to the library.';
  }

  @override
  String get dtMpLibraryTitle => 'Flight plan library';

  @override
  String get dtMpLibraryEmptyTitle => 'No saved plans yet';

  @override
  String get dtMpLibraryEmptySubtitle =>
      'Save the current plan to reopen it later.';

  @override
  String dtMpOpened(Object name) {
    return 'Opened \"$name\".';
  }

  @override
  String dtMpPointsDistance(int count, Object distance) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points',
      one: '1 point',
    );
    return '$_temp0 · $distance';
  }

  @override
  String dtMpDeleted(Object name) {
    return 'Deleted \"$name\".';
  }

  @override
  String dtMpImported(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points',
      one: '1 point',
    );
    return 'Imported \"$name\" ($_temp0).';
  }

  @override
  String get dtMpNothingToExport => 'There are no waypoints to export.';

  @override
  String dtMpExported(Object path) {
    return 'File exported: $path';
  }

  @override
  String dtMpExportFailed(Object error) {
    return 'Couldn\'t export the file: $error';
  }

  @override
  String get dtMpHomeSet => 'Launch point (HOME) set at the map center.';

  @override
  String get dtMpConfirmClearAll => 'Delete all waypoints of the current plan?';

  @override
  String get dtMpConfirmNew =>
      'Create a new plan? Unsaved changes will be lost.';

  @override
  String get dtMpActionRename => 'Rename plan';

  @override
  String get dtMpActionSettings => 'Settings (altitude/speed)';

  @override
  String get dtMpActionSetHome => 'Set HOME at map center';

  @override
  String get dtMpActionSave => 'Save to library';

  @override
  String get dtMpActionOpen => 'Open from library';

  @override
  String get dtMpActionExportWaypoints => 'Export .waypoints file (QGC)';

  @override
  String get dtMpActionExportJson => 'Export JSON file';

  @override
  String get dtMpActionImport => 'Import from file';

  @override
  String get dtMpActionNew => 'New plan';

  @override
  String get dtMpActionClearAll => 'Delete all points';

  @override
  String dtMpWaypointList(Object count) {
    return 'Waypoint list ($count)';
  }

  @override
  String get dtMpNoWaypointsTitle => 'No waypoints yet';

  @override
  String get dtMpNoWaypointsSubtitle => 'Tap the map to add a point.';

  @override
  String get dtMpHomeTooltip => 'Launch point (HOME)';

  @override
  String get dtMpTapToMove => 'Tap the map to reposition the waypoint.';

  @override
  String get dtMpStatPoints => 'points';

  @override
  String get dtMpStatDistance => 'distance';

  @override
  String get dtMpStatEstimate => 'estimated';

  @override
  String get dtMpList => 'List';

  @override
  String get dtMpExportMission => 'Export mission';

  @override
  String get dtMpAgree => 'OK';

  @override
  String get dtMpZeroMinutes => '0 min';

  @override
  String get dtMpUnderOneMinute => '<1 min';

  @override
  String dtMpMinutes(Object minutes) {
    return '$minutes min';
  }

  @override
  String dtWpTitle(Object index, Object total) {
    return 'Waypoint $index/$total';
  }

  @override
  String get dtWpCommand => 'Command (MAVLink)';

  @override
  String get dtWpAltitude => 'Altitude (m, relative to launch point)';

  @override
  String get dtWpNoPositionHint =>
      'This command has no coordinates — it applies at the position of the previous waypoint in the list.';

  @override
  String get dtWpMoveOnMap => 'Move this point on the map';

  @override
  String get dtWpDelete => 'Delete waypoint';

  @override
  String get dtWpSave => 'Save changes';

  @override
  String get dtMcImportedPlan => 'Imported plan';

  @override
  String get dtMcMissingHeader =>
      'Missing \"QGC WPL 110\" header — not a valid mission file.';

  @override
  String dtMcMissingColumns(Object line, Object count) {
    return 'Line $line is missing columns (needs 12, has $count).';
  }

  @override
  String dtMcInvalidJson(Object error) {
    return 'Invalid JSON: $error';
  }

  @override
  String get dtMcBadJsonStructure => 'Invalid mission JSON structure.';

  @override
  String get dtMcCantReadFile => 'Couldn\'t read the selected file.';

  @override
  String get dtMcUnknownFormat =>
      'Unrecognized format (QGC WPL or mission JSON required).';

  @override
  String get dtMcSaveDialogTitle => 'Save mission file';

  @override
  String get dtMcNewPlan => 'New flight plan';

  @override
  String get dtMcPlan => 'Flight plan';

  @override
  String get dtWxCantConfirm => 'Couldn\'t confirm the route weather.';

  @override
  String get dtWxFlyable => 'OK to fly';

  @override
  String get dtWxNoForecast => 'No forecast yet';

  @override
  String get dtWxUnsafe => 'Not safe to fly';

  @override
  String get dtWxCheckOff =>
      'Weather check is off (testing) — flights are not blocked';

  @override
  String dtWxForecastStatus(Object status) {
    return 'Forecast: $status';
  }

  @override
  String dtWxWind(Object value) {
    return 'Wind $value km/h';
  }

  @override
  String dtWxGust(Object value) {
    return 'Gusts $value km/h';
  }

  @override
  String dtWxRain(Object value) {
    return 'Rain $value mm';
  }

  @override
  String dtWxForecastWindow(Object minutes) {
    return 'Forecast for the next $minutes min';
  }

  @override
  String dtWxUpdated(Object time) {
    return 'updated $time';
  }

  @override
  String dtWxSource(Object provider) {
    return 'source $provider';
  }

  @override
  String get dtWxRouteTitle => 'Route weather';

  @override
  String get dtWxReload => 'Reload';

  @override
  String get dtWxFromLocker => 'Departure locker';

  @override
  String get dtWxToLocker => 'Receiving locker';

  @override
  String get dtWxLoadingLockers => 'Loading locker weather…';

  @override
  String dtWxAllFlyable(Object count, Object minutes) {
    return 'All $count lockers can fly in the next $minutes min';
  }

  @override
  String dtWxSomeGrounded(Object unsafe, Object count) {
    return '$unsafe/$count lockers can\'t fly or have no forecast yet';
  }

  @override
  String get dtWxLockersTitle => 'Weather at drone lockers';

  @override
  String dtWxLockerNumber(Object id) {
    return 'Locker #$id';
  }

  @override
  String dtWxStationSuspended(Object reason) {
    return 'Station flights paused: $reason';
  }

  @override
  String dtObtTitle(Object count) {
    return 'Drone orders affected by this ticket ($count)';
  }

  @override
  String dtObtFailed(Object reason) {
    return 'Delivery not completed · $reason';
  }

  @override
  String dtObtBlocked(Object stage, Object reason) {
    return 'Blocked ($stage) · $reason';
  }

  @override
  String get sendStorageTime => 'Storage time';

  @override
  String sendStorageExtra(int included, int extra, String price) {
    return 'Sending fee covers $included h · $extra extra h: +$price';
  }

  @override
  String sendStorageIncluded(int hours, String price) {
    return 'Included in the $price sending fee ($hours h). Longer storage adds the extra hours at the compartment rental rate.';
  }

  @override
  String sendStorageHoursDays(int hours, int days) {
    return '$hours h ($days days)';
  }

  @override
  String ordSendStorageMaxed(int hours) {
    return 'This order is already at the $hours-hour storage limit and can\'t be extended.';
  }

  @override
  String get ordExtendSend => 'Extend storage';

  @override
  String ordSendExtendFee(String price) {
    return 'Extra fee: $price';
  }

  @override
  String get ordSendExtendPaidNote =>
      'This order is already paid: you\'ll pay for the extension next, and the pickup deadline moves once it\'s paid.';

  @override
  String ordPaySendExtension(int hours, String price) {
    return 'Pay for $hours h extension · $price';
  }

  @override
  String ordSendStoragePending(int hours, int pending) {
    return '$hours h (+$pending h awaiting payment)';
  }

  @override
  String custOrderMinutes(Object totalMinutes) {
    return '$totalMinutes min';
  }

  @override
  String custOrderHours(Object hours) {
    return '$hours h';
  }

  @override
  String custOrderHoursMinutes(Object hours, Object minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get custOrderTitle => 'Order details';

  @override
  String get custOrderLoading => 'Loading order details...';

  @override
  String get custOrderUpdated => 'Information updated';

  @override
  String custOrderCode(Object orderCode) {
    return 'Order #$orderCode';
  }

  @override
  String custOrderCreatedAt(Object toLocal) {
    return 'Created at: $toLocal';
  }

  @override
  String get custOrderOtpTitle => 'Locker code (OTP)';

  @override
  String get custOrderOtpHint =>
      'Use this code to open the locker at the kiosk';

  @override
  String get custOrderLockerInfo => 'Locker information';

  @override
  String get custOrderLockerId => 'Locker ID';

  @override
  String get custOrderBox => 'Box';

  @override
  String get custOrderLockerStatus => 'Locker status';

  @override
  String get custOrderItemType => 'Item type';

  @override
  String get custOrderItemFood => 'Food';

  @override
  String get custOrderItemOther => 'Other goods';

  @override
  String get custOrderBoxList => 'Boxes';

  @override
  String custOrderBoxCode(Object code) {
    return 'Code: $code';
  }

  @override
  String get custOrderCostTitle => 'Cost & payment';

  @override
  String get custOrderRentalTitle => 'Rental details';

  @override
  String get custOrderStart => 'Start';

  @override
  String get custOrderExpectedEnd => 'Expected end';

  @override
  String get custOrderCurrentRate => 'Current rental rate';

  @override
  String get custOrderAccruedFee => 'Accrued fee';

  @override
  String get custOrderTotalCollected => 'Total collected';

  @override
  String get custOrderVoucher => 'Voucher applied';

  @override
  String get custOrderRentedTime => 'Time rented';

  @override
  String get custOrderPayDebt => 'Pay outstanding fees';

  @override
  String get custOrderPaying => 'Processing payment...';

  @override
  String get custOrderPaySuccess => 'Payment successful!';

  @override
  String get custOrderPaySuccessMsg =>
      'The overdue fee has been paid. You can now open the locker to collect your items.';

  @override
  String get custOrderPayFailed => 'Payment failed';

  @override
  String get custOrderPayFailedMsg =>
      'The overdue fee payment did not go through. Please check and try again.';

  @override
  String get custOrderJamWarning => 'WARNING: The locker door is jammed!';

  @override
  String get custOrderJamWarningMsg =>
      'The system detected that the box is jammed. Please contact technical support right away or check the box again.';

  @override
  String get custOrderAutoCancelNote =>
      'Note: the system will cancel the order automatically if the driver waits too long at the pickup point.';

  @override
  String get custOrderTempOpen => 'Open locker temporarily';

  @override
  String get custOrderReturn => 'Return locker';

  @override
  String get custOrderNewCode => 'Create a new unlock code';

  @override
  String get custOrderCancel => 'Cancel order';

  @override
  String get custOrderCancelConfirmTitle => 'Confirm cancellation';

  @override
  String get custOrderCancelConfirmMsg =>
      'Are you sure you want to cancel this order? A cancellation fee will be charged and the rest refunded.';

  @override
  String get custOrderNo => 'No';

  @override
  String get custOrderConfirm => 'Confirm';

  @override
  String get custOrderInvalidCode => 'Invalid order code';

  @override
  String get custOrderCanceling => 'Cancelling order...';

  @override
  String get custOrderCanceled => 'Order cancelled';

  @override
  String get custOrderCreatingCode => 'Creating a new code...';

  @override
  String get custOrderCodeCreated => 'Code created!';

  @override
  String get custOrderLockerNotFound => 'Locker information not found';

  @override
  String get custOrderNoStation => 'No locker station information';

  @override
  String get custOrderLoadingLocker => 'Loading locker information...';

  @override
  String get custOrderLockerDetailFallback =>
      'Could not load locker details, using the ID instead';

  @override
  String get custOrderLockedForDebt =>
      'The locker is locked because of unpaid fees. Please pay to keep using it.';

  @override
  String get custOrderPayToOpen => 'Pay to open the locker';

  @override
  String get custOrderReturnConfirmTitle => 'Confirm locker return';

  @override
  String get custOrderReturnConfirmMsg =>
      'Are you sure you want to return the locker now? Once confirmed, the box opens and the rental ends.';

  @override
  String get custOrderCancelAction => 'Cancel';

  @override
  String get custOrderOpening => 'Opening locker...';

  @override
  String custOrderError(Object message) {
    return 'Error: $message';
  }

  @override
  String get custOrderTempOpenSent => 'Temporary open command sent!';

  @override
  String get custOrderReturning => 'Returning locker...';

  @override
  String get custOrderReturned => 'Locker returned!';

  @override
  String get custOrderPickupAddress => 'Pickup address';

  @override
  String get custOrderOriginLocker => 'Origin locker';

  @override
  String get custOrderLoadingShort => 'Loading...';

  @override
  String get custOrderDestinationLocker => 'Destination locker';

  @override
  String get custOrderRouteInfo => 'Route information';

  @override
  String custOrderPickedUpAt(Object toLocal) {
    return 'Picked up: $toLocal';
  }

  @override
  String get custOrderNotPickedUp => 'Picked up: not yet';

  @override
  String custOrderReceivedAt(Object toLocal) {
    return 'Received: $toLocal';
  }

  @override
  String get custOrderNotReceived => 'Received: not yet';

  @override
  String get custOrderReceiverInfo => 'Receiver information';

  @override
  String get custOrderFullName => 'Full name';

  @override
  String get custOrderPhone => 'Phone number';

  @override
  String get custOrderReceiverAddress => 'Delivery address';

  @override
  String get custOrderPickupPhotos => 'Pickup photos';

  @override
  String get custOrderMap => 'Map';

  @override
  String get custOrderMapFailed => 'Could not open the map.';

  @override
  String get custOrderAutoCancelling =>
      'The order is being cancelled automatically because it is overdue.';

  @override
  String get custOrderStoreWaitTime => 'Time left to store the parcel';

  @override
  String get custOrderAutoCancelIn =>
      'The order will be cancelled automatically in:';

  @override
  String get custOrderCodeFailed => 'Could not create a new code';

  @override
  String get dbLockerInactive => 'Not active';

  @override
  String get dbPadMaintenance => 'Landing pad under maintenance';

  @override
  String get dbPadFault => 'Landing pad faulty';

  @override
  String get forceOpenUnconfirmed =>
      'The locker hasn\'t confirmed the box opened — it may still be closed. Please check at the locker and try again.';

  @override
  String get ordPayStorageFeeShort => 'Pay storage fee';

  @override
  String ordPayStorageFee(Object amount) {
    return 'Pay storage fee ($amount)';
  }

  @override
  String get ordPickupAtCounter => 'Collect at the counter';

  @override
  String get ordPickupAtCounterBody =>
      'Your items are being held at the counter. Go to the counter and read out the last 4 digits of your registered phone so staff can verify you. Staff will hand over the items and complete the order.';

  @override
  String ordStoragePaidGoToCounter(Object amount) {
    return 'Paid $amount. Go to the counter and read out the last 4 digits of your registered phone so staff can verify you. Staff will hand over the items and complete the order.';
  }

  @override
  String get apiErrBleOrderForbidden =>
      'This account can\'t open the box for this order.';

  @override
  String get apiErrBleOrderNotOpenable =>
      'This order can\'t open its box in its current status.';

  @override
  String get apiErrOrderNotFound =>
      'Order not found (it may have been cancelled or changed).';

  @override
  String get bleOrderIntro =>
      'Your phone sends the open code straight to the locker over Bluetooth — stand right next to it (within 2 m).';

  @override
  String get bleOrderNotOpened => 'Couldn\'t open with Bluetooth';

  @override
  String get bleOrderRetry => 'Retry Bluetooth';

  @override
  String get bleOrderTurnOn => 'Turn on Bluetooth';

  @override
  String get bleOrderTurnOnIos =>
      'Open Control Center or Settings to turn on Bluetooth, then tap Retry Bluetooth.';

  @override
  String get bleOrderKioskBody =>
      'Hold this QR code to the kiosk scanner or enter the PIN on the kiosk screen.';

  @override
  String get bleOrderOtherWays => 'Or choose another way to open';

  @override
  String get bleOrderUseQr => 'Scan QR code';

  @override
  String get bleOrderUseQrBody =>
      'Scan the QR sticker on the locker — the box opens over the Internet.';

  @override
  String get bleOrderUseOtp => 'Use OTP code';

  @override
  String get bleOrderUseOtpBody =>
      'Enter the OTP on the kiosk screen or hold the order\'s QR code to its scanner.';

  @override
  String get bleOrderUseRentalPin => 'Use Access PIN';

  @override
  String get bleOrderUseRentalPinBody =>
      'Enter your Access PIN on the kiosk screen (reusable for the whole rental) or hold the order QR code to the scanner.';

  @override
  String get instListTitle => 'Locker installation';

  @override
  String get instListEmpty => 'No installation jobs assigned to you.';

  @override
  String get instListHint =>
      'Jobs assigned by the admin. A locker goes live only after the admin approves commissioning.';

  @override
  String get instHomeButton => 'Locker installation';

  @override
  String instHomeBanner(Object count) {
    return 'You have $count open locker installation job(s)';
  }

  @override
  String instScheduledAt(Object time) {
    return 'Scheduled: $time';
  }

  @override
  String instProgress(Object done, Object total) {
    return '$done/$total steps done';
  }

  @override
  String instReturnedReason(Object reason) {
    return 'Returned by admin: $reason';
  }

  @override
  String get instStatusScheduled => 'Scheduled';

  @override
  String get instStatusInProgress => 'In progress';

  @override
  String get instStatusSubmitted => 'Awaiting review';

  @override
  String get instStatusApproved => 'Approved';

  @override
  String get instStatusCancelled => 'Cancelled';

  @override
  String instFilterOpenCount(Object count) {
    return 'Open ($count)';
  }

  @override
  String instFilterClosedCount(Object count) {
    return 'Completed ($count)';
  }

  @override
  String instApprovedAt(Object time) {
    return 'Approved at $time';
  }

  @override
  String get instCheckPassed => 'Passed';

  @override
  String get instCheckFailed => 'Failed';

  @override
  String get instCheckNotApplicable => 'N/A';

  @override
  String get instCheckPending => 'Pending';

  @override
  String get instByAuto => 'Verified automatically from locker data';

  @override
  String get instByTechnician => 'Confirmed by technician';

  @override
  String get instByTechnicianPhoto =>
      'Confirmed by technician — photo required';

  @override
  String instChecklistTitle(Object done, Object total) {
    return 'Commissioning checklist ($done/$total)';
  }

  @override
  String instPowerSource(Object value) {
    return 'Power: $value';
  }

  @override
  String instNetwork(Object value) {
    return 'Network: $value';
  }

  @override
  String instCabinet(Object value) {
    return 'Cabinet: $value';
  }

  @override
  String instSiteContact(Object value) {
    return 'Contact: $value';
  }

  @override
  String get instCall => 'Call';

  @override
  String get instScheduledHint =>
      'Tap Start installation once on site. The locker is hidden from customers.';

  @override
  String get instSubmittedHint => 'Submitted — waiting for admin review.';

  @override
  String get instApprovedHint => 'Approved — the locker is live.';

  @override
  String get instCancelledHint => 'This job was cancelled.';

  @override
  String get instIotUnavailable =>
      'Could not read locker data — automatic steps show the previous result. Pull to retry.';

  @override
  String get instStart => 'Start installation';

  @override
  String get instStarted => 'Installation started';

  @override
  String get instSubmit => 'Submit for review';

  @override
  String instSubmitNotReady(Object count) {
    return '$count item(s) left';
  }

  @override
  String get instSubmitTitle => 'Submit for review?';

  @override
  String get instSubmitBody =>
      'The admin checks the checklist and photos, then approves to put the locker live.';

  @override
  String get instSubmitted => 'Submitted for review';

  @override
  String get instReasonHint => 'Enter a reason';

  @override
  String instFailReasonTitle(Object step) {
    return 'Report failure: $step';
  }

  @override
  String instNaReasonTitle(Object step) {
    return 'Not applicable: $step';
  }

  @override
  String instPhotosAdded(Object count) {
    return 'Added $count photo(s)';
  }

  @override
  String get instDeletePhotoTitle => 'Delete this photo?';

  @override
  String get instPairAction => 'Bind controller';

  @override
  String get instPairAgain => 'Bind again';

  @override
  String get instPairSent =>
      'Bound — the locker is installing its layout and test-opening boxes';

  @override
  String get instPairTitle => 'Bind controller';

  @override
  String get instPairHint =>
      'An unbound Pi shows a \"LOCKR-PI:…\" QR on its kiosk screen. Scan it, or pick the matching MAC from the online list.';

  @override
  String get instPairScan => 'Scan QR';

  @override
  String get instPairPick => 'Pick from list';

  @override
  String get instPairBinding => 'Binding…';

  @override
  String get instPairInvalidQr =>
      'Not a controller pairing code — scan the QR on the locker\'s kiosk screen.';

  @override
  String get instPairNoCandidates =>
      'No online unbound Pi found. Power it on, connect the network and wait about a minute.';

  @override
  String get instPairPickHint =>
      'Match the MAC with the text under the kiosk QR.';

  @override
  String get instPairAlreadyThisLocker => 'Already bound to this locker';

  @override
  String instPairLastSeen(Object time) {
    return 'Last seen $time';
  }

  @override
  String get instPairBind => 'Bind';

  @override
  String get instLidOpen => 'Open lid';

  @override
  String get instLidClose => 'Close lid';

  @override
  String get instMarkNa => 'Not applicable';

  @override
  String get instUndoNa => 'Undo not applicable';

  @override
  String get instTakePhoto => 'Take photo';

  @override
  String get instConfirmPassed => 'Mark passed';

  @override
  String get instReportFailed => 'Report failure';

  @override
  String get instUndo => 'Undo';

  @override
  String get instUndoFailed => 'Clear failure';

  @override
  String get instAddPhoto => 'Add photo';

  @override
  String instBoxOpened(Object number) {
    return 'Box #$number opened';
  }

  @override
  String instBoxOpenFailed(Object number, Object reason) {
    return 'Box #$number did not open: $reason';
  }

  @override
  String get instBoxTestHint =>
      'Tap each box to test-open it, check the door pops and close it. Results come from the locker.';

  @override
  String get instBoxTestNeedController =>
      'Bind the controller before testing boxes.';

  @override
  String get instBoxTestAll => 'Test-open remaining boxes one by one';

  @override
  String instSitePhotos(Object count) {
    return 'Site photos ($count)';
  }

  @override
  String get instSitePhotosHint =>
      'At least 2 overview photos of the site are required. Long-press a photo to delete it.';

  @override
  String get instSitePhotosTitle => 'Site photos';

  @override
  String get instMissingTitle => 'Still missing before submitting';

  @override
  String instPhotoSheetTitle(Object step) {
    return 'Photos: $step';
  }

  @override
  String get instPhotoSheetHint => 'Up to 10 photos at a time';

  @override
  String instPhotoUpload(Object count) {
    return 'Upload $count photo(s)';
  }

  @override
  String get tourHeaderButton => 'Guide';

  @override
  String tourWelcomeTitle(Object name) {
    return 'Hi $name!';
  }

  @override
  String get tourWelcomeTitleNoName => 'Hi there!';

  @override
  String tourWelcomeBody(Object count) {
    return 'New to Lock.R? Take a quick look at the $count main areas, a few steps each.';
  }

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourSkipForever => 'Don\'t show again';

  @override
  String get tourStart => 'Start the guide';

  @override
  String get tourChoose => 'Pick the sections to see';

  @override
  String get tourWhatsNewTitle => 'New guides available';

  @override
  String tourWhatsNewBody(Object count) {
    return '$count areas are new or have changed since you last looked.';
  }

  @override
  String get tourLater => 'Later';

  @override
  String get tourStartNew => 'See what\'s new';

  @override
  String get tourStatusNew => 'New';

  @override
  String get tourStatusUpdated => 'Updated';

  @override
  String get tourStatusSeen => 'Seen';

  @override
  String get tourPickerTitle => 'User guide';

  @override
  String get tourPickerDescription =>
      'Pick an area to replay. The guide highlights each part of the screen.';

  @override
  String get tourView => 'View';

  @override
  String get tourOnlyOnWeb => 'On the admin web';

  @override
  String get tourAutoShow =>
      'Open guides automatically after sign-in or when there is something new';

  @override
  String tourViewNew(Object count) {
    return 'View $count new';
  }

  @override
  String tourViewSelected(Object count) {
    return 'View $count selected';
  }

  @override
  String get tourNext => 'Next';

  @override
  String get tourPrev => 'Back';

  @override
  String get tourDone => 'Done';

  @override
  String get tourNextGroup => 'Next section';

  @override
  String get tourClose => 'Close guide';

  @override
  String tourProgress(Object step, Object steps, Object group, Object groups) {
    return 'Step $step/$steps · Section $group/$groups';
  }

  @override
  String get tourMissing =>
      'This part isn\'t on your screen right now (there may be no data yet).';

  @override
  String get tourSettingsTitle => 'User guide';

  @override
  String get tourSettingsSubtitle =>
      'Replay the on-screen guide, turn automatic guides on or off';

  @override
  String get tourRoleAdmin => 'Administrator';

  @override
  String get tourRoleCustomer => 'Customer';

  @override
  String get tourRoleLockerTech => 'Locker technician';

  @override
  String get tourRoleDroneTech => 'Drone technician';

  @override
  String get tourOpenManual => 'Open the user manual';

  @override
  String get tourManualView => 'Manual';

  @override
  String get tourManualTitle => 'User manual';

  @override
  String get tourManualSubtitle =>
      'Each area has a one-line summary, a real screenshot with numbered red boxes, and one explanation per number.';

  @override
  String get tourManualOnWeb => 'On the admin web';

  @override
  String get tourManualOnApp => 'In the app';

  @override
  String get tourManualRunOnScreen => 'Show me on screen';

  @override
  String get tourManualNoImage => 'No screenshot for this part yet.';

  @override
  String get tourManualOnKiosk => 'At the locker (kiosk)';

  @override
  String get crOrderToReport => 'Order to report';

  @override
  String get crLockerOfOrder => 'The order\'s locker';

  @override
  String get crFixedByOrder => 'Set by the order';

  @override
  String get crBoxOfOrder => 'The order\'s box';

  @override
  String get crBoxInUseByOrder => 'This box is in use by this order';

  @override
  String get galleryCapturedAt => 'Taken at';

  @override
  String get galleryUploadedAt => 'Uploaded at';

  @override
  String get qrTestOpenSent => 'Open command sent';

  @override
  String get qrTestOpenRejected => 'The locker did not accept the open command';

  @override
  String txNetWithCount(String amount, int count) {
    return '$amount ($count txns)';
  }

  @override
  String get roleSwitchTitle => 'Switch role';

  @override
  String roleSwitchSubtitle(String role) {
    return 'Current: $role';
  }

  @override
  String get rolePickerTitle => 'Choose a role';

  @override
  String get rolePickerMessage =>
      'This account has several roles. Choose one to continue — you can switch any time in Profile.';

  @override
  String get roleCurrentBadge => 'Current';

  @override
  String get roleNameCustomer => 'Customer';

  @override
  String get roleNameLockerTech => 'Locker technician';

  @override
  String get roleNameDroneTech => 'Drone technician';

  @override
  String get roleNameAdmin => 'Administrator';

  @override
  String get roleDescCustomer =>
      'Send parcels, rent boxes, pick up and track orders.';

  @override
  String get roleDescLockerTech =>
      'Maintain locker boxes and IoT devices, handle locker tickets.';

  @override
  String get roleDescDroneTech =>
      'Dispatch and maintain drones, handle drone tickets.';

  @override
  String get roleDescAdmin => 'Manage the system on the web console.';

  @override
  String roleSwitched(String role) {
    return 'Switched to $role';
  }

  @override
  String get bankAutofill => 'Fills in account, amount and memo';

  @override
  String get techHomeRoleBadge => 'Locker Tech';

  @override
  String get dtRoleBadge => 'Drone Tech';

  @override
  String get techHomeCellTypeXl => 'XL';

  @override
  String get techHomeMaintenanceNote => 'Maintenance inspection note:';

  @override
  String get techUiDroneOneTime => 'One-time Drone';

  @override
  String get techUiDroneOneTimePlan => 'One-time drone maintenance';

  @override
  String get techUiDroneOneTimeNote =>
      'One-time drone maintenance task; inspection results are saved to the operations record.';

  @override
  String get ordCodeHandedOverNote =>
      'The locker pickup code has been handed over to the recipient via email. You can only view details, extend storage, or resend the email — you cannot open the box yourself.';

  @override
  String get ordRentalExtendPaidNote =>
      'Paid order: you\'ll pay the extension right after this step; your rental deadline extends once payment completes.';

  @override
  String bankRetryBannerTitle(String app) {
    return 'Didn\'t auto-fill in $app?';
  }

  @override
  String bankRetryBannerDesc(String app) {
    return 'If the network was slow or $app asked for FaceID/fingerprint/password, unlock it first then tap Reopen, or scan the saved QR code.';
  }

  @override
  String bankReopenApp(String app) {
    return 'Reopen $app';
  }

  @override
  String get bankSaveQrGuide => 'Save QR & scan guide';

  @override
  String get pcTitle => 'Pickup checklist';

  @override
  String get pcIntro =>
      'Go in order: weigh → (sender pays any overweight surcharge) → inspect → handover signature → pickup code.';

  @override
  String get pcStepWeigh => '1. Weigh the parcel';

  @override
  String get pcWeighHint =>
      'Put the parcel on the scale, take a photo showing the parcel and the reading, then enter the grams.';

  @override
  String get pcWeightGrams => 'Scale reading (grams)';

  @override
  String get pcWeightInvalid => 'Enter a weight above 0 grams';

  @override
  String get pcScalePhoto => 'Photograph the parcel on the scale';

  @override
  String get pcRetakePhoto => 'Retake';

  @override
  String get pcNeedScalePhoto =>
      'A photo of the parcel on the scale is required';

  @override
  String get pcScaleUploadFailed =>
      'Could not upload the scale photo. Try again.';

  @override
  String get pcWeigh => 'Save weight';

  @override
  String get pcWeighedDone => 'Weight saved';

  @override
  String pcWeighed(String weight, String declared, String count) {
    return 'Weighed $weight (declared $declared) · attempt $count';
  }

  @override
  String get pcWithinTolerance => 'Matches the declaration — no surcharge.';

  @override
  String pcSurchargeDue(String amount) {
    return 'Heavier than declared: $amount surcharge. The sender pays by QR in their Lock.R app — this screen updates once paid.';
  }

  @override
  String pcSurchargePaid(String amount) {
    return 'The sender paid the $amount surcharge.';
  }

  @override
  String get pcWaitingPayment => 'Waiting for the sender to pay…';

  @override
  String get pcSenderRemovesItems => 'Sender removes items — weigh again';

  @override
  String get pcSenderDeclines => 'Sender declines to pay';

  @override
  String get pcDeclineTitle => 'Sender declines the surcharge?';

  @override
  String pcDeclineBody(String code) {
    return 'Do not take the parcel. Order $code closes as \"not completed\" and the sender gets back everything they paid. This cannot be undone.';
  }

  @override
  String get pcDeclineDone => 'Order closed · the sender will be refunded';

  @override
  String get pcStepInspect => '2. Inspect';

  @override
  String get pcAnomaliesHint => 'Mark any issues:';

  @override
  String get pcAnomalyBoxDented => 'Box already dented';

  @override
  String get pcAnomalyBoxTorn => 'Box already torn';

  @override
  String get pcAnomalyWet => 'Parcel is wet';

  @override
  String get pcAnomalyPoorPackaging => 'Poorly packed';

  @override
  String get pcAnomalyNotInspected => 'Sender refused inspection';

  @override
  String get pcAnomalyOther => 'Other';

  @override
  String get pcNote => 'Note (required for \"Other\")';

  @override
  String get pcNeedNoteForOther => 'Describe the \"Other\" issue';

  @override
  String get pcStepSign => '3. Handover signature';

  @override
  String get pcSignerName => 'Signer\'s full name';

  @override
  String get pcNeedSignerName => 'Enter the signer\'s name';

  @override
  String get pcSignHere => 'The person handing over signs in the box below.';

  @override
  String get pcClearSignature => 'Clear';

  @override
  String get pcNeedSignature => 'The handover signature is required';

  @override
  String get pcSignatureUploadFailed =>
      'Could not upload the signature. Try again.';

  @override
  String get pcStepCode => '4. Pickup code';

  @override
  String get pcFinishWeighFirst =>
      'Weigh the parcel and wait for any surcharge to be paid before taking it.';

  @override
  String get pcSummaryTitle => 'Pickup check';

  @override
  String pcSummaryWeight(String weight, String declared) {
    return 'Weighed at pickup: $weight (declared $declared)';
  }

  @override
  String pcSummarySurcharge(String amount) {
    return 'Overweight surcharge: $amount';
  }

  @override
  String pcSummarySigner(String name) {
    return 'Handed over by: $name';
  }

  @override
  String pcSummaryAnomalies(String list) {
    return 'Issues: $list';
  }

  @override
  String get pcSummaryNoAnomalies => 'No issues noted';

  @override
  String get pcScalePhotoLabel => 'On the scale';

  @override
  String get pcSignatureLabel => 'Signature';

  @override
  String ddPickupSurchargeSender(String amount) {
    return 'The technician is with you. Pay an extra $amount so they can take the parcel, or remove items to weigh again. If you decline, the order closes and you get back everything you paid.';
  }

  @override
  String ddPickupSurchargeReceiver(String amount) {
    return 'Waiting for the sender to pay an extra $amount so the technician can take the parcel.';
  }

  @override
  String ddPickupSurchargeOperator(String amount) {
    return 'Waiting for the sender to pay an extra $amount before taking the parcel.';
  }

  @override
  String get dtDeclinePickupSurchargeTitle => 'Decline the surcharge?';

  @override
  String dtDeclinePickupSurchargeBody(String code) {
    return 'The technician will not take the parcel and order $code closes (not completed). A refund request is filed for everything you paid. This cannot be undone.';
  }

  @override
  String get dtDeclinePickupSurchargeConfirm => 'Decline and close order';

  @override
  String get dtDeclinePickupSurchargeDone =>
      'Order closed. What you paid will be refunded.';

  @override
  String lcHomeCheck(String weight) {
    return 'At pickup: weighed $weight';
  }

  @override
  String lcHomeAnomalies(String list) {
    return 'Issues at pickup: $list';
  }

  @override
  String lcHomeNote(String note) {
    return 'Pickup note: $note';
  }

  @override
  String lcMismatchPreview(String diff, String tolerance) {
    return '$diff off the pickup weight (over the $tolerance tolerance) — after loading, launch waits for admin approval.';
  }

  @override
  String get lcLoadingPhoto => 'Photo of the parcel on the drone';

  @override
  String get lcTakeLoadingPhoto => 'Photograph the loading';

  @override
  String get lcNeedLoadingPhoto => 'Take a photo of the parcel on the drone';

  @override
  String get lcUploadFailed => 'Could not upload the loading photo. Try again.';

  @override
  String get lcOperatorNote => 'Notes for the operator (optional)';

  @override
  String lcLoadedMismatch(String seal) {
    return 'Parcel loaded$seal. The station weight differs from pickup — launch waits for admin approval.';
  }

  @override
  String lcMismatchPending(String diff) {
    return 'Station weight is $diff off the pickup weight — launch waits for admin approval.';
  }

  @override
  String lcMismatchApproved(String diff) {
    return 'An admin approved the $diff weight difference — cleared to launch.';
  }

  @override
  String lcOperatorNoteLine(String note) {
    return 'Operator note: $note';
  }

  @override
  String get commonBackToEditForm => 'Back to edit';

  @override
  String get sendBackToEditQuestion => 'Back to edit details?';

  @override
  String sendBackToEditBody(Object minutes) {
    return 'The order isn\'t paid yet. Going back to edit your details cancels this temporary unpaid order (normally held $minutes minutes) to release the compartment while keeping all the details you entered.';
  }

  @override
  String get rentBackToEditQuestion => 'Back to edit details?';

  @override
  String rentBackToEditBody(Object minutes) {
    return 'The rental isn\'t paid yet. Going back to edit your details cancels this temporary unpaid order (normally held $minutes minutes) to release the compartment while keeping all your selections.';
  }

  @override
  String get dbBackToEditUnpaid =>
      'Payment wasn\'t completed. The unpaid draft was cancelled so you can edit your details.';

  @override
  String instCancelledReason(Object reason) {
    return 'Cancelled by admin: $reason';
  }

  @override
  String get techCabToolsOpen => 'Locker controls & logs';

  @override
  String get techCabToolsSubtitle =>
      'Lid home, stop lid, test-open a box; control and IoT logs';

  @override
  String get techCabToolsHint =>
      'Safe commands while you repair the locker. Lid tuning and hardware settings are done by an admin on the web.';

  @override
  String get techCabSafeCommands => 'Safe commands';

  @override
  String get techCabLidHome => 'Lid to home';

  @override
  String get techCabLidStop => 'Stop lid';

  @override
  String get techCabTestOpen => 'Test-open box';

  @override
  String techCabTestOpenBox(Object box) {
    return 'Test-open box $box';
  }

  @override
  String get techCabLidHomeConfirm =>
      'Send the sliding lid to its home position? Make sure no hands or objects are in its path.';

  @override
  String techCabTestOpenConfirm(Object box) {
    return 'Test-open box $box? A box holding a customer\'s parcel will not open.';
  }

  @override
  String get techCabPickBox => 'Choose a box to test-open';

  @override
  String get techCabNoFreeBox =>
      'No box can be test-opened (boxes holding parcels are skipped).';

  @override
  String get techCabResultOk => 'The locker accepted the command';

  @override
  String get techCabResultTimeout =>
      'The locker did not respond — check its power and network';

  @override
  String techCabResultFailed(Object message) {
    return 'The locker could not run the command: $message';
  }

  @override
  String get techCabControlLogs => 'Control log';

  @override
  String get techCabAccessLogs => 'IoT log';

  @override
  String get techCabLogsEmpty => 'No entries yet';

  @override
  String get techCabSourceCabinet => 'At the locker';

  @override
  String get techCabSourceRemote => 'From app / web';

  @override
  String techCabBoxLabel(Object box) {
    return 'Box $box';
  }

  @override
  String techCabActBoxOpen(Object box) {
    return 'Open box $box';
  }

  @override
  String techCabActBoxTest(Object box) {
    return 'QR test-open box $box';
  }

  @override
  String get techCabActLidOpen => 'Open lid';

  @override
  String get techCabActLidClose => 'Close lid';

  @override
  String techCabActLidJog(Object revs) {
    return 'Run lid $revs turns';
  }

  @override
  String get techCabActLidTune => 'Tune lid';

  @override
  String get techCabCredHardware => 'Hardware alert';

  @override
  String get techCabStatusOk => 'Success';

  @override
  String get techCabStatusTimeout => 'No response';

  @override
  String get techCabStatusFailed => 'Failed';

  @override
  String get techCabErrForbidden =>
      'You neither look after this locker nor hold one of its tickets.';

  @override
  String get techCabErrBoxInUse =>
      'This box holds an order\'s parcel, so it cannot be test-opened. Use Emergency open to take the parcel out.';

  @override
  String get dtFlightHistory => 'Flight history';

  @override
  String dtFlightHistoryOf(Object drone) {
    return 'Flights of $drone, newest first';
  }

  @override
  String get dtFlightHistoryEmpty => 'This drone has not flown yet';

  @override
  String get dtFlightHandledByMe => 'Handled by you';

  @override
  String dtFlightHandledBy(Object name) {
    return 'Technician: $name';
  }

  @override
  String dtFlightLaunchedAt(Object time) {
    return 'Took off $time';
  }

  @override
  String dtFlightEndedAt(Object time) {
    return 'Ended $time';
  }

  @override
  String dtFlightBattery(Object percent) {
    return 'Battery at take-off $percent%';
  }

  @override
  String get dtHistoryLoadMore => 'Load more';

  @override
  String get dtOrderHistory => 'Finished orders';

  @override
  String get dtOrderHistoryHint =>
      'Completed, cancelled or expired orders you handled, newest first';

  @override
  String get dtOrderHistoryEmpty => 'You have no finished orders yet';

  @override
  String dtOrderHistoryUpdated(Object time) {
    return 'Updated $time';
  }

  @override
  String get dtCommLogTitle => 'Drone – locker log';

  @override
  String get dtCommLogHint =>
      'Messages between the drone and the locker for this order, newest first. Tap to view.';

  @override
  String get dtCommLogEmpty => 'No drone–locker messages yet';

  @override
  String dtCommLogCount(Object count) {
    return '$count messages';
  }

  @override
  String get dtStationPause => 'Pause flights at this station';

  @override
  String get dtStationPauseOffDuty => 'Go on shift to pause flights here';

  @override
  String dtStationPauseTitle(Object station) {
    return 'Pause flights at $station?';
  }

  @override
  String get dtStationPauseBody =>
      'Drones will no longer take off from or land at this station. Only an admin can resume it; admins are notified right away.';

  @override
  String get dtStationPauseReason => 'Reason';

  @override
  String get dtStationPauseNote => 'Describe the situation (required)';

  @override
  String get dtStationReasonWeather => 'Bad weather';

  @override
  String get dtStationReasonLandingPad => 'Landing pad unsafe';

  @override
  String get dtStationReasonAirspace => 'Airspace restriction';

  @override
  String get dtStationReasonOperational => 'Operational reason';

  @override
  String get dtStationReasonOther => 'Other reason';

  @override
  String get dtStationPauseConfirm => 'Pause flights';

  @override
  String get dtStationPaused =>
      'Flights are paused at the station. An admin will resume them when it is safe.';

  @override
  String get dtStationErrOffDuty =>
      'Go on shift before pausing flights at a station.';

  @override
  String get dtStationErrNotYours =>
      'You can only pause the station of a drone you look after or of a flight you are running.';

  @override
  String get dtStationErrAlready => 'This station is already paused.';

  @override
  String get dtStationErrNote => 'Say why flights must stop at the station.';

  @override
  String get dtErrDroneNotYours =>
      'Only the technician who looks after this drone can see its flight history.';

  @override
  String get dtErrReportRoutedToOther =>
      'This report is routed to another technician.';

  @override
  String get dtErrOffDutyClaim =>
      'You are off shift. Go on shift before claiming a ticket.';

  @override
  String get dtRdSystemReporter => 'System';

  @override
  String get dtReportIncidentAction => 'Report drone incident';

  @override
  String get dtReportIncidentTitle => 'Report drone incident';

  @override
  String get dtReportIncidentIntro =>
      'Open a new incident ticket with photos; the drone will move to Fault until resolved.';

  @override
  String get dtReportIncidentSelectDrone => 'Select drone';

  @override
  String get dtReportIncidentTitleLabel => 'Incident title';

  @override
  String get dtReportIncidentTitleHint =>
      'e.g. Cracked propeller, altitude sensor fault...';

  @override
  String get dtReportIncidentDescLabel => 'Detailed description';

  @override
  String get dtReportIncidentDescHint => 'Describe symptoms and impact...';

  @override
  String get dtReportIncidentPhotosLabel => 'Evidence photos (optional)';

  @override
  String get dtReportIncidentNoDrone =>
      'No eligible drone available right now (in-flight drones must be reported from the active mission).';

  @override
  String get dtReportIncidentTitleRequired => 'Incident title is required';

  @override
  String get dtReportIncidentDescRequired => 'Incident description is required';

  @override
  String dtReportIncidentCreated(Object id) {
    return 'Incident ticket RPT-$id created';
  }

  @override
  String get dtReportIncidentCreatedGeneric => 'Drone incident report created';

  @override
  String get processTitle => 'Handling procedures';

  @override
  String get processSubtitle =>
      'A flowchart for each situation: who does each step, on which screen, and where it branches.';

  @override
  String get processMenuSubtitle =>
      'Flowcharts for each situation in your role';

  @override
  String get processSearch => 'Search situations…';

  @override
  String get processEmpty => 'No situation matches.';

  @override
  String get processLoadError =>
      'Could not load the procedures. Check your connection and try again.';

  @override
  String processCounts(Object steps, Object decisions) {
    return '$steps steps · $decisions decision points';
  }

  @override
  String processVersion(Object version, Object date) {
    return 'Version $version · $date';
  }

  @override
  String processRoleOf(Object role) {
    return 'Handling procedure · $role';
  }

  @override
  String get processActorYou => 'You';

  @override
  String get processActorSystem => 'System';

  @override
  String get processActorCustomer => 'Customer';

  @override
  String get processActorAdmin => 'Admin';

  @override
  String get processActorLockerTech => 'Locker technician';

  @override
  String get processActorDroneTech => 'Drone technician';

  @override
  String get processDecision => 'Decision';

  @override
  String get processTapHint =>
      'Tap a step to open its screen or follow the step-by-step guide.';

  @override
  String get processRecommended => 'Recommended';

  @override
  String get processEndsHere => 'Ends here';

  @override
  String get processEndsDone => 'Done';

  @override
  String get processOpenScreen => 'Open this screen';

  @override
  String get processRunGuide => 'Step-by-step guide';

  @override
  String get processOpenManual => 'Open user guide';

  @override
  String get processOnWeb => 'This step is done on the admin web.';

  @override
  String processSources(Object files) {
    return 'Source: knowledge base $files.';
  }

  @override
  String get processView => 'View handling procedure';

  @override
  String schedFilterAll(Object count) {
    return 'All ($count)';
  }

  @override
  String schedFilterOngoing(Object count) {
    return 'Active ($count)';
  }

  @override
  String schedFilterUpcoming(Object count) {
    return 'Not started ($count)';
  }

  @override
  String schedFilterEnded(Object count) {
    return 'Ended ($count)';
  }

  @override
  String schedFilterSubstitute(Object count) {
    return 'Substitute ($count)';
  }

  @override
  String schedFilterReassigned(Object count) {
    return 'Reassigned ($count)';
  }

  @override
  String get schedOtherTechnician => 'Another technician';

  @override
  String get schedReassignedLabel => 'Assigned to another technician';

  @override
  String get schedSubstituteDone => 'Inspected as substitute';

  @override
  String get schedSubstituteOnce => 'Substitute for this period';

  @override
  String get schedSubstitutedAway =>
      'This period was given to another technician';

  @override
  String get schedLifecycleOngoing => 'Active';

  @override
  String get schedLifecycleEnded => 'Ended';

  @override
  String get schedDeletedBadge => 'Deleted';

  @override
  String schedDeletedNotice(Object time) {
    return 'The admin deleted this schedule at $time; no more inspection reminders.';
  }

  @override
  String get schedDeletedNoticeNoTime =>
      'The admin deleted this schedule; no more inspection reminders.';

  @override
  String schedDeletedReason(Object reason) {
    return 'Reason: $reason';
  }

  @override
  String get schedLifecycleUpcoming => 'Not started';

  @override
  String schedEndDate(Object date) {
    return 'Ends: $date';
  }

  @override
  String schedLastDoneByYou(Object date) {
    return 'Your last inspection: $date';
  }

  @override
  String schedLastInspectedByYou(Object date) {
    return 'Your last inspection: $date';
  }

  @override
  String schedSubstituteDoneAt(Object date) {
    return 'You inspected as substitute: $date';
  }

  @override
  String schedLastDone(Object date) {
    return 'Last inspection: $date';
  }

  @override
  String get schedAwaitingAdminConfirm => 'Awaiting admin confirmation';

  @override
  String schedReassignedTo(Object name) {
    return 'Assigned to $name · You can only see your own history';
  }

  @override
  String get schedViewHistory => 'View history';

  @override
  String get schedReassignedBadge => 'Reassigned';

  @override
  String schedHandleReport(Object id) {
    return 'Handle ticket RPT-$id';
  }

  @override
  String get schedOtherTechThisPeriod => 'Another technician does this period';

  @override
  String get schedAwaitingAdminRecord => 'Awaiting admin review';

  @override
  String get schedNotDue => 'Not due yet';

  @override
  String schedDueSchedules(Object count) {
    return 'Periodic inspections due ($count)';
  }

  @override
  String schedLockerNumber(Object id) {
    return 'Locker #$id';
  }

  @override
  String schedAssignedToYou(Object count) {
    return 'Schedules assigned to you ($count)';
  }

  @override
  String schedAllKiosks(Object count) {
    return 'All kiosk lockers ($count)';
  }

  @override
  String get schedEmptyOngoing => 'No active schedules';

  @override
  String get schedEmptyUpcoming => 'No schedules waiting to start';

  @override
  String get schedEmptyEnded => 'No ended schedules yet';

  @override
  String get schedEmptyReassigned => 'No schedules moved to another technician';

  @override
  String get schedEmptySubstitute =>
      'No periods assigned to you as a substitute';

  @override
  String schedAssignedToOther(Object name) {
    return 'This schedule is assigned to another technician ($name)';
  }

  @override
  String schedPeriodGivenTo(Object name) {
    return 'The admin gave this overdue period to $name';
  }

  @override
  String schedSubstituteDoneNext(Object name) {
    return 'You inspected the assigned period — the next periods belong to $name';
  }

  @override
  String get schedAssignedToOtherTitle =>
      'Schedule assigned to another technician';

  @override
  String schedPlanOwnedBy(Object name) {
    return 'This plan now belongs to $name. You can only see the inspections you performed before.';
  }

  @override
  String get schedAwaitingAdmin => 'Awaiting admin review';

  @override
  String get schedStartDateLabel => 'Start date:';

  @override
  String get schedEndDateLabel => 'End date:';

  @override
  String get schedPeriodDueLabel => 'Period due:';

  @override
  String get schedNoRepeat => 'No further repeats';

  @override
  String schedAssignedToName(Object name) {
    return 'Assigned to: $name';
  }

  @override
  String get schedYourLastInspectionLabel => 'Your last inspection:';

  @override
  String get schedLastInspectionLabel => 'Last inspection:';

  @override
  String schedYourHistoryCount(Object count) {
    return 'Your inspection history ($count)';
  }

  @override
  String get schedYourHistory => 'Your inspection history';

  @override
  String schedTimes(Object count) {
    return '$count times';
  }

  @override
  String schedAssignedOnlyYourHistory(Object name) {
    return 'Assigned to $name — only your history is shown';
  }

  @override
  String get schedRecordedAwaitingAdmin =>
      'Inspection recorded — awaiting admin confirmation';

  @override
  String get schedPlanEnded => 'The inspection plan has ended';

  @override
  String schedNotDueUntil(Object date) {
    return 'Not due yet ($date)';
  }

  @override
  String schedLatestRound(Object n) {
    return 'Latest (#$n)';
  }

  @override
  String schedRound(Object n) {
    return 'Inspection #$n';
  }

  @override
  String get schedSubstituteTechnician => 'Substitute technician';

  @override
  String get schedRelatedTicketResolved =>
      'The related ticket has been resolved';

  @override
  String schedRemediatedAt(Object time) {
    return 'Fixed at: $time';
  }

  @override
  String schedReasonText(Object reason) {
    return 'Reason: $reason';
  }

  @override
  String schedReportResolved(Object id) {
    return 'Ticket RPT-$id (resolved)';
  }

  @override
  String schedViewReport(Object id) {
    return 'View ticket RPT-$id';
  }

  @override
  String schedResolveBeforeReview(Object id) {
    return 'Ticket RPT-$id must be resolved before the admin records the final result.';
  }

  @override
  String get schedNotRecordedByAdmin =>
      'The admin has not recorded the result yet.';

  @override
  String get schedAdministrator => 'Administrator';

  @override
  String get schedReviewedByAdmin => 'Reviewed by the administrator';

  @override
  String schedConfirmedBy(Object name, Object time) {
    return 'Confirmed by: $name · $time';
  }

  @override
  String schedAdminNote(Object note) {
    return 'Admin note: \"$note\"';
  }

  @override
  String get schedAdminPhotos => 'Admin review photos';

  @override
  String get counterPickupAwaitingTitle =>
      'Your items will be brought to the counter';

  @override
  String get counterPickupAwaitingBody =>
      'The pickup deadline passed long ago, so the items can no longer be collected at the locker. The locker technician in charge has been asked to take them out and bring them to the counter below. You will be notified (app and email) when they arrive — no need to go yet.';

  @override
  String get counterPickupInTransitTitle =>
      'Your items are on the way to the counter';

  @override
  String get counterPickupInTransitBody =>
      'The technician has taken the items out of the locker and is bringing them to the counter. You will be notified when the counter has received them.';

  @override
  String get counterPickupReadyTitle => 'Your items are at the counter';

  @override
  String get counterPickupReadyBody =>
      'Go to the counter below and read out the last 4 digits of your registered phone so staff can verify you. Staff take a photo at hand-over and complete the order.';

  @override
  String counterPickupOrderLine(Object code) {
    return 'Order $code';
  }

  @override
  String get counterPickupPlaceLabel => 'Pickup counter';

  @override
  String get counterPickupPlaceUnknown => 'The store counter of the locker';

  @override
  String get counterPickupDirections => 'Directions';

  @override
  String counterPickupCall(Object phone) {
    return 'Call $phone';
  }

  @override
  String get counterPickupBring =>
      'Bring your registered phone. Any amount still owed can be paid in the app or at the counter.';

  @override
  String counterPickupPay(Object amount) {
    return 'Pay $amount';
  }

  @override
  String get storageRetrievalAddPhoto => 'Photo of the items taken out';

  @override
  String get storageRetrievalPhotoHint =>
      'At least 1 photo of the items taken out of the cell is required.';

  @override
  String get storageRetrievalPhotoRequired =>
      'Take at least 1 photo of the items before confirming.';

  @override
  String get storageRetrievalNote => 'Note (optional)';

  @override
  String get storageRetrievalDone => 'Taken out';

  @override
  String get storageRetrievalDoneSnack =>
      'Put into storage. The admin will confirm and notify the customer.';

  @override
  String get storageRetrievalMissingHint =>
      'Cell empty when opened: do not tap \"Taken out\" — report the cell and tell the admin.';

  @override
  String get storageStepRetrieve => 'Take the items out of the cell';

  @override
  String get storageStepDeliver => 'Bring them to the counter storage';

  @override
  String get storageCodeLabel =>
      'OTP to open the cell (enter it at the locker)';

  @override
  String get storageCodeCopy => 'Copy code';

  @override
  String get storageCodeExpired => 'The code has expired or is missing';

  @override
  String storageCodeExpiresAt(Object time) {
    return 'Expires at $time';
  }

  @override
  String get storageCodeHint =>
      'On the locker screen choose \"Open / Pick up\" and enter the code to open the order\'s cell.';

  @override
  String get storageCodeRenew => 'New code';

  @override
  String get storageDeliveryAddPhoto => 'Photo of the items in storage';

  @override
  String get storageDeliveryPhotoHint =>
      'At least 1 photo of the items in storage is required.';

  @override
  String get storageDeliveryPhotoRequired =>
      'Take at least 1 photo of the items in storage before confirming.';

  @override
  String get storageDeliveryDone => 'Put into storage';

  @override
  String get storageTransferButton => 'Request transfer';

  @override
  String get storageTransferTitle => 'Request a transfer';

  @override
  String get storageTransferReason => 'Reason (off, busy…)';

  @override
  String get storageTransferSend => 'Send request';

  @override
  String get storageRecordTitle => 'Overdue item return-to-storage ticket';

  @override
  String get storageTaskContent => 'Task:';

  @override
  String get storageOpenFlow => 'Retrieve & bring to storage';

  @override
  String get storageActionRetrieve => 'Retrieve';

  @override
  String get storageActionDeliver => 'Into storage';

  @override
  String storageTransferPending(Object reason) {
    return 'Transfer requested ($reason). Waiting for the admin to reassign — the deadline still counts for you meanwhile.';
  }

  @override
  String techDroneReturnsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count drones returning to your station',
      one: '1 drone returning to your station',
    );
    return '$_temp0';
  }

  @override
  String get techDroneReturnsHint =>
      'When a drone lands on the locker\'s pad, read its battery level and tap \"Drone is back\". The drone technician who launched the flight can confirm too — whoever taps first records it.';

  @override
  String techDroneReturnDrone(Object drone, Object order) {
    return 'Drone $drone · order $order';
  }

  @override
  String techDroneReturnLaunchedBy(Object name) {
    return 'Launched by drone technician $name';
  }

  @override
  String get ddCounterTitle => 'Items moved to the counter';

  @override
  String get ddCounterReceiver =>
      'The pickup deadline passed, so a technician is taking the items to the locker\'s store counter. Lock.R will tell you when they arrive; bring the phone whose number is on the order so staff can verify you.';

  @override
  String get ordNewBoxOpenedAt => 'New box opened for items';

  @override
  String get techHomeForceOpenNewBoxBtn => 'Emergency open new box';

  @override
  String techHomeForceOpenNewBoxCardTitle(Object box) {
    return 'Open new box $box to place items';
  }

  @override
  String get techHomeForceOpenNewBoxCardHint =>
      'Emergency-open the new box to put the customer\'s items inside before confirming relocation.';

  @override
  String techHomeForceOpenNewBoxOpened(Object box) {
    return 'New box $box opened';
  }

  @override
  String techHomeForceOpenNewBoxTitle(Object box) {
    return 'Emergency open new box $box';
  }

  @override
  String techHomeForceOpenNewBoxHintWithTicket(Object id) {
    return 'The new box is opened with the Master command to place relocated items. Reason, note and photos are logged on ticket RPT-$id.';
  }

  @override
  String get techHomeForceOpenNewBoxHint =>
      'The new box is opened with the Master command to place relocated items and logged in access history.';

  @override
  String get techHomeForceOpenReasonRelocate =>
      'Open new box to place relocated items';

  @override
  String get tagEmergencyOpen => '[EMERGENCY OPEN]';

  @override
  String get tagEmergencyOpenNewBox => '[EMERGENCY OPEN NEW BOX]';

  @override
  String get techRecErrTargetBoxSame =>
      'Destination box must be different from the incident box.';

  @override
  String get techRecErrForceOpenBoxMismatch =>
      'This ticket only allows opening the reported box — use Inspect Locker for other boxes.';

  @override
  String recvPayOvertimeAndOpen(Object amount) {
    return 'Pay overdue fee ($amount) & open';
  }

  @override
  String recvOverdueFeeDue(Object amount) {
    return 'The pickup is overdue — pay the $amount overdue fee to open the compartment.';
  }

  @override
  String get recvPayOvertimeTitle => 'Pay overdue fee';

  @override
  String recvPayOvertimeBody(Object amount, Object minutes) {
    return 'The pickup deadline has passed, so the code cannot open the compartment for now. Pay $amount by VietQR and the app opens the compartment for you. The fee is counted up to the moment you pay; if you have not picked up after $minutes minutes, it keeps counting.';
  }

  @override
  String get recvOvertimePaidOpening =>
      'Overdue fee paid — open the compartment to pick up.';

  @override
  String ordPayOvertimeForReceiver(Object amount) {
    return 'Pay the overdue fee for the receiver ($amount)';
  }

  @override
  String get ordPayForReceiverTitle => 'Pay the overdue fee for the receiver';

  @override
  String ordPayForReceiverBody(Object amount, Object minutes) {
    return 'The receiver has not picked up yet, so the code cannot open the compartment for now. You pay $amount by VietQR. You do not open the compartment — the receiver is notified and picks up with the same code. The fee is counted up to the moment you pay; if the receiver has not picked up after $minutes minutes, it keeps counting.';
  }

  @override
  String get ordPaidForReceiver =>
      'Overdue fee paid — the receiver has been notified to pick up.';

  @override
  String get techRecMapTitle => 'Incident location map';

  @override
  String get techRecMapPinDrop => 'Drop point';

  @override
  String get techRecMapPinStall => 'Drone stop';

  @override
  String get techRecMapPinYou => 'You';

  @override
  String get techRecMapPinRecovered => 'Found spot';

  @override
  String get techRecMapPinStation => 'Station';

  @override
  String get techRecMapFit => 'Fit map';

  @override
  String get techRecMapLiveRoute => 'Route to incident';

  @override
  String get techRecMapHint =>
      'Pinch to zoom · Tap below for full-screen turn-by-turn directions';

  @override
  String techRecMapEta(Object distance, Object minutes) {
    return '$distance · ~$minutes min';
  }

  @override
  String get recvStorageStageAwaiting => 'Moving to counter';

  @override
  String get recvStorageStageInTransit => 'On the way to counter';

  @override
  String get recvStorageStageAtCounter => 'Ready at counter';

  @override
  String get recvNotReceivedYet => 'Not picked up yet';

  @override
  String get recvCancelledShort => 'Order cancelled';

  @override
  String get recvStorageCardAwaiting =>
      'The pickup deadline passed, so the parcel is being moved to the counter. We\'ll notify you when it arrives.';

  @override
  String get recvStorageCardInTransit =>
      'The parcel is on its way to the counter. We\'ll notify you when the counter receives it.';

  @override
  String get recvStorageCardAtCounter =>
      'The parcel is at the counter. Go there and give the last 4 digits of the receiver\'s phone number to collect it.';

  @override
  String get recvStorageCardFeeUnpaid =>
      'The storage fee is unpaid — you can pay it in the app yourself, no need to wait for the sender.';

  @override
  String recvStorageFeeDue(Object amount) {
    return '$amount storage fee is still unpaid. Pay it now in the app (no need to wait for the sender) or pay at the counter when you collect.';
  }

  @override
  String get recvStorageFeePaid =>
      'The storage fee is fully paid — just collect the parcel at the counter.';

  @override
  String recvStorageBring(Object last4) {
    return 'At the counter, give the last 4 digits of the receiver\'s phone number on the order ($last4) so staff can check and hand over the parcel.';
  }

  @override
  String get recvStorageBringNoPhone =>
      'At the counter, give the last 4 digits of the receiver\'s phone number on the order so staff can check and hand over the parcel.';

  @override
  String get recvStorageViewCounter => 'Counter & directions';

  @override
  String recvPayStorageFee(Object amount) {
    return 'Pay storage fee $amount';
  }

  @override
  String get recvPayStorageTitle => 'Pay the storage fee?';

  @override
  String recvPayStorageBody(Object amount) {
    return 'The pickup deadline passed, so the parcel was moved to the counter. Transfer $amount by VietQR on the sender\'s behalf; the sender is told the fee is paid and you only need the last 4 phone digits at the counter.';
  }

  @override
  String get recvStorageFeeDesc => 'Storage fee';

  @override
  String get recvStoragePaidToast =>
      'Storage fee paid. Collect your parcel at the counter once it\'s there.';

  @override
  String get recvStorageCounterBring =>
      'Bring your phone; staff will ask for the last 4 digits of the receiver\'s phone number on the order. Any remaining fee can be paid in the app or at the counter.';

  @override
  String get dicKindDrop => 'Parcel drop incident';

  @override
  String get dicKindStall => 'Drone stopped unexpectedly';

  @override
  String get dicViewTicket => 'View ticket';

  @override
  String get dicSheetSubtitle => 'Drone delivery incident ticket';

  @override
  String dicReportedAt(Object time) {
    return 'Recorded at $time';
  }

  @override
  String dicTech(Object name) {
    return 'Technician: $name';
  }

  @override
  String get dicStYourTurn => 'Your reply needed';

  @override
  String get dicDetailsTitle => 'Recovery details & resolution';

  @override
  String get dicOpenFull => 'View full incident ticket';

  @override
  String get mrFilterDrone => 'Drone';

  @override
  String get dicTitleReported =>
      'Your parcel was dropped during drone delivery';

  @override
  String get dicTitleStalled =>
      'The drone carrying your order stopped unexpectedly';

  @override
  String get dicSubDispatching =>
      'Lock.R has recorded it and is sending the nearest technician to the site.';

  @override
  String get dicTitleSearching => 'A technician is searching for your parcel';

  @override
  String get dicSubSearching =>
      'A technician has taken the job and is heading to where the parcel fell.';

  @override
  String dicSubSearchingNamed(Object name) {
    return 'Technician $name has taken the job and is heading to where the parcel fell.';
  }

  @override
  String get dicTitleVerifying => 'Verifying the search result';

  @override
  String get dicSubVerifying =>
      'The technician has sent the result; Lock.R is checking the photos and parcel condition.';

  @override
  String get dicTitleFound => 'Your parcel has been found';

  @override
  String get dicSubFound =>
      'The parcel was recovered safely. Lock.R will send you a redelivery plan.';

  @override
  String dicSubFoundAt(Object station) {
    return 'The parcel was recovered and stored at $station. Lock.R will send you a redelivery plan.';
  }

  @override
  String get dicTitleNotFound => 'Your parcel could not be found';

  @override
  String get dicSubNotFound =>
      'The technician could not find the parcel on site. Lock.R will send you a compensation plan.';

  @override
  String get dicTitleProposal => 'Lock.R has sent a resolution plan';

  @override
  String get dicSubProposalSender =>
      'Review the plan below, then choose Accept or Request review.';

  @override
  String get dicSubProposalReceiver =>
      'Waiting for the sender to accept the plan.';

  @override
  String get dicTitleReview => 'The plan is being reviewed';

  @override
  String get dicSubReview =>
      'Lock.R received your review request and will send a new plan.';

  @override
  String get dicTitleResolving => 'Carrying out the plan';

  @override
  String get dicSubResolving =>
      'The plan was accepted and Lock.R is carrying it out.';

  @override
  String dicTitleRedelivering(Object code) {
    return 'Your order is being redelivered $code';
  }

  @override
  String get dicSubRedelivering =>
      'The parcel was recovered and is being redelivered on a new order at no extra cost.';

  @override
  String dicTitleRedeliveryArrived(Object code) {
    return 'Redelivery order $code has reached the locker';
  }

  @override
  String get dicSubRedeliveryArrived =>
      'The receiver can collect it at the locker with the redelivery order\'s code.';

  @override
  String dicTitleRedelivered(Object code) {
    return 'Your order has been redelivered $code';
  }

  @override
  String get dicSubRedelivered =>
      'The incident is closed after a successful redelivery.';

  @override
  String get dicSubRedeliveredOpen =>
      'The recipient has collected the redelivery order.';

  @override
  String dicSubRedeliveredWithMoney(Object amount) {
    return 'The incident is closed after a successful redelivery, with $amount compensation.';
  }

  @override
  String get dicTitleCompensating => 'Paying compensation';

  @override
  String dicSubCompensating(Object amount) {
    return 'Lock.R is transferring $amount to the sender\'s bank account.';
  }

  @override
  String get dicSubCompensatingNoAmount =>
      'Lock.R is transferring the compensation to the sender\'s bank account.';

  @override
  String get dicSubCompensationFailed =>
      'The transfer did not go through. Please check the receiving bank account; Lock.R will retry.';

  @override
  String dicTitleCompensated(Object amount) {
    return 'Compensated $amount';
  }

  @override
  String get dicTitleCompensatedNoAmount => 'Compensated';

  @override
  String get dicSubCompensated =>
      'The compensation was sent to the sender\'s account. The incident is closed.';

  @override
  String get dicTitleResolved => 'The incident has been resolved';

  @override
  String get dicSubResolved => 'Lock.R has closed this incident ticket.';

  @override
  String dicTitleRedeliveryOf(Object code) {
    return 'Redelivery for incident $code';
  }

  @override
  String dicSubRedeliveryOf(Object oldCode) {
    return 'Replaces order $oldCode, which had an incident; free of charge.';
  }

  @override
  String dicSubRedeliveryOfDone(Object oldCode) {
    return 'Delivered in place of order $oldCode.';
  }

  @override
  String get dicRelatedOrders => 'Related orders';

  @override
  String get dicOriginalOrder => 'Order with the incident';

  @override
  String get dicRedeliveryOrder => 'Redelivery order';

  @override
  String dicOriginalReplaced(Object code) {
    return 'Replaced by redelivery order $code';
  }

  @override
  String get dicOriginalClosed => 'This order\'s incident is closed';

  @override
  String get dicOriginalInIncident => 'Incident being handled';

  @override
  String get dicRedeliveryDone => 'Delivered';

  @override
  String get dicRedeliveryCanceled => 'Redelivery canceled';

  @override
  String get dicRedeliveryArrivedShort => 'At the locker, awaiting pickup';

  @override
  String get dicRedeliveryOnTheWay => 'On the way';

  @override
  String get dicThisOrder => 'This order';

  @override
  String get dicViewOrder => 'View order';

  @override
  String get dicTrack => 'Track';

  @override
  String dicLogTitle(Object count) {
    return 'Handling log ($count)';
  }

  @override
  String get dicStepReported => 'Drop recorded';

  @override
  String get dicStepDetected => 'Unexpected stop detected';

  @override
  String get dicStepTech => 'Technician searches for the parcel';

  @override
  String dicStepTechNamed(Object name) {
    return 'Technician $name took the job';
  }

  @override
  String dicStepTechSearching(Object name) {
    return 'Technician $name is searching';
  }

  @override
  String get dicStepTechOffered => 'Job sent to the nearest technicians';

  @override
  String get dicStepTechAssigned => 'A technician has taken the job';

  @override
  String get dicStepTechWaiting => 'Looking for the nearest technician';

  @override
  String get dicStepResult => 'Search result';

  @override
  String dicStepFound(Object state) {
    return 'Found · $state';
  }

  @override
  String get dicStepNotFound => 'Parcel not found';

  @override
  String get dicStepResultWaiting => 'Waiting for the technician\'s result';

  @override
  String get dicStepProposal => 'Resolution plan';

  @override
  String get dicStepProposalNone => 'No plan needed';

  @override
  String get dicStepProposalWaiting =>
      'Lock.R will send a plan once there is a result';

  @override
  String get dicStepDone => 'Done';

  @override
  String get dicStepDoneWaiting => 'Waiting for the plan to be carried out';

  @override
  String get techRecDroneDirectNote =>
      'You are a Drone Technician — keep the parcel directly at the nearest station, no locker cell needed. Once Admin chooses redelivery and the customer confirms, the redelivery order will be assigned directly to you at this station.';

  @override
  String techRecDroneConfirmStation(Object station) {
    return 'Confirm parcel arrived at $station';
  }

  @override
  String get techRecDroneConfirmNearest =>
      'Confirm parcel arrived at nearest station';

  @override
  String techRecDroneArrivedTitle(Object station) {
    return 'Confirm parcel arrived at $station?';
  }

  @override
  String get techRecDroneArrivedNearestTitle =>
      'Confirm parcel arrived at the nearest station?';

  @override
  String techRecDroneArrivedBody(Object station) {
    return 'Keep the parcel directly at $station (no locker cell deposit). Once Admin selects a redelivery plan and the customer agrees, the redelivery order will be assigned to you to load and launch.';
  }

  @override
  String get techRecDroneArrivedNearestBody =>
      'Keep the parcel directly at the nearest station (no locker cell deposit). Once Admin selects a redelivery plan and the customer agrees, the redelivery order will be assigned to you to load and launch.';

  @override
  String get techRecDroneArrivedConfirm => 'Arrived at station';

  @override
  String techRecDroneArrivedDone(Object station) {
    return 'Confirmed arrival at $station. Waiting for Admin & customer to finalize the redelivery plan.';
  }

  @override
  String get techRecDroneArrivedNearestDone =>
      'Confirmed arrival at the nearest station. Waiting for Admin & customer to finalize the redelivery plan.';

  @override
  String get techRecDroneClosedTitle => 'At station — ready for redelivery';

  @override
  String techRecDroneClosedBody(Object station) {
    return 'You have brought the parcel to $station (no locker cell required). Once Admin selects a redelivery option and the customer agrees, the redelivery order will be assigned to you here.';
  }

  @override
  String get techRecDroneClosedNearestBody =>
      'You have brought the parcel to the nearest station (no locker cell required). Once Admin selects a redelivery option and the customer agrees, the redelivery order will be assigned to you.';

  @override
  String techRecDroneClosedRedeliveryReady(Object orderId, Object station) {
    return 'Redelivery order #$orderId has been created and assigned to you at $station. Open your drone orders list to select a drone, load, and launch.';
  }
}
