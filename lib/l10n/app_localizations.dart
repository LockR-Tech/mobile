import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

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
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @commonRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get commonCancel;

  /// No description provided for @commonLogout.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get commonLogout;

  /// No description provided for @commonLoggingOut.
  ///
  /// In vi, this message translates to:
  /// **'Đang đăng xuất...'**
  String get commonLoggingOut;

  /// No description provided for @commonLoggedOut.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng xuất'**
  String get commonLoggedOut;

  /// No description provided for @commonLogoutConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc chắn muốn đăng xuất khỏi tài khoản?'**
  String get commonLogoutConfirm;

  /// No description provided for @commonNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get commonNotifications;

  /// No description provided for @commonTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch'**
  String get commonTransactions;

  /// No description provided for @commonPayment.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán'**
  String get commonPayment;

  /// No description provided for @commonWebsite.
  ///
  /// In vi, this message translates to:
  /// **'Website'**
  String get commonWebsite;

  /// No description provided for @commonTermsOfUse.
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản dịch vụ'**
  String get commonTermsOfUse;

  /// No description provided for @commonPrivacyPolicy.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách bảo mật'**
  String get commonPrivacyPolicy;

  /// No description provided for @languageVietnamese.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVietnamese;

  /// No description provided for @languageEnglish.
  ///
  /// In vi, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @profileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý tài khoản của bạn'**
  String get profileSubtitle;

  /// No description provided for @profileLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải hồ sơ...'**
  String get profileLoading;

  /// No description provided for @profileLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được hồ sơ'**
  String get profileLoadFailed;

  /// No description provided for @profileLoadFailedDot.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được hồ sơ.'**
  String get profileLoadFailedDot;

  /// No description provided for @profileRefreshFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không làm mới được hồ sơ: {error}'**
  String profileRefreshFailed(Object error);

  /// No description provided for @profileSectionAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get profileSectionAccount;

  /// No description provided for @profilePersonalInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cá nhân'**
  String get profilePersonalInfo;

  /// No description provided for @profileRefundAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản nhận hoàn tiền'**
  String get profileRefundAccount;

  /// No description provided for @profileLoyalty.
  ///
  /// In vi, this message translates to:
  /// **'Điểm thưởng'**
  String get profileLoyalty;

  /// No description provided for @profileLoyaltySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm tích lũy, hạng thành viên và lịch sử'**
  String get profileLoyaltySubtitle;

  /// No description provided for @profileFaceReRegister.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký lại khuôn mặt'**
  String get profileFaceReRegister;

  /// No description provided for @profileFaceRegister.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký khuôn mặt'**
  String get profileFaceRegister;

  /// No description provided for @profileSecurity.
  ///
  /// In vi, this message translates to:
  /// **'Bảo mật'**
  String get profileSecurity;

  /// No description provided for @profileVouchers.
  ///
  /// In vi, this message translates to:
  /// **'Ưu đãi & Quà tặng'**
  String get profileVouchers;

  /// No description provided for @profileSectionManage.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý'**
  String get profileSectionManage;

  /// No description provided for @profileRefunds.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tiền'**
  String get profileRefunds;

  /// No description provided for @profileMyReports.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo của tôi'**
  String get profileMyReports;

  /// No description provided for @profileBleTest.
  ///
  /// In vi, this message translates to:
  /// **'Thử mở ô qua Bluetooth'**
  String get profileBleTest;

  /// No description provided for @profileSectionSettings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get profileSectionSettings;

  /// No description provided for @profileLanguage.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get profileLanguage;

  /// No description provided for @profileLanguageSheetSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngôn ngữ hiển thị cho ứng dụng'**
  String get profileLanguageSheetSubtitle;

  /// No description provided for @profileLanguageViDescription.
  ///
  /// In vi, this message translates to:
  /// **'Hiển thị bằng tiếng Việt'**
  String get profileLanguageViDescription;

  /// No description provided for @profileLanguageEnDescription.
  ///
  /// In vi, this message translates to:
  /// **'Hiển thị bằng tiếng Anh'**
  String get profileLanguageEnDescription;

  /// No description provided for @profileTheme.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện'**
  String get profileTheme;

  /// No description provided for @profileLocation.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí'**
  String get profileLocation;

  /// No description provided for @profileLocationSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập vị trí để tìm tủ gần bạn'**
  String get profileLocationSubtitle;

  /// No description provided for @profileSectionSupport.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ'**
  String get profileSectionSupport;

  /// No description provided for @profileAssistant.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý AI Lock.R'**
  String get profileAssistant;

  /// No description provided for @profileAssistantSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hỏi đáp & hỗ trợ thông minh 24/7'**
  String get profileAssistantSubtitle;

  /// No description provided for @profileQuickHelp.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp nhanh'**
  String get profileQuickHelp;

  /// No description provided for @profileQuickHelpSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn sử dụng & câu hỏi thường gặp'**
  String get profileQuickHelpSubtitle;

  /// No description provided for @profileContact.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ'**
  String get profileContact;

  /// No description provided for @profileTerms.
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản dịch vụ'**
  String get profileTerms;

  /// No description provided for @profileHelpSendTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi hàng'**
  String get profileHelpSendTitle;

  /// No description provided for @profileHelpSendBody.
  ///
  /// In vi, this message translates to:
  /// **'Chọn cửa hàng → chạm ô trống → Gửi hàng → thanh toán → dùng PIN/nút \"Mở tủ\" để bỏ hàng.'**
  String get profileHelpSendBody;

  /// No description provided for @profileHelpRentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thuê tủ giữ đồ'**
  String get profileHelpRentTitle;

  /// No description provided for @profileHelpRentBody.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ô trống → Thuê tủ → chọn số giờ → thanh toán → PIN dùng nhiều lần tới hết hạn.'**
  String get profileHelpRentBody;

  /// No description provided for @profileHelpCantOpenTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được ô?'**
  String get profileHelpCantOpenTitle;

  /// No description provided for @profileHelpCantOpenBody.
  ///
  /// In vi, this message translates to:
  /// **'Vào Đơn tủ → mở đơn → \"Báo ô lỗi\". Đội bảo trì sẽ xử lý và bạn nhận được thông báo.'**
  String get profileHelpCantOpenBody;

  /// No description provided for @profileHelpPaymentBody.
  ///
  /// In vi, this message translates to:
  /// **'Mọi đơn thanh toán bằng chuyển khoản SePay (VietQR): quét mã hoặc bấm \"Thanh toán bằng app ngân hàng\" để mở app ngân hàng điền sẵn. Xem lại các khoản đã trả ở mục Giao dịch.'**
  String get profileHelpPaymentBody;

  /// No description provided for @profileContactTitle.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ hỗ trợ'**
  String get profileContactTitle;

  /// No description provided for @profileContactEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email hỗ trợ'**
  String get profileContactEmail;

  /// No description provided for @profileContactHours.
  ///
  /// In vi, this message translates to:
  /// **'Giờ hỗ trợ'**
  String get profileContactHours;

  /// No description provided for @profileContactHoursValue.
  ///
  /// In vi, this message translates to:
  /// **'08:00 – 22:00 hằng ngày'**
  String get profileContactHoursValue;

  /// No description provided for @profileThemeSheetSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn chủ đề hiển thị cho ứng dụng'**
  String get profileThemeSheetSubtitle;

  /// No description provided for @profileThemeLight.
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get profileThemeLight;

  /// No description provided for @profileThemeLightDescription.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện nền trắng'**
  String get profileThemeLightDescription;

  /// No description provided for @profileThemeDark.
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get profileThemeDark;

  /// No description provided for @profileThemeDarkDescription.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện nền tối'**
  String get profileThemeDarkDescription;

  /// No description provided for @profileThemeSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo hệ thống'**
  String get profileThemeSystem;

  /// No description provided for @profileThemeSystemDescription.
  ///
  /// In vi, this message translates to:
  /// **'Tự động theo cài đặt thiết bị'**
  String get profileThemeSystemDescription;

  /// No description provided for @commonConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận'**
  String get commonConfirm;

  /// No description provided for @commonContinue.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get commonContinue;

  /// No description provided for @commonSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get commonSave;

  /// No description provided for @commonLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get commonLater;

  /// No description provided for @commonLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải...'**
  String get commonLoading;

  /// No description provided for @commonFullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên'**
  String get commonFullName;

  /// No description provided for @commonFullNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Nguyễn Văn A'**
  String get commonFullNameHint;

  /// No description provided for @commonPhoneNumber.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get commonPhoneNumber;

  /// No description provided for @commonPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get commonPassword;

  /// No description provided for @commonPhoneShort.
  ///
  /// In vi, this message translates to:
  /// **'SĐT'**
  String get commonPhoneShort;

  /// No description provided for @authLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get authLogin;

  /// No description provided for @authRegister.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký'**
  String get authRegister;

  /// No description provided for @authCreateAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản'**
  String get authCreateAccount;

  /// No description provided for @authRegisterSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký thành công!'**
  String get authRegisterSuccess;

  /// No description provided for @authRegisterSuccessPleaseLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký thành công! Vui lòng đăng nhập.'**
  String get authRegisterSuccessPleaseLogin;

  /// No description provided for @authEnterIdentifierAndPassword.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email/SĐT và mật khẩu'**
  String get authEnterIdentifierAndPassword;

  /// No description provided for @authPleaseAcceptTerms.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng đồng ý với Điều khoản dịch vụ và Chính sách bảo mật'**
  String get authPleaseAcceptTerms;

  /// No description provided for @authTagline.
  ///
  /// In vi, this message translates to:
  /// **'Tủ thông minh • Giao nhận 24/7'**
  String get authTagline;

  /// No description provided for @authEmailOrPhone.
  ///
  /// In vi, this message translates to:
  /// **'Email / Số điện thoại'**
  String get authEmailOrPhone;

  /// No description provided for @authLoginWithOtp.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng OTP'**
  String get authLoginWithOtp;

  /// No description provided for @authForgotPasswordQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu?'**
  String get authForgotPasswordQuestion;

  /// No description provided for @authEnterFullName.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập họ và tên'**
  String get authEnterFullName;

  /// No description provided for @authEnterEmail.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập email'**
  String get authEnterEmail;

  /// No description provided for @authInvalidEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email không hợp lệ'**
  String get authInvalidEmail;

  /// No description provided for @authEnterPhone.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập số điện thoại'**
  String get authEnterPhone;

  /// No description provided for @authEnterPassword.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mật khẩu'**
  String get authEnterPassword;

  /// No description provided for @authPasswordMin6.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu phải có ít nhất 6 ký tự'**
  String get authPasswordMin6;

  /// No description provided for @authAgreePrefix.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đã đọc và đồng ý với '**
  String get authAgreePrefix;

  /// No description provided for @authOrContinueWith.
  ///
  /// In vi, this message translates to:
  /// **'Hoặc tiếp tục với'**
  String get authOrContinueWith;

  /// No description provided for @authNoAccount.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản? '**
  String get authNoAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In vi, this message translates to:
  /// **'Đã có tài khoản? '**
  String get authHaveAccount;

  /// No description provided for @authRegisterNow.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký ngay'**
  String get authRegisterNow;

  /// No description provided for @authEnterValidEmailForOtp.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập Email hợp lệ để nhận OTP'**
  String get authEnterValidEmailForOtp;

  /// No description provided for @authEnterOtp.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã OTP'**
  String get authEnterOtp;

  /// No description provided for @authOtpSentTo.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP đã được gửi đến {email}'**
  String authOtpSentTo(Object email);

  /// No description provided for @authOtpSendingTo.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi mã OTP đến {email}...'**
  String authOtpSendingTo(Object email);

  /// No description provided for @authOtp6Digits.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP (6 số)'**
  String get authOtp6Digits;

  /// No description provided for @authPasswordHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu'**
  String get authPasswordHint;

  /// No description provided for @authFaceLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập khuôn mặt'**
  String get authFaceLogin;

  /// No description provided for @authRegisterFailedRetry.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký thất bại. Vui lòng thử lại.'**
  String get authRegisterFailedRetry;

  /// No description provided for @authFaceMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Khuôn mặt không khớp hoặc chưa được đăng ký'**
  String get authFaceMismatch;

  /// No description provided for @authFaceAiBusy.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống AI đang bận hoặc ảnh không hợp lệ'**
  String get authFaceAiBusy;

  /// No description provided for @authLoginFailedRetry.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập thất bại. Vui lòng thử lại.'**
  String get authLoginFailedRetry;

  /// No description provided for @authNoTokenFromServer.
  ///
  /// In vi, this message translates to:
  /// **'Không nhận được token xác thực từ server.'**
  String get authNoTokenFromServer;

  /// No description provided for @authFaceRegisterFailed.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký khuôn mặt thất bại'**
  String get authFaceRegisterFailed;

  /// No description provided for @authEmailNotRegistered.
  ///
  /// In vi, this message translates to:
  /// **'Email chưa được đăng ký tài khoản. Vui lòng kiểm tra lại.'**
  String get authEmailNotRegistered;

  /// No description provided for @authOtpInvalidOrExpired.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP không hợp lệ hoặc đã hết hạn.'**
  String get authOtpInvalidOrExpired;

  /// No description provided for @authPasswordsDontMatch.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu nhập lại không khớp.'**
  String get authPasswordsDontMatch;

  /// No description provided for @authResetPasswordFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể đặt lại mật khẩu. Vui lòng thử lại.'**
  String get authResetPasswordFailed;

  /// No description provided for @authEmailTaken.
  ///
  /// In vi, this message translates to:
  /// **'Email đã được đăng ký. Vui lòng dùng email khác.'**
  String get authEmailTaken;

  /// No description provided for @authPhoneTaken.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại đã được đăng ký. Vui lòng dùng số khác.'**
  String get authPhoneTaken;

  /// No description provided for @authEmailOrPhoneTaken.
  ///
  /// In vi, this message translates to:
  /// **'Email hoặc số điện thoại đã được đăng ký.'**
  String get authEmailOrPhoneTaken;

  /// No description provided for @authRegisterServerError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi server khi đăng ký. Vui lòng thử lại.'**
  String get authRegisterServerError;

  /// No description provided for @authOtpServerTokenError.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP đúng nhưng hệ thống xác thực đang lỗi nội bộ (chưa trả được token). Vui lòng thử lại sau ít phút.'**
  String get authOtpServerTokenError;

  /// No description provided for @authOtpVerifyFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể xác thực OTP. Vui lòng thử lại.'**
  String get authOtpVerifyFailed;

  /// No description provided for @authResetPasswordSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại mật khẩu thành công. Vui lòng đăng nhập bằng mật khẩu mới.'**
  String get authResetPasswordSuccess;

  /// No description provided for @authEnterValidEmail.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập email hợp lệ.'**
  String get authEnterValidEmail;

  /// No description provided for @authOtpMustBe6Digits.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP gồm 6 chữ số.'**
  String get authOtpMustBe6Digits;

  /// No description provided for @authNewPasswordMin6.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới phải có ít nhất 6 ký tự.'**
  String get authNewPasswordMin6;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu'**
  String get authForgotPasswordTitle;

  /// No description provided for @authEnterOtpAndNewPassword.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã OTP & mật khẩu mới'**
  String get authEnterOtpAndNewPassword;

  /// No description provided for @authResetPassword.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại mật khẩu'**
  String get authResetPassword;

  /// No description provided for @authResetOtpSentTo.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP gồm 6 chữ số đã được gửi tới\n{email} (hết hạn sau 5 phút).'**
  String authResetOtpSentTo(Object email);

  /// No description provided for @authResetEnterEmail.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email đã đăng ký tài khoản.\nChúng tôi sẽ gửi mã OTP để đặt lại mật khẩu.'**
  String get authResetEnterEmail;

  /// No description provided for @authSendOtp.
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã OTP'**
  String get authSendOtp;

  /// No description provided for @authResendOtp.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại mã OTP'**
  String get authResendOtp;

  /// No description provided for @authOtpCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP'**
  String get authOtpCode;

  /// No description provided for @authNewPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới'**
  String get authNewPassword;

  /// No description provided for @authConfirmNewPassword.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mật khẩu mới'**
  String get authConfirmNewPassword;

  /// No description provided for @authPhoneLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng số điện thoại'**
  String get authPhoneLogin;

  /// No description provided for @authSmsSentTo.
  ///
  /// In vi, this message translates to:
  /// **'Mã 6 số đã được gửi qua SMS tới {phone}.'**
  String authSmsSentTo(Object phone);

  /// No description provided for @authYourNumber.
  ///
  /// In vi, this message translates to:
  /// **'số của bạn'**
  String get authYourNumber;

  /// No description provided for @authPhoneAutoCreateAccount.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản? Hệ thống tự tạo tài khoản khi bạn xác nhận mã.'**
  String get authPhoneAutoCreateAccount;

  /// No description provided for @authPhoneFormatHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số nội địa (0xxx) hoặc quốc tế (+84xxx) đều được.'**
  String get authPhoneFormatHint;

  /// No description provided for @authChangePhone.
  ///
  /// In vi, this message translates to:
  /// **'Đổi số điện thoại'**
  String get authChangePhone;

  /// No description provided for @authResendCodeIn.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại mã ({seconds}s)'**
  String authResendCodeIn(Object seconds);

  /// No description provided for @authResendCode.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại mã'**
  String get authResendCode;

  /// No description provided for @authProfileSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu thông tin tài khoản'**
  String get authProfileSaved;

  /// No description provided for @authProfileSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được thông tin. Vui lòng thử lại.'**
  String get authProfileSaveFailed;

  /// No description provided for @authCompleteRegistration.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất đăng ký'**
  String get authCompleteRegistration;

  /// No description provided for @authCompleteRegistrationBody.
  ///
  /// In vi, this message translates to:
  /// **'Cho chúng tôi biết tên của bạn để hiển thị trên đơn hàng và khi liên hệ hỗ trợ.'**
  String get authCompleteRegistrationBody;

  /// No description provided for @authEmailOptional.
  ///
  /// In vi, this message translates to:
  /// **'Email (không bắt buộc)'**
  String get authEmailOptional;

  /// No description provided for @authBiometricReason.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực để mở Lock.R'**
  String get authBiometricReason;

  /// No description provided for @authSplashTagline.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống tủ khóa thông minh 24/7'**
  String get authSplashTagline;

  /// No description provided for @authBiometricRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần xác thực sinh trắc học để tiếp tục'**
  String get authBiometricRequired;

  /// No description provided for @authBiometricButton.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực vân tay / Face ID'**
  String get authBiometricButton;

  /// No description provided for @authLogoutUsePassword.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất và dùng mật khẩu'**
  String get authLogoutUsePassword;

  /// No description provided for @authGoogleLoginFailed.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập Google thất bại'**
  String get authGoogleLoginFailed;

  /// No description provided for @authFacebookLoginFailed.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập Facebook thất bại'**
  String get authFacebookLoginFailed;

  /// No description provided for @authOtp6DigitsShort.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP gồm 6 chữ số'**
  String get authOtp6DigitsShort;

  /// No description provided for @authOtpConfirmFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không xác nhận được mã OTP. Vui lòng thử lại.'**
  String get authOtpConfirmFailed;

  /// No description provided for @authOtpVerification.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực OTP'**
  String get authOtpVerification;

  /// No description provided for @authCaptureFaceFirst.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng lấy mẫu khuôn mặt trước'**
  String get authCaptureFaceFirst;

  /// No description provided for @authPhoneLoginDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng SĐT chưa được bật. Vui lòng dùng email để đăng nhập.'**
  String get authPhoneLoginDisabled;

  /// No description provided for @authOtpSendFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không gửi được mã OTP. Vui lòng thử lại.'**
  String get authOtpSendFailed;

  /// No description provided for @authInvalidPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại không hợp lệ. Vui lòng kiểm tra lại (VD: 0912345678).'**
  String get authInvalidPhone;

  /// No description provided for @authTooManyRequests.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã yêu cầu mã quá nhiều lần. Vui lòng thử lại sau ít phút.'**
  String get authTooManyRequests;

  /// No description provided for @authSmsQuotaExceeded.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống đã hết lượt gửi SMS trong hôm nay. Vui lòng thử lại sau hoặc đăng nhập bằng email.'**
  String get authSmsQuotaExceeded;

  /// No description provided for @authOtpWrong.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP không đúng. Vui lòng kiểm tra lại.'**
  String get authOtpWrong;

  /// No description provided for @authEnterOtpCode.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mã OTP.'**
  String get authEnterOtpCode;

  /// No description provided for @authOtpExpired.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP đã hết hạn. Vui lòng bấm \"Gửi lại mã\".'**
  String get authOtpExpired;

  /// No description provided for @authAppNotVerified.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng chưa được xác minh để gửi mã OTP. Vui lòng cập nhật ứng dụng hoặc dùng email để đăng nhập.'**
  String get authAppNotVerified;

  /// No description provided for @authRecaptchaFailed.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh reCAPTCHA không thành công. Vui lòng thử lại.'**
  String get authRecaptchaFailed;

  /// No description provided for @authSitePhoneNotAllowed.
  ///
  /// In vi, this message translates to:
  /// **'Trang web này chưa được phép đăng nhập bằng SĐT. Vui lòng dùng email để đăng nhập.'**
  String get authSitePhoneNotAllowed;

  /// No description provided for @authNoNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Không có kết nối mạng. Vui lòng kiểm tra Internet rồi thử lại.'**
  String get authNoNetwork;

  /// No description provided for @authAccountDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này đã bị khoá. Vui lòng liên hệ hỗ trợ.'**
  String get authAccountDisabled;

  /// No description provided for @authVerificationCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã huỷ xác minh. Vui lòng thử lại.'**
  String get authVerificationCancelled;

  /// No description provided for @authGooglePopupBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Trình duyệt đã chặn cửa sổ đăng nhập Google. Hãy cho phép cửa sổ bật lên rồi thử lại.'**
  String get authGooglePopupBlocked;

  /// No description provided for @authGoogleLoginDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng Google chưa được bật. Vui lòng dùng email để đăng nhập.'**
  String get authGoogleLoginDisabled;

  /// No description provided for @authSiteGoogleNotAllowed.
  ///
  /// In vi, this message translates to:
  /// **'Trang web này chưa được phép đăng nhập bằng Google. Vui lòng dùng email để đăng nhập.'**
  String get authSiteGoogleNotAllowed;

  /// No description provided for @authGoogleEmailOtherProvider.
  ///
  /// In vi, this message translates to:
  /// **'Email Google này đã gắn với cách đăng nhập khác. Vui lòng đăng nhập bằng cách bạn đã dùng trước đó.'**
  String get authGoogleEmailOtherProvider;

  /// No description provided for @authSessionVerifyFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không xác thực được phiên đăng nhập. Vui lòng thử lại.'**
  String get authSessionVerifyFailed;

  /// No description provided for @commonCancelAlt.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ'**
  String get commonCancelAlt;

  /// No description provided for @commonClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get commonClose;

  /// No description provided for @commonDone.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất'**
  String get commonDone;

  /// No description provided for @commonGotIt.
  ///
  /// In vi, this message translates to:
  /// **'Đã hiểu'**
  String get commonGotIt;

  /// No description provided for @commonOpenSettings.
  ///
  /// In vi, this message translates to:
  /// **'Mở Cài đặt'**
  String get commonOpenSettings;

  /// No description provided for @commonSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm...'**
  String get commonSearchHint;

  /// No description provided for @commonSeeAll.
  ///
  /// In vi, this message translates to:
  /// **'XEM TẤT CẢ'**
  String get commonSeeAll;

  /// No description provided for @commonLoginRequiredFeature.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần đăng nhập để sử dụng tính năng này'**
  String get commonLoginRequiredFeature;

  /// No description provided for @commonLoginTitleCase.
  ///
  /// In vi, this message translates to:
  /// **'Đăng Nhập'**
  String get commonLoginTitleCase;

  /// No description provided for @commonRegisterTitleCase.
  ///
  /// In vi, this message translates to:
  /// **'Đăng Ký'**
  String get commonRegisterTitleCase;

  /// No description provided for @commonBrandEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'LOCK.R • HỆ THỐNG TỦ THÔNG MINH'**
  String get commonBrandEyebrow;

  /// No description provided for @commonUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Không xác định'**
  String get commonUnknown;

  /// No description provided for @commonUndetermined.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác định'**
  String get commonUndetermined;

  /// No description provided for @commonError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi'**
  String get commonError;

  /// No description provided for @commonSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Thành công'**
  String get commonSuccess;

  /// No description provided for @commonFailed.
  ///
  /// In vi, this message translates to:
  /// **'Thất bại'**
  String get commonFailed;

  /// No description provided for @commonPending.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ'**
  String get commonPending;

  /// No description provided for @deadlineAt.
  ///
  /// In vi, this message translates to:
  /// **'{time} ngày {date}'**
  String deadlineAt(Object time, Object date);

  /// No description provided for @navHome.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get navHome;

  /// No description provided for @navLockers.
  ///
  /// In vi, this message translates to:
  /// **'Tủ'**
  String get navLockers;

  /// No description provided for @navAssistant.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý AI'**
  String get navAssistant;

  /// No description provided for @navOrders.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng'**
  String get navOrders;

  /// No description provided for @navProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get navProfile;

  /// No description provided for @routerMissingDestination.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu toạ độ điểm đến.'**
  String get routerMissingDestination;

  /// No description provided for @routerDestination.
  ///
  /// In vi, this message translates to:
  /// **'Điểm đến'**
  String get routerDestination;

  /// No description provided for @backPressAgainToExit.
  ///
  /// In vi, this message translates to:
  /// **'Bấm quay lại lần nữa để thoát'**
  String get backPressAgainToExit;

  /// No description provided for @paymentMethodUnsupported.
  ///
  /// In vi, this message translates to:
  /// **'Phương thức thanh toán này không còn được hỗ trợ. Vui lòng thanh toán bằng chuyển khoản SePay (VietQR).'**
  String get paymentMethodUnsupported;

  /// No description provided for @qrExpired.
  ///
  /// In vi, this message translates to:
  /// **'Mã QR hết hạn hoặc phiên đã hết hạn.'**
  String get qrExpired;

  /// No description provided for @qrAlreadyUsed.
  ///
  /// In vi, this message translates to:
  /// **'Mã QR đã được sử dụng.'**
  String get qrAlreadyUsed;

  /// No description provided for @errorTimeout.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối timeout. Vui lòng thử lại.'**
  String get errorTimeout;

  /// No description provided for @errorCannotConnect.
  ///
  /// In vi, this message translates to:
  /// **'Không thể kết nối đến server. Kiểm tra kết nối mạng.'**
  String get errorCannotConnect;

  /// No description provided for @errorRequestCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Request đã bị hủy.'**
  String get errorRequestCancelled;

  /// No description provided for @errorUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Đã xảy ra lỗi không xác định.'**
  String get errorUnknown;

  /// No description provided for @errorNoResponse.
  ///
  /// In vi, this message translates to:
  /// **'Không có response từ server.'**
  String get errorNoResponse;

  /// No description provided for @errorSessionExpired.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập hết hạn. Vui lòng đăng nhập lại.'**
  String get errorSessionExpired;

  /// No description provided for @errorForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền thực hiện hành động này.'**
  String get errorForbidden;

  /// No description provided for @errorSystemBusy.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống đang bận hoặc đang bảo trì. Vui lòng thử lại sau ít phút.'**
  String get errorSystemBusy;

  /// No description provided for @errorServer.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi server. Vui lòng thử lại sau.'**
  String get errorServer;

  /// No description provided for @errorNotSupportedYet.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ chức năng này. Vui lòng thử lại sau.'**
  String get errorNotSupportedYet;

  /// No description provided for @errorGenericRetry.
  ///
  /// In vi, this message translates to:
  /// **'Đã xảy ra lỗi. Vui lòng thử lại.'**
  String get errorGenericRetry;

  /// No description provided for @bleOpenedBox.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở ô {box}'**
  String bleOpenedBox(Object box);

  /// No description provided for @bleNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không thấy tủ qua Bluetooth. Hãy đứng sát tủ (dưới 2 m) rồi thử lại.'**
  String get bleNotFound;

  /// No description provided for @bleNotFoundLocationOff.
  ///
  /// In vi, this message translates to:
  /// **'Không thấy tủ qua Bluetooth. Hãy đứng sát tủ rồi thử lại — điện thoại Android 11 trở xuống cần bật Vị trí (GPS) mới quét được Bluetooth.'**
  String get bleNotFoundLocationOff;

  /// No description provided for @bleConnectFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không kết nối được Bluetooth với tủ. Thử lại sau vài giây.'**
  String get bleConnectFailed;

  /// No description provided for @bleNoService.
  ///
  /// In vi, this message translates to:
  /// **'Tủ chưa bật chức năng mở ô qua Bluetooth (bộ điều khiển cần cập nhật).'**
  String get bleNoService;

  /// No description provided for @bleMtuTooSmall.
  ///
  /// In vi, this message translates to:
  /// **'Điện thoại không gửi được trọn mã mở ô trong một lần qua Bluetooth. Tắt rồi bật lại Bluetooth và thử lại.'**
  String get bleMtuTooSmall;

  /// No description provided for @bleWriteFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không gửi được mã mở ô cho tủ. Thử lại sau vài giây.'**
  String get bleWriteFailed;

  /// No description provided for @bleDisconnected.
  ///
  /// In vi, this message translates to:
  /// **'Mất kết nối Bluetooth với tủ trước khi có kết quả. Kiểm tra ô đã mở chưa rồi thử lại.'**
  String get bleDisconnected;

  /// No description provided for @bleTimeout.
  ///
  /// In vi, this message translates to:
  /// **'Tủ không trả lời. Kiểm tra ô đã mở chưa rồi thử lại.'**
  String get bleTimeout;

  /// No description provided for @bleOff.
  ///
  /// In vi, this message translates to:
  /// **'Bluetooth của điện thoại đang tắt.'**
  String get bleOff;

  /// No description provided for @blePermissionDenied.
  ///
  /// In vi, this message translates to:
  /// **'App chưa được cấp quyền Bluetooth.'**
  String get blePermissionDenied;

  /// No description provided for @bleUnsupported.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị này không hỗ trợ Bluetooth (chỉ dùng được trên app Android/iOS).'**
  String get bleUnsupported;

  /// No description provided for @bleBadCode.
  ///
  /// In vi, this message translates to:
  /// **'Tủ không chấp nhận mã mở ô.'**
  String get bleBadCode;

  /// No description provided for @bleExpired.
  ///
  /// In vi, this message translates to:
  /// **'Mã mở ô đã hết hạn. Bấm mở lại để lấy mã mới.'**
  String get bleExpired;

  /// No description provided for @bleReplayed.
  ///
  /// In vi, this message translates to:
  /// **'Mã này đã dùng rồi. Bấm mở lại để lấy mã mới.'**
  String get bleReplayed;

  /// No description provided for @bleWrongLocker.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang kết nối nhầm tủ.'**
  String get bleWrongLocker;

  /// No description provided for @bleNoKey.
  ///
  /// In vi, this message translates to:
  /// **'Tủ chưa tải được khoá kiểm mã từ máy chủ (cần có mạng một lần).'**
  String get bleNoKey;

  /// No description provided for @bleNotConfigured.
  ///
  /// In vi, this message translates to:
  /// **'Tủ chưa được gán trên hệ thống.'**
  String get bleNotConfigured;

  /// No description provided for @bleInvalidSlot.
  ///
  /// In vi, this message translates to:
  /// **'Ô này không có khoá điện nối vào bộ điều khiển.'**
  String get bleInvalidSlot;

  /// No description provided for @bleHardwareError.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nhận mã nhưng khoá điện của ô không phản hồi. Báo kỹ thuật viên.'**
  String get bleHardwareError;

  /// No description provided for @bleOpenFailed.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô không thành công{suffix}.'**
  String bleOpenFailed(Object suffix);

  /// No description provided for @bleVeryClose.
  ///
  /// In vi, this message translates to:
  /// **'Rất gần (~{distance}m)'**
  String bleVeryClose(Object distance);

  /// No description provided for @bleNear.
  ///
  /// In vi, this message translates to:
  /// **'Gần tủ (~{distance}m)'**
  String bleNear(Object distance);

  /// No description provided for @bleAway.
  ///
  /// In vi, this message translates to:
  /// **'Cách tủ ~{distance}m'**
  String bleAway(Object distance);

  /// No description provided for @notifEnableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bật thông báo'**
  String get notifEnableTitle;

  /// No description provided for @notifEnableBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã tắt quyền thông báo nên sẽ không nhận được cập nhật trạng thái giao hàng. Hãy vào Cài đặt để bật lại thông báo cho ứng dụng.'**
  String get notifEnableBody;

  /// No description provided for @notifNew.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo mới'**
  String get notifNew;

  /// No description provided for @biometricOpenApp.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực để mở ứng dụng'**
  String get biometricOpenApp;

  /// No description provided for @enumLockerToLocker.
  ///
  /// In vi, this message translates to:
  /// **'Giao từ tủ qua tủ'**
  String get enumLockerToLocker;

  /// No description provided for @enumHomeToLocker.
  ///
  /// In vi, this message translates to:
  /// **'Giao từ nhà tới tủ'**
  String get enumHomeToLocker;

  /// No description provided for @enumPendingProcessing.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ xử lý'**
  String get enumPendingProcessing;

  /// No description provided for @enumAwaitingCourier.
  ///
  /// In vi, this message translates to:
  /// **'Chờ người giao hàng'**
  String get enumAwaitingCourier;

  /// No description provided for @enumAwaitingPickup.
  ///
  /// In vi, this message translates to:
  /// **'Chờ lấy hàng'**
  String get enumAwaitingPickup;

  /// No description provided for @enumActive.
  ///
  /// In vi, this message translates to:
  /// **'Đang hoạt động'**
  String get enumActive;

  /// No description provided for @enumCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất'**
  String get enumCompleted;

  /// No description provided for @enumLockedByBalance.
  ///
  /// In vi, this message translates to:
  /// **'Bị khóa do số dư'**
  String get enumLockedByBalance;

  /// No description provided for @enumCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy'**
  String get enumCancelled;

  /// No description provided for @enumPending.
  ///
  /// In vi, this message translates to:
  /// **'Chờ xử lý'**
  String get enumPending;

  /// No description provided for @enumAwaitingDropoffConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Chờ xác nhận gửi hàng'**
  String get enumAwaitingDropoffConfirm;

  /// No description provided for @enumInTransit.
  ///
  /// In vi, this message translates to:
  /// **'Đang vận chuyển'**
  String get enumInTransit;

  /// No description provided for @enumInUse.
  ///
  /// In vi, this message translates to:
  /// **'Đang sử dụng'**
  String get enumInUse;

  /// No description provided for @enumOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn'**
  String get enumOverdue;

  /// No description provided for @enumConsolidating.
  ///
  /// In vi, this message translates to:
  /// **'Đang gom hàng'**
  String get enumConsolidating;

  /// No description provided for @enumPickedUp.
  ///
  /// In vi, this message translates to:
  /// **'Đã lấy hàng'**
  String get enumPickedUp;

  /// No description provided for @enumAwaitingDropoff.
  ///
  /// In vi, this message translates to:
  /// **'Chờ gửi hàng'**
  String get enumAwaitingDropoff;

  /// No description provided for @enumAwaitingPayment.
  ///
  /// In vi, this message translates to:
  /// **'Chờ thanh toán'**
  String get enumAwaitingPayment;

  /// No description provided for @enumUnpaid.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thanh toán'**
  String get enumUnpaid;

  /// No description provided for @enumPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đã thanh toán'**
  String get enumPaid;

  /// No description provided for @enumPartiallyPaid.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán một phần'**
  String get enumPartiallyPaid;

  /// No description provided for @enumAwaitingRefund.
  ///
  /// In vi, this message translates to:
  /// **'Chờ hoàn tiền'**
  String get enumAwaitingRefund;

  /// No description provided for @enumRefunded.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tiền'**
  String get enumRefunded;

  /// No description provided for @enumTopUp.
  ///
  /// In vi, this message translates to:
  /// **'Nạp tiền'**
  String get enumTopUp;

  /// No description provided for @enumRentalFee.
  ///
  /// In vi, this message translates to:
  /// **'Phí thuê tủ'**
  String get enumRentalFee;

  /// No description provided for @enumShippingFee.
  ///
  /// In vi, this message translates to:
  /// **'Phí vận chuyển'**
  String get enumShippingFee;

  /// No description provided for @enumOverdueFee.
  ///
  /// In vi, this message translates to:
  /// **'Phí quá hạn'**
  String get enumOverdueFee;

  /// No description provided for @enumRefund.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tiền'**
  String get enumRefund;

  /// No description provided for @enumWalletTopUp.
  ///
  /// In vi, this message translates to:
  /// **'Nạp tiền vào ví'**
  String get enumWalletTopUp;

  /// No description provided for @enumWithdraw.
  ///
  /// In vi, this message translates to:
  /// **'Rút tiền'**
  String get enumWithdraw;

  /// No description provided for @enumShippingService.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ vận chuyển'**
  String get enumShippingService;

  /// No description provided for @enumPersonalRental.
  ///
  /// In vi, this message translates to:
  /// **'Thuê tủ cá nhân'**
  String get enumPersonalRental;

  /// No description provided for @enumReady.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng'**
  String get enumReady;

  /// No description provided for @enumReserved.
  ///
  /// In vi, this message translates to:
  /// **'Đã đặt trước'**
  String get enumReserved;

  /// No description provided for @enumLockedBalanceShort.
  ///
  /// In vi, this message translates to:
  /// **'Khóa do số dư'**
  String get enumLockedBalanceShort;

  /// No description provided for @enumFaulty.
  ///
  /// In vi, this message translates to:
  /// **'Bị lỗi'**
  String get enumFaulty;

  /// No description provided for @enumPendingCheck.
  ///
  /// In vi, this message translates to:
  /// **'Chờ kiểm tra'**
  String get enumPendingCheck;

  /// No description provided for @enumMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'Bảo trì'**
  String get enumMaintenance;

  /// No description provided for @enumInitializing.
  ///
  /// In vi, this message translates to:
  /// **'Đang khởi tạo'**
  String get enumInitializing;

  /// No description provided for @enumLocked.
  ///
  /// In vi, this message translates to:
  /// **'Đã khóa'**
  String get enumLocked;

  /// No description provided for @enumUnlocked.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở khóa'**
  String get enumUnlocked;

  /// No description provided for @enumOpen.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở'**
  String get enumOpen;

  /// No description provided for @enumClosed.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng'**
  String get enumClosed;

  /// No description provided for @enumOpening.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở...'**
  String get enumOpening;

  /// No description provided for @enumClosing.
  ///
  /// In vi, this message translates to:
  /// **'Đang đóng...'**
  String get enumClosing;

  /// No description provided for @enumOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến'**
  String get enumOffline;

  /// No description provided for @enumFood.
  ///
  /// In vi, this message translates to:
  /// **'Thực phẩm'**
  String get enumFood;

  /// No description provided for @enumOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get enumOther;

  /// No description provided for @unitMinute.
  ///
  /// In vi, this message translates to:
  /// **'phút'**
  String get unitMinute;

  /// No description provided for @unitHour.
  ///
  /// In vi, this message translates to:
  /// **'giờ'**
  String get unitHour;

  /// No description provided for @unitDay.
  ///
  /// In vi, this message translates to:
  /// **'ngày'**
  String get unitDay;

  /// No description provided for @unitWeek.
  ///
  /// In vi, this message translates to:
  /// **'tuần'**
  String get unitWeek;

  /// No description provided for @unitMonth.
  ///
  /// In vi, this message translates to:
  /// **'tháng'**
  String get unitMonth;

  /// No description provided for @minutesShort.
  ///
  /// In vi, this message translates to:
  /// **'{minutes} phút'**
  String minutesShort(Object minutes);

  /// No description provided for @qrSendingOpen.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi lệnh mở ô...'**
  String get qrSendingOpen;

  /// No description provided for @qrOpenedTest.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở ô (thử tủ)'**
  String get qrOpenedTest;

  /// No description provided for @qrNotOpened.
  ///
  /// In vi, this message translates to:
  /// **'Chưa mở được ô'**
  String get qrNotOpened;

  /// No description provided for @qrLockerBox.
  ///
  /// In vi, this message translates to:
  /// **'Tủ #{locker} · ô #{box}'**
  String qrLockerBox(Object locker, Object box);

  /// No description provided for @qrNotLockrCode.
  ///
  /// In vi, this message translates to:
  /// **'Đây không phải mã QR Lock.R. Hãy quét mã trên màn hình tủ hoặc tem dán trên ô tủ.'**
  String get qrNotLockrCode;

  /// No description provided for @boxStickerChecking.
  ///
  /// In vi, this message translates to:
  /// **'Đang tìm đơn của bạn ở ô này...'**
  String get boxStickerChecking;

  /// No description provided for @boxStickerOpenQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Mở {box}?'**
  String boxStickerOpenQuestion(Object box);

  /// No description provided for @boxStickerOrderAt.
  ///
  /// In vi, this message translates to:
  /// **'Đơn {order} · {locker}'**
  String boxStickerOrderAt(Object order, Object locker);

  /// No description provided for @boxStickerDropNote.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô để bỏ đồ vào. Chỉ mở khi bạn đang đứng trước tủ.'**
  String get boxStickerDropNote;

  /// No description provided for @boxStickerRentalNote.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô để lấy hoặc cất đồ, lượt thuê vẫn tiếp tục. Chỉ mở khi bạn đang đứng trước tủ.'**
  String get boxStickerRentalNote;

  /// No description provided for @boxStickerPickupNote.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô là xác nhận bạn lấy hàng và đơn sẽ hoàn tất. Chỉ mở khi bạn đang đứng trước tủ.'**
  String get boxStickerPickupNote;

  /// No description provided for @boxStickerOpenAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô'**
  String get boxStickerOpenAction;

  /// No description provided for @boxStickerOpened.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở {box}'**
  String boxStickerOpened(Object box);

  /// No description provided for @boxStickerDropNext.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ đồ vào rồi đóng cửa. Sau đó vào đơn và xác nhận đã bỏ đồ.'**
  String get boxStickerDropNext;

  /// No description provided for @boxStickerOtherBox.
  ///
  /// In vi, this message translates to:
  /// **'Đơn của bạn ở tủ này nằm ở {orderBox}, không phải {scannedBox}. Hãy quét tem dán trên đúng ô.'**
  String boxStickerOtherBox(Object orderBox, Object scannedBox);

  /// No description provided for @boxStickerAnotherBox.
  ///
  /// In vi, this message translates to:
  /// **'ô khác'**
  String get boxStickerAnotherBox;

  /// No description provided for @boxStickerNoOrder.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có đơn nào đang mở được {box} ở {locker}.'**
  String boxStickerNoOrder(Object box, Object locker);

  /// No description provided for @boxStickerViewOrders.
  ///
  /// In vi, this message translates to:
  /// **'Xem đơn'**
  String get boxStickerViewOrders;

  /// No description provided for @qrConfirmingKiosk.
  ///
  /// In vi, this message translates to:
  /// **'Đang xác nhận đăng nhập kiosk...'**
  String get qrConfirmingKiosk;

  /// No description provided for @qrAtLocker.
  ///
  /// In vi, this message translates to:
  /// **' tại {name}'**
  String qrAtLocker(Object name);

  /// No description provided for @qrKioskLoggedIn.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng nhập trên kiosk{where}'**
  String qrKioskLoggedIn(Object where);

  /// No description provided for @qrKioskLoginFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đăng nhập được kiosk'**
  String get qrKioskLoginFailedTitle;

  /// No description provided for @qrKioskLoginFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không xác nhận được đăng nhập kiosk. Vui lòng thử lại.'**
  String get qrKioskLoginFailed;

  /// No description provided for @qrScan.
  ///
  /// In vi, this message translates to:
  /// **'Quét mã QR'**
  String get qrScan;

  /// No description provided for @qrLoginToScan.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần đăng nhập để quét mã QR'**
  String get qrLoginToScan;

  /// No description provided for @qrAimHint.
  ///
  /// In vi, this message translates to:
  /// **'Quét mã trên màn hình kiosk để đăng nhập, hoặc tem dán trên ô để mở ô đơn của bạn. App luôn hỏi lại trước.'**
  String get qrAimHint;

  /// No description provided for @qrEnterManually.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã thủ công'**
  String get qrEnterManually;

  /// No description provided for @qrCameraPermission.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng chưa được cấp quyền camera. Hãy cấp quyền trong cài đặt máy hoặc nhập mã thủ công.'**
  String get qrCameraPermission;

  /// No description provided for @qrCameraUnsupported.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị không hỗ trợ quét mã bằng camera. Hãy nhập mã thủ công.'**
  String get qrCameraUnsupported;

  /// No description provided for @qrCameraFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được camera. Hãy thử lại hoặc nhập mã thủ công.'**
  String get qrCameraFailed;

  /// No description provided for @qrKioskLoginQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập kiosk?'**
  String get qrKioskLoginQuestion;

  /// No description provided for @qrKioskLoginBody.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản Lock.R của bạn sẽ được đăng nhập trên kiosk vừa hiện mã. Chỉ xác nhận khi bạn đang đứng trước kiosk đó.'**
  String get qrKioskLoginBody;

  /// No description provided for @qrKioskConfirmCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã xác nhận trên kiosk'**
  String get qrKioskConfirmCode;

  /// No description provided for @qrKioskLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập kiosk'**
  String get qrKioskLogin;

  /// No description provided for @qrWrongCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã chưa đúng. Kiểm tra lại mã phiên và mã xác nhận đang hiện trên kiosk.'**
  String get qrWrongCode;

  /// No description provided for @qrEnterKioskCode.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã đăng nhập kiosk'**
  String get qrEnterKioskCode;

  /// No description provided for @qrEnterKioskCodeHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã phiên và mã xác nhận đang hiện dưới mã QR trên màn hình kiosk.'**
  String get qrEnterKioskCodeHint;

  /// No description provided for @qrSessionCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã phiên'**
  String get qrSessionCode;

  /// No description provided for @qrConfirmCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã xác nhận'**
  String get qrConfirmCode;

  /// No description provided for @mapNoLocation.
  ///
  /// In vi, this message translates to:
  /// **'Không lấy được vị trí của bạn — chỉ hiển thị tủ.'**
  String get mapNoLocation;

  /// No description provided for @mapFindingRoute.
  ///
  /// In vi, this message translates to:
  /// **'Đang tìm đường...'**
  String get mapFindingRoute;

  /// No description provided for @mapRemaining.
  ///
  /// In vi, this message translates to:
  /// **'{distance} còn lại'**
  String mapRemaining(Object distance);

  /// No description provided for @mapStopNavigation.
  ///
  /// In vi, this message translates to:
  /// **'Dừng dẫn đường'**
  String get mapStopNavigation;

  /// No description provided for @mapStartNavigation.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu dẫn đường'**
  String get mapStartNavigation;

  /// No description provided for @mapGetMyLocation.
  ///
  /// In vi, this message translates to:
  /// **'Lấy vị trí của bạn'**
  String get mapGetMyLocation;

  /// No description provided for @mapFindingAddress.
  ///
  /// In vi, this message translates to:
  /// **'Đang tìm vị trí theo địa chỉ...'**
  String get mapFindingAddress;

  /// No description provided for @mapApproximateByAddress.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí gần đúng, tìm theo địa chỉ.'**
  String get mapApproximateByAddress;

  /// No description provided for @mapAddressNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy địa chỉ này trên bản đồ. Kiểm tra mạng rồi thử lại.'**
  String get mapAddressNotFound;

  /// No description provided for @mapRouteFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa vẽ được đường đi. Kiểm tra mạng rồi thử lại.'**
  String get mapRouteFailed;

  /// No description provided for @mapCompassFollow.
  ///
  /// In vi, this message translates to:
  /// **'Xoay bản đồ theo hướng điện thoại'**
  String get mapCompassFollow;

  /// No description provided for @mapCompassNorth.
  ///
  /// In vi, this message translates to:
  /// **'Khoá hướng Bắc lên trên'**
  String get mapCompassNorth;

  /// No description provided for @mapArrived.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã tới gần điểm đến'**
  String get mapArrived;

  /// No description provided for @mediaBadResponse.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ ảnh trả về dữ liệu không hợp lệ, vui lòng thử lại'**
  String get mediaBadResponse;

  /// No description provided for @mediaUploadCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã huỷ tải ảnh'**
  String get mediaUploadCancelled;

  /// No description provided for @mediaCannotConnect.
  ///
  /// In vi, this message translates to:
  /// **'Không kết nối được máy chủ, kiểm tra mạng rồi thử lại'**
  String get mediaCannotConnect;

  /// No description provided for @mediaPurposeForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền tải loại ảnh này'**
  String get mediaPurposeForbidden;

  /// No description provided for @mediaNoUploadPermission.
  ///
  /// In vi, this message translates to:
  /// **'Không lấy được quyền tải ảnh, vui lòng thử lại'**
  String get mediaNoUploadPermission;

  /// No description provided for @mediaUploadNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được ảnh lên, kiểm tra kết nối mạng rồi thử lại'**
  String get mediaUploadNetwork;

  /// No description provided for @mediaSessionExpired.
  ///
  /// In vi, this message translates to:
  /// **'Phiên tải ảnh đã hết hạn, vui lòng thử lại'**
  String get mediaSessionExpired;

  /// No description provided for @mediaTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh quá lớn, vui lòng chọn ảnh khác'**
  String get mediaTooLarge;

  /// No description provided for @mediaFormatUnsupported.
  ///
  /// In vi, this message translates to:
  /// **'Định dạng ảnh không được hỗ trợ (dùng JPG, PNG, WEBP, HEIC)'**
  String get mediaFormatUnsupported;

  /// No description provided for @mediaServerOverloaded.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ ảnh đang quá tải, vui lòng thử lại sau ít phút'**
  String get mediaServerOverloaded;

  /// No description provided for @mediaUploadFailedRetry.
  ///
  /// In vi, this message translates to:
  /// **'Tải ảnh lên thất bại, vui lòng thử lại'**
  String get mediaUploadFailedRetry;

  /// No description provided for @mediaStorageDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống lưu ảnh đang tạm tắt. Vui lòng gửi không kèm ảnh hoặc thử lại sau.'**
  String get mediaStorageDisabled;

  /// No description provided for @mediaPurposeInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Loại ảnh tải lên không hợp lệ'**
  String get mediaPurposeInvalid;

  /// No description provided for @mediaSignatureInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh tải lên không hợp lệ, vui lòng chụp lại'**
  String get mediaSignatureInvalid;

  /// No description provided for @mediaOwnerMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh không thuộc tài khoản của bạn, vui lòng tải lại'**
  String get mediaOwnerMismatch;

  /// No description provided for @mediaAttachmentLimit.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu đã đạt số ảnh tối đa cho phép'**
  String get mediaAttachmentLimit;

  /// No description provided for @mediaAttachmentStageInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Loại ảnh không hợp lệ cho phiếu này'**
  String get mediaAttachmentStageInvalid;

  /// No description provided for @mediaReportNotInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu chưa ở trạng thái đang xử lý'**
  String get mediaReportNotInProgress;

  /// No description provided for @mediaReportResolved.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu đã hoàn tất, không thể thêm ảnh'**
  String get mediaReportResolved;

  /// No description provided for @mediaReportNotAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không phải kỹ thuật viên được giao phiếu này'**
  String get mediaReportNotAssigned;

  /// No description provided for @mediaReportNotOwned.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không phải người gửi phiếu này'**
  String get mediaReportNotOwned;

  /// No description provided for @mediaDeleteForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền xoá ảnh này'**
  String get mediaDeleteForbidden;

  /// No description provided for @mediaResolutionPhotoRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần ít nhất 1 ảnh nghiệm thu trước khi hoàn tất phiếu'**
  String get mediaResolutionPhotoRequired;

  /// No description provided for @mediaAlreadyAttached.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh này đã được gắn vào phiếu'**
  String get mediaAlreadyAttached;

  /// No description provided for @mediaTooLargeMax.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh quá lớn (tối đa {mb} MB), vui lòng chọn ảnh khác'**
  String mediaTooLargeMax(Object mb);

  /// No description provided for @photoAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ảnh'**
  String get photoAdd;

  /// No description provided for @photoMax.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa {count} ảnh'**
  String photoMax(Object count);

  /// No description provided for @photoTakeCamera.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh từ máy ảnh'**
  String get photoTakeCamera;

  /// No description provided for @photoPickGalleryMax.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh từ thư viện (tối đa {count})'**
  String photoPickGalleryMax(Object count);

  /// No description provided for @photoPickGallery.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh từ thư viện'**
  String get photoPickGallery;

  /// No description provided for @photoCameraDenied.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được máy ảnh. Hãy cấp quyền camera trong cài đặt.'**
  String get photoCameraDenied;

  /// No description provided for @photoGalleryDenied.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được thư viện ảnh. Hãy cấp quyền ảnh trong cài đặt.'**
  String get photoGalleryDenied;

  /// No description provided for @photoUploadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Tải ảnh thất bại'**
  String get photoUploadFailed;

  /// No description provided for @photoNumber.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh {number}'**
  String photoNumber(Object number);

  /// No description provided for @attachmentReport.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hiện trường (người báo)'**
  String get attachmentReport;

  /// No description provided for @attachmentInspection.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh xác nhận của KTV'**
  String get attachmentInspection;

  /// No description provided for @attachmentProgress.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh trong quá trình sửa'**
  String get attachmentProgress;

  /// No description provided for @attachmentResolution.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh nghiệm thu'**
  String get attachmentResolution;

  /// No description provided for @attachmentPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh'**
  String get attachmentPhoto;

  /// No description provided for @attachmentCount.
  ///
  /// In vi, this message translates to:
  /// **'({count} ảnh):'**
  String attachmentCount(Object count);

  /// No description provided for @attachmentNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ảnh'**
  String get attachmentNone;

  /// No description provided for @attachmentLocation.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí {lat}, {lng}'**
  String attachmentLocation(Object lat, Object lng);

  /// No description provided for @attachmentLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được ảnh'**
  String get attachmentLoadFailed;

  /// No description provided for @paymentSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán thành công'**
  String get paymentSuccess;

  /// No description provided for @paymentFailed.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán thất bại'**
  String get paymentFailed;

  /// No description provided for @paymentSuccessExclaim.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán thành công!'**
  String get paymentSuccessExclaim;

  /// No description provided for @paymentPreparingPin.
  ///
  /// In vi, this message translates to:
  /// **'Đang chuẩn bị mã PIN mở ô tủ...'**
  String get paymentPreparingPin;

  /// No description provided for @paymentTapToContinue.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để tiếp tục'**
  String get paymentTapToContinue;

  /// No description provided for @locationPick.
  ///
  /// In vi, this message translates to:
  /// **'Chọn vị trí'**
  String get locationPick;

  /// No description provided for @locationSearchAddress.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm địa chỉ...'**
  String get locationSearchAddress;

  /// No description provided for @locationConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận vị trí'**
  String get locationConfirm;

  /// No description provided for @commonYou.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get commonYou;

  /// No description provided for @commonSeeAllLower.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả'**
  String get commonSeeAllLower;

  /// No description provided for @commonDirections.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đường'**
  String get commonDirections;

  /// No description provided for @commonAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ'**
  String get commonAddress;

  /// No description provided for @commonDistance.
  ///
  /// In vi, this message translates to:
  /// **'Khoảng cách'**
  String get commonDistance;

  /// No description provided for @commonStatus.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái'**
  String get commonStatus;

  /// No description provided for @commonLocation.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí'**
  String get commonLocation;

  /// No description provided for @commonSize.
  ///
  /// In vi, this message translates to:
  /// **'Kích cỡ'**
  String get commonSize;

  /// No description provided for @commonBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get commonBack;

  /// No description provided for @commonNoAddress.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có địa chỉ'**
  String get commonNoAddress;

  /// No description provided for @commonFavorites.
  ///
  /// In vi, this message translates to:
  /// **'Yêu thích'**
  String get commonFavorites;

  /// No description provided for @commonOffers.
  ///
  /// In vi, this message translates to:
  /// **'Ưu đãi'**
  String get commonOffers;

  /// No description provided for @commonReportIssue.
  ///
  /// In vi, this message translates to:
  /// **'Báo sự cố'**
  String get commonReportIssue;

  /// No description provided for @commonReports.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo'**
  String get commonReports;

  /// No description provided for @commonStatusActive.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động'**
  String get commonStatusActive;

  /// No description provided for @commonStatusSuspended.
  ///
  /// In vi, this message translates to:
  /// **'Tạm ngưng'**
  String get commonStatusSuspended;

  /// No description provided for @lockerPausedNoTechnician.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có kỹ thuật viên phụ trách — tạm ngưng nhận đơn'**
  String get lockerPausedNoTechnician;

  /// No description provided for @lockerPausedNoOrders.
  ///
  /// In vi, this message translates to:
  /// **'Tạm ngưng nhận đơn'**
  String get lockerPausedNoOrders;

  /// No description provided for @commonDisconnected.
  ///
  /// In vi, this message translates to:
  /// **'Mất kết nối'**
  String get commonDisconnected;

  /// No description provided for @commonOnline.
  ///
  /// In vi, this message translates to:
  /// **'Trực tuyến'**
  String get commonOnline;

  /// No description provided for @commonInUseShort.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng'**
  String get commonInUseShort;

  /// No description provided for @commonReservedShort.
  ///
  /// In vi, this message translates to:
  /// **'Đã đặt'**
  String get commonReservedShort;

  /// No description provided for @commonBroken.
  ///
  /// In vi, this message translates to:
  /// **'Hỏng'**
  String get commonBroken;

  /// No description provided for @commonEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Trống'**
  String get commonEmpty;

  /// No description provided for @commonExpired.
  ///
  /// In vi, this message translates to:
  /// **'Hết hạn'**
  String get commonExpired;

  /// No description provided for @commonHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử'**
  String get commonHistory;

  /// No description provided for @commonAvailable.
  ///
  /// In vi, this message translates to:
  /// **'Khả dụng'**
  String get commonAvailable;

  /// No description provided for @commonCopiedValue.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép: {value}'**
  String commonCopiedValue(Object value);

  /// No description provided for @commonStartDate.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get commonStartDate;

  /// No description provided for @commonEndDate.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc'**
  String get commonEndDate;

  /// No description provided for @commonHowToUse.
  ///
  /// In vi, this message translates to:
  /// **'Cách sử dụng'**
  String get commonHowToUse;

  /// No description provided for @commonTapToCopy.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để sao chép mã'**
  String get commonTapToCopy;

  /// No description provided for @commonUnlimitedTime.
  ///
  /// In vi, this message translates to:
  /// **'Không giới hạn thời gian'**
  String get commonUnlimitedTime;

  /// No description provided for @commonExchange.
  ///
  /// In vi, this message translates to:
  /// **'Đổi'**
  String get commonExchange;

  /// No description provided for @commonSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu'**
  String get commonSaved;

  /// No description provided for @commonLoadFailedData.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được dữ liệu'**
  String get commonLoadFailedData;

  /// No description provided for @boxNumberLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ô số {number}'**
  String boxNumberLabel(Object number);

  /// No description provided for @boxRowCol.
  ///
  /// In vi, this message translates to:
  /// **'Ô hàng {row}, cột {col}'**
  String boxRowCol(Object row, Object col);

  /// No description provided for @rowCol.
  ///
  /// In vi, this message translates to:
  /// **'Hàng {row}, cột {col}'**
  String rowCol(Object row, Object col);

  /// No description provided for @boxHash.
  ///
  /// In vi, this message translates to:
  /// **'Ô #{number}'**
  String boxHash(Object number);

  /// No description provided for @orderHash.
  ///
  /// In vi, this message translates to:
  /// **'Đơn #{id}'**
  String orderHash(Object id);

  /// No description provided for @homeSendByDrone.
  ///
  /// In vi, this message translates to:
  /// **'Gửi hàng bằng drone'**
  String get homeSendByDrone;

  /// No description provided for @homeDropPoints.
  ///
  /// In vi, this message translates to:
  /// **'Điểm gửi'**
  String get homeDropPoints;

  /// No description provided for @homeRentLocker.
  ///
  /// In vi, this message translates to:
  /// **'Thuê tủ'**
  String get homeRentLocker;

  /// No description provided for @homeLockerOrders.
  ///
  /// In vi, this message translates to:
  /// **'Đơn tủ'**
  String get homeLockerOrders;

  /// No description provided for @homeUtilities.
  ///
  /// In vi, this message translates to:
  /// **'Tiện ích'**
  String get homeUtilities;

  /// No description provided for @homeDroneDelivery.
  ///
  /// In vi, this message translates to:
  /// **'Giao bằng drone'**
  String get homeDroneDelivery;

  /// No description provided for @homeActiveOrders.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đang xử lý'**
  String get homeActiveOrders;

  /// No description provided for @homePickupDeadline.
  ///
  /// In vi, this message translates to:
  /// **'Hạn lấy đồ'**
  String get homePickupDeadline;

  /// No description provided for @stepCreateOrder.
  ///
  /// In vi, this message translates to:
  /// **'Tạo đơn'**
  String get stepCreateOrder;

  /// No description provided for @stepFlightTeamAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Đội bay nhận'**
  String get stepFlightTeamAccepted;

  /// No description provided for @stepFlying.
  ///
  /// In vi, this message translates to:
  /// **'Đang bay'**
  String get stepFlying;

  /// No description provided for @stepDropReported.
  ///
  /// In vi, this message translates to:
  /// **'Báo rơi kiện'**
  String get stepDropReported;

  /// No description provided for @stepIntoLocker.
  ///
  /// In vi, this message translates to:
  /// **'Vào tủ nhận'**
  String get stepIntoLocker;

  /// No description provided for @stepDropIntoLocker.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ vào tủ'**
  String get stepDropIntoLocker;

  /// No description provided for @stepStoring.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu tủ'**
  String get stepStoring;

  /// No description provided for @stepInLocker.
  ///
  /// In vi, this message translates to:
  /// **'Đã vào tủ'**
  String get stepInLocker;

  /// No description provided for @stepTransit.
  ///
  /// In vi, this message translates to:
  /// **'Vận chuyển'**
  String get stepTransit;

  /// No description provided for @stepAwaitingPickup.
  ///
  /// In vi, this message translates to:
  /// **'Chờ nhận'**
  String get stepAwaitingPickup;

  /// No description provided for @homeUtilitiesServices.
  ///
  /// In vi, this message translates to:
  /// **'Tiện ích & Dịch vụ'**
  String get homeUtilitiesServices;

  /// No description provided for @homeSendDrone.
  ///
  /// In vi, this message translates to:
  /// **'Gửi drone'**
  String get homeSendDrone;

  /// No description provided for @homeKioskLocations.
  ///
  /// In vi, this message translates to:
  /// **'Các nơi đặt kiosk'**
  String get homeKioskLocations;

  /// No description provided for @homeNoLockerLocations.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có nơi đặt locker nào'**
  String get homeNoLockerLocations;

  /// No description provided for @homeOngoingOffers.
  ///
  /// In vi, this message translates to:
  /// **'Ưu đãi đang diễn ra'**
  String get homeOngoingOffers;

  /// No description provided for @storeDefaultName.
  ///
  /// In vi, this message translates to:
  /// **'Cửa hàng'**
  String get storeDefaultName;

  /// No description provided for @storeFavoritesLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách yêu thích.'**
  String get storeFavoritesLoadFailed;

  /// No description provided for @storeFavoritesSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm gửi bạn đã lưu'**
  String get storeFavoritesSubtitle;

  /// No description provided for @storeFavoritesLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải danh sách yêu thích...'**
  String get storeFavoritesLoading;

  /// No description provided for @storeNoFavorites.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có cửa hàng yêu thích'**
  String get storeNoFavorites;

  /// No description provided for @storeNoFavoritesHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhấn vào biểu tượng trái tim ở một cửa hàng để lưu lại đây.'**
  String get storeNoFavoritesHint;

  /// No description provided for @storeExplore.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá cửa hàng'**
  String get storeExplore;

  /// No description provided for @storeAddedFavorite.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm vào yêu thích'**
  String get storeAddedFavorite;

  /// No description provided for @storeRemovedFavorite.
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ khỏi yêu thích'**
  String get storeRemovedFavorite;

  /// No description provided for @storeFavoriteSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được danh sách yêu thích.'**
  String get storeFavoriteSaveFailed;

  /// No description provided for @storeEnableLocation.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng bật dịch vụ định vị.'**
  String get storeEnableLocation;

  /// No description provided for @storeNeedLocation.
  ///
  /// In vi, this message translates to:
  /// **'Cần quyền vị trí để tìm cửa hàng gần bạn.'**
  String get storeNeedLocation;

  /// No description provided for @storeNoCurrentLocation.
  ///
  /// In vi, this message translates to:
  /// **'Không lấy được vị trí hiện tại.'**
  String get storeNoCurrentLocation;

  /// No description provided for @storeListLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách cửa hàng.'**
  String get storeListLoadFailed;

  /// No description provided for @storeListSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá điểm tủ & đối tác liên kết'**
  String get storeListSubtitle;

  /// No description provided for @storeSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo tên hoặc địa chỉ'**
  String get storeSearchHint;

  /// No description provided for @storeListLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải danh sách điểm tủ...'**
  String get storeListLoading;

  /// No description provided for @storeNone.
  ///
  /// In vi, this message translates to:
  /// **'Không có cửa hàng nào'**
  String get storeNone;

  /// No description provided for @storeRatingsLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được đánh giá.'**
  String get storeRatingsLoadFailed;

  /// No description provided for @storeInfoLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được thông tin cửa hàng.'**
  String get storeInfoLoadFailed;

  /// No description provided for @storeNoLocation.
  ///
  /// In vi, this message translates to:
  /// **'Cửa hàng chưa có vị trí.'**
  String get storeNoLocation;

  /// No description provided for @storeDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết điểm gửi'**
  String get storeDetailTitle;

  /// No description provided for @storeDetailSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm tủ & đối tác liên kết'**
  String get storeDetailSubtitle;

  /// No description provided for @storeInfoLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải thông tin...'**
  String get storeInfoLoading;

  /// No description provided for @storeRatingCount.
  ///
  /// In vi, this message translates to:
  /// **'  ·  {count} đánh giá'**
  String storeRatingCount(Object count);

  /// No description provided for @storeViewLockers.
  ///
  /// In vi, this message translates to:
  /// **'Xem tủ'**
  String get storeViewLockers;

  /// No description provided for @storeCustomerReviews.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá từ khách hàng'**
  String get storeCustomerReviews;

  /// No description provided for @storeNoReviews.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đánh giá nào'**
  String get storeNoReviews;

  /// No description provided for @storeTemporarilyClosed.
  ///
  /// In vi, this message translates to:
  /// **'Tạm đóng'**
  String get storeTemporarilyClosed;

  /// No description provided for @storeCustomer.
  ///
  /// In vi, this message translates to:
  /// **'Khách hàng'**
  String get storeCustomer;

  /// No description provided for @storeOpen.
  ///
  /// In vi, this message translates to:
  /// **'Mở cửa'**
  String get storeOpen;

  /// No description provided for @storeDistanceFromYou.
  ///
  /// In vi, this message translates to:
  /// **'Cách bạn {km} km'**
  String storeDistanceFromYou(Object km);

  /// No description provided for @lockerHash.
  ///
  /// In vi, this message translates to:
  /// **'Tủ #{id}'**
  String lockerHash(Object id);

  /// No description provided for @lockerLockerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tủ locker'**
  String get lockerLockerTitle;

  /// No description provided for @lockerPhysicalLocation.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí tủ vật lý'**
  String get lockerPhysicalLocation;

  /// No description provided for @lockerListLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải danh sách tủ...'**
  String get lockerListLoading;

  /// No description provided for @lockerDroneCellHint.
  ///
  /// In vi, this message translates to:
  /// **'Chạm vào ô drone còn trống (màu tím) để gửi hàng bằng drone tới tủ khác.'**
  String get lockerDroneCellHint;

  /// No description provided for @lockerViewOnMap.
  ///
  /// In vi, this message translates to:
  /// **'Xem vị trí trên bản đồ'**
  String get lockerViewOnMap;

  /// No description provided for @lockerKioskPoint.
  ///
  /// In vi, this message translates to:
  /// **'ĐIỂM ĐẶT KIOSK'**
  String get lockerKioskPoint;

  /// No description provided for @lockerCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} tủ locker'**
  String lockerCount(Object count);

  /// No description provided for @lockerTapToSeeFree.
  ///
  /// In vi, this message translates to:
  /// **'Chạm vào tủ để xem ô trống'**
  String get lockerTapToSeeFree;

  /// No description provided for @lockerDefaultName.
  ///
  /// In vi, this message translates to:
  /// **'Tủ'**
  String get lockerDefaultName;

  /// No description provided for @lockerOfflineCantBook.
  ///
  /// In vi, this message translates to:
  /// **'Tủ đang mất kết nối với máy chủ nên tạm thời chưa đặt được ô.'**
  String get lockerOfflineCantBook;

  /// No description provided for @lockerUnderMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'Tủ đang bảo trì kỹ thuật, tạm ngưng nhận đơn.'**
  String get lockerUnderMaintenance;

  /// No description provided for @lockerSuspended.
  ///
  /// In vi, this message translates to:
  /// **'Tủ đang tạm ngưng hoạt động.'**
  String get lockerSuspended;

  /// No description provided for @lockerFreeOfTotal.
  ///
  /// In vi, this message translates to:
  /// **'{available}/{total} ô trống'**
  String lockerFreeOfTotal(Object available, Object total);

  /// No description provided for @lockerNoCellsConfigured.
  ///
  /// In vi, this message translates to:
  /// **'Tủ chưa có ô nào được cấu hình'**
  String get lockerNoCellsConfigured;

  /// No description provided for @lockerBoxPendingCheck.
  ///
  /// In vi, this message translates to:
  /// **'đang chờ kỹ thuật viên kiểm tra sự cố'**
  String get lockerBoxPendingCheck;

  /// No description provided for @lockerBoxBroken.
  ///
  /// In vi, this message translates to:
  /// **'đang hỏng'**
  String get lockerBoxBroken;

  /// No description provided for @lockerBoxUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'{box} {state}. Hãy chọn ô khác.'**
  String lockerBoxUnavailable(Object box, Object state);

  /// No description provided for @lockerBoxUnavailableReason.
  ///
  /// In vi, this message translates to:
  /// **'{box} {state}: {reason}. Hãy chọn ô khác.'**
  String lockerBoxUnavailableReason(Object box, Object state, Object reason);

  /// No description provided for @lockerScreen7.
  ///
  /// In vi, this message translates to:
  /// **'Màn hình 7\"'**
  String get lockerScreen7;

  /// No description provided for @lockerFaultBroken.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi / Hỏng'**
  String get lockerFaultBroken;

  /// No description provided for @lockerDoorOpen.
  ///
  /// In vi, this message translates to:
  /// **'Cửa mở'**
  String get lockerDoorOpen;

  /// No description provided for @lockerDoorClosed.
  ///
  /// In vi, this message translates to:
  /// **'Cửa đóng'**
  String get lockerDoorClosed;

  /// No description provided for @lockerScreen.
  ///
  /// In vi, this message translates to:
  /// **'Màn hình'**
  String get lockerScreen;

  /// No description provided for @lockerKioskScreen.
  ///
  /// In vi, this message translates to:
  /// **'Màn hình kiosk'**
  String get lockerKioskScreen;

  /// No description provided for @lockerKioskHelp.
  ///
  /// In vi, this message translates to:
  /// **'Tại màn hình kiosk, bạn có thể nhập mã PIN của đơn để mở ô, hoặc đăng nhập bằng cách quét mã QR trên kiosk với nút quét ở trang chủ ứng dụng.'**
  String get lockerKioskHelp;

  /// No description provided for @lockerKioskOffline.
  ///
  /// In vi, this message translates to:
  /// **'Tủ đang mất kết nối với máy chủ: màn hình có thể không phản hồi và chưa đặt được ô mới.'**
  String get lockerKioskOffline;

  /// No description provided for @lockerReportKioskIssue.
  ///
  /// In vi, this message translates to:
  /// **'Báo sự cố màn hình kiosk'**
  String get lockerReportKioskIssue;

  /// No description provided for @lockerBrokenUpper.
  ///
  /// In vi, this message translates to:
  /// **'HỎNG'**
  String get lockerBrokenUpper;

  /// No description provided for @lockerPendingCheckUpper.
  ///
  /// In vi, this message translates to:
  /// **'CHỜ KIỂM TRA'**
  String get lockerPendingCheckUpper;

  /// No description provided for @lockerPendingCheck.
  ///
  /// In vi, this message translates to:
  /// **'Chờ kiểm tra'**
  String get lockerPendingCheck;

  /// No description provided for @lockerCleaning.
  ///
  /// In vi, this message translates to:
  /// **'Vệ sinh'**
  String get lockerCleaning;

  /// No description provided for @lockerDroneReceive.
  ///
  /// In vi, this message translates to:
  /// **'Nhận Drone'**
  String get lockerDroneReceive;

  /// No description provided for @lockerReady.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng'**
  String get lockerReady;

  /// No description provided for @sizeSmall.
  ///
  /// In vi, this message translates to:
  /// **'Nhỏ (S)'**
  String get sizeSmall;

  /// No description provided for @sizeMedium.
  ///
  /// In vi, this message translates to:
  /// **'Vừa (M)'**
  String get sizeMedium;

  /// No description provided for @sizeLarge.
  ///
  /// In vi, this message translates to:
  /// **'Lớn (L)'**
  String get sizeLarge;

  /// No description provided for @sizeXlSuitcase.
  ///
  /// In vi, this message translates to:
  /// **'Vali cỡ lớn (XL)'**
  String get sizeXlSuitcase;

  /// No description provided for @lockerEmptySuitcaseBox.
  ///
  /// In vi, this message translates to:
  /// **'Ô tủ vali trống'**
  String get lockerEmptySuitcaseBox;

  /// No description provided for @lockerEmptyBox.
  ///
  /// In vi, this message translates to:
  /// **'Ô tủ trống'**
  String get lockerEmptyBox;

  /// No description provided for @lockerWhatToDo.
  ///
  /// In vi, this message translates to:
  /// **'Bạn muốn làm gì với ô tủ này?'**
  String get lockerWhatToDo;

  /// No description provided for @lockerRentSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo giờ hoặc ngày'**
  String get lockerRentSubtitle;

  /// No description provided for @lockerSendParcel.
  ///
  /// In vi, this message translates to:
  /// **'Gửi hàng'**
  String get lockerSendParcel;

  /// No description provided for @lockerSendSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển C2C'**
  String get lockerSendSubtitle;

  /// No description provided for @lockerReportBoxIssue.
  ///
  /// In vi, this message translates to:
  /// **'Gặp sự cố với ô này? Báo cáo ngay'**
  String get lockerReportBoxIssue;

  /// No description provided for @lockerNoLockers.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tủ locker'**
  String get lockerNoLockers;

  /// No description provided for @lockerStoreNoActiveLockers.
  ///
  /// In vi, this message translates to:
  /// **'Cửa hàng này chưa có tủ locker đang hoạt động.'**
  String get lockerStoreNoActiveLockers;

  /// No description provided for @lockerCabinetIdRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cabinet ID không được để trống'**
  String get lockerCabinetIdRequired;

  /// No description provided for @lockerLocationIdRequired.
  ///
  /// In vi, this message translates to:
  /// **'Location ID không được để trống'**
  String get lockerLocationIdRequired;

  /// No description provided for @lockerOfflinePickOther.
  ///
  /// In vi, this message translates to:
  /// **'Tủ đang mất kết nối nên chưa đặt được ô. Vui lòng chọn tủ khác hoặc thử lại sau.'**
  String get lockerOfflinePickOther;

  /// No description provided for @lockerMaintenancePickOther.
  ///
  /// In vi, this message translates to:
  /// **'Tủ đang bảo trì nên tạm ngưng nhận đơn. Vui lòng chọn tủ khác.'**
  String get lockerMaintenancePickOther;

  /// No description provided for @lockerSuspendedCantBook.
  ///
  /// In vi, this message translates to:
  /// **'Tủ đang tạm ngưng hoạt động nên chưa đặt được ô.'**
  String get lockerSuspendedCantBook;

  /// No description provided for @groupSmall.
  ///
  /// In vi, this message translates to:
  /// **'Ô nhỏ (S)'**
  String get groupSmall;

  /// No description provided for @groupMedium.
  ///
  /// In vi, this message translates to:
  /// **'Ô vừa (M)'**
  String get groupMedium;

  /// No description provided for @groupLarge.
  ///
  /// In vi, this message translates to:
  /// **'Ô lớn (L)'**
  String get groupLarge;

  /// No description provided for @groupStandard.
  ///
  /// In vi, this message translates to:
  /// **'Ô thường'**
  String get groupStandard;

  /// No description provided for @groupXl.
  ///
  /// In vi, this message translates to:
  /// **'Ô vali (XL)'**
  String get groupXl;

  /// No description provided for @groupDrone.
  ///
  /// In vi, this message translates to:
  /// **'Ô drone'**
  String get groupDrone;

  /// No description provided for @cellTypeDroneRoof.
  ///
  /// In vi, this message translates to:
  /// **'Drone (Nóc tủ)'**
  String get cellTypeDroneRoof;

  /// No description provided for @cellTypeSuitcase.
  ///
  /// In vi, this message translates to:
  /// **'Vali (XL)'**
  String get cellTypeSuitcase;

  /// No description provided for @cellTypeStandard.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu chuẩn'**
  String get cellTypeStandard;

  /// No description provided for @cellOutOfService.
  ///
  /// In vi, this message translates to:
  /// **'Ngưng dùng'**
  String get cellOutOfService;

  /// No description provided for @lockerSizeSmallDesc.
  ///
  /// In vi, this message translates to:
  /// **'Kích thước nhỏ, phù hợp cho túi xách, ví'**
  String get lockerSizeSmallDesc;

  /// No description provided for @lockerSizeMediumDesc.
  ///
  /// In vi, this message translates to:
  /// **'Kích thước trung bình, phù hợp cho ba lô'**
  String get lockerSizeMediumDesc;

  /// No description provided for @lockerSizeLargeDesc.
  ///
  /// In vi, this message translates to:
  /// **'Kích thước lớn, phù hợp cho vali'**
  String get lockerSizeLargeDesc;

  /// No description provided for @lockerStatusAvailable.
  ///
  /// In vi, this message translates to:
  /// **'Có sẵn'**
  String get lockerStatusAvailable;

  /// No description provided for @lockerStatusInUse.
  ///
  /// In vi, this message translates to:
  /// **'Đang sử dụng'**
  String get lockerStatusInUse;

  /// No description provided for @lockerStatusReserved.
  ///
  /// In vi, this message translates to:
  /// **'Đã đặt trước'**
  String get lockerStatusReserved;

  /// No description provided for @lockerStatusMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'Đang bảo trì'**
  String get lockerStatusMaintenance;

  /// No description provided for @lockerStatusOutOfService.
  ///
  /// In vi, this message translates to:
  /// **'Ngừng hoạt động'**
  String get lockerStatusOutOfService;

  /// No description provided for @lockerAlreadyRented.
  ///
  /// In vi, this message translates to:
  /// **'Tủ này đang được thuê.'**
  String get lockerAlreadyRented;

  /// No description provided for @lockerInsufficientBalance.
  ///
  /// In vi, this message translates to:
  /// **'Số dư không đủ.'**
  String get lockerInsufficientBalance;

  /// No description provided for @lockerFixedRentFailed.
  ///
  /// In vi, this message translates to:
  /// **'Thuê tủ cố định thất bại.'**
  String get lockerFixedRentFailed;

  /// No description provided for @lockerOpenCommandSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi lệnh mở tủ.'**
  String get lockerOpenCommandSent;

  /// No description provided for @lockerCloseCommandSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi lệnh đóng tủ.'**
  String get lockerCloseCommandSent;

  /// No description provided for @lockerDetailSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết vị trí tủ Lock.R'**
  String get lockerDetailSubtitle;

  /// No description provided for @lockerNoCoordinates.
  ///
  /// In vi, this message translates to:
  /// **'Tủ chưa có toạ độ nên chưa hiển thị được bản đồ và chỉ đường.'**
  String get lockerNoCoordinates;

  /// No description provided for @lockerBookService.
  ///
  /// In vi, this message translates to:
  /// **'Đặt dịch vụ'**
  String get lockerBookService;

  /// No description provided for @lockerViewLayout.
  ///
  /// In vi, this message translates to:
  /// **'Xem sơ đồ ô tủ'**
  String get lockerViewLayout;

  /// No description provided for @lockerMapTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bản đồ tủ khóa'**
  String get lockerMapTitle;

  /// No description provided for @lockerMapSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tìm điểm tủ Lock.R gần bạn nhất'**
  String get lockerMapSubtitle;

  /// No description provided for @lockerMapLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải bản đồ...'**
  String get lockerMapLoading;

  /// No description provided for @lockerNoneYet.
  ///
  /// In vi, this message translates to:
  /// **'Hiện tại chưa có tủ nào!'**
  String get lockerNoneYet;

  /// No description provided for @lockerGettingLocation.
  ///
  /// In vi, this message translates to:
  /// **'Đang lấy vị trí...'**
  String get lockerGettingLocation;

  /// No description provided for @lockerUseMyLocation.
  ///
  /// In vi, this message translates to:
  /// **'Sử dụng vị trí của bạn'**
  String get lockerUseMyLocation;

  /// No description provided for @lockerMapLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải bản đồ. Toạ độ có thể không hợp lệ.'**
  String get lockerMapLoadFailed;

  /// No description provided for @lockerInvalidCoordsHidden.
  ///
  /// In vi, this message translates to:
  /// **'{count} địa điểm có toạ độ không hợp lệ đã được ẩn.'**
  String lockerInvalidCoordsHidden(Object count);

  /// No description provided for @lockerLocating.
  ///
  /// In vi, this message translates to:
  /// **'Đang xác định vị trí...'**
  String get lockerLocating;

  /// No description provided for @lockerAddressFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể xác định địa chỉ, vui lòng thử lại'**
  String get lockerAddressFailed;

  /// No description provided for @lockerAddressFailedError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể xác định địa chỉ, vui lòng thử lại: {error}'**
  String lockerAddressFailedError(Object error);

  /// No description provided for @lockerLocationServiceOff.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ vị trí đang tắt. Vui lòng bật GPS.'**
  String get lockerLocationServiceOff;

  /// No description provided for @lockerLocationDenied.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập vị trí bị từ chối.'**
  String get lockerLocationDenied;

  /// No description provided for @lockerLocationDeniedForever.
  ///
  /// In vi, this message translates to:
  /// **'Quyền vị trí bị từ chối vĩnh viễn. Hãy bật lại trong cài đặt.'**
  String get lockerLocationDeniedForever;

  /// No description provided for @lockerOtherKiosk.
  ///
  /// In vi, this message translates to:
  /// **'Kiosk khác'**
  String get lockerOtherKiosk;

  /// No description provided for @lockerCountShort.
  ///
  /// In vi, this message translates to:
  /// **'{count} tủ'**
  String lockerCountShort(Object count);

  /// No description provided for @commonAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get commonAll;

  /// No description provided for @lockerLocationList.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách địa điểm'**
  String get lockerLocationList;

  /// No description provided for @lockerLoginToSeeLocations.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập để xem các địa điểm khả dụng'**
  String get lockerLoginToSeeLocations;

  /// No description provided for @lockerLoginRequiredLocations.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần đăng nhập để xem danh sách địa điểm'**
  String get lockerLoginRequiredLocations;

  /// No description provided for @lockerPickLocation.
  ///
  /// In vi, this message translates to:
  /// **'Chọn địa điểm để xem chi tiết'**
  String get lockerPickLocation;

  /// No description provided for @lockerSearchLocation.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm địa điểm...'**
  String get lockerSearchLocation;

  /// No description provided for @lockerNoLocations.
  ///
  /// In vi, this message translates to:
  /// **'Hiện tại chưa có địa điểm nào!'**
  String get lockerNoLocations;

  /// No description provided for @lockerNotFoundHere.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy tủ tại địa điểm này'**
  String get lockerNotFoundHere;

  /// No description provided for @lockerTryOtherLocation.
  ///
  /// In vi, this message translates to:
  /// **'Thử chọn địa điểm khác hoặc xem tất cả địa điểm khả dụng.'**
  String get lockerTryOtherLocation;

  /// No description provided for @lockerViewAllLocations.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả địa điểm'**
  String get lockerViewAllLocations;

  /// No description provided for @lockerLoadingFreeCells.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải số ô trống...'**
  String get lockerLoadingFreeCells;

  /// No description provided for @lockerCellsLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được số ô: {error}'**
  String lockerCellsLoadFailed(Object error);

  /// No description provided for @lockerFreeCells.
  ///
  /// In vi, this message translates to:
  /// **'Ô trống'**
  String get lockerFreeCells;

  /// No description provided for @lockerConnectionUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ kết nối'**
  String get lockerConnectionUnknown;

  /// No description provided for @lockerMostUsed.
  ///
  /// In vi, this message translates to:
  /// **'Hay dùng nhất'**
  String get lockerMostUsed;

  /// No description provided for @promoUnlimited.
  ///
  /// In vi, this message translates to:
  /// **'Không giới hạn'**
  String get promoUnlimited;

  /// No description provided for @promoExpired.
  ///
  /// In vi, this message translates to:
  /// **'Đã hết hạn'**
  String get promoExpired;

  /// No description provided for @promoDaysLeft.
  ///
  /// In vi, this message translates to:
  /// **'Còn {days} ngày'**
  String promoDaysLeft(Object days);

  /// No description provided for @promoHoursLeft.
  ///
  /// In vi, this message translates to:
  /// **'Còn {hours} giờ'**
  String promoHoursLeft(Object hours);

  /// No description provided for @promoMinutesLeft.
  ///
  /// In vi, this message translates to:
  /// **'Còn {minutes} phút'**
  String promoMinutesLeft(Object minutes);

  /// No description provided for @promoMinOrder.
  ///
  /// In vi, this message translates to:
  /// **'Đơn tối thiểu {amount}'**
  String promoMinOrder(Object amount);

  /// No description provided for @promoSystemWide.
  ///
  /// In vi, this message translates to:
  /// **'Toàn hệ thống'**
  String get promoSystemWide;

  /// No description provided for @promoAppliesAt.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng tại: {name}'**
  String promoAppliesAt(Object name);

  /// No description provided for @promoSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá ưu đãi đang hiệu lực hôm nay'**
  String get promoSubtitle;

  /// No description provided for @promoLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải khuyến mãi...'**
  String get promoLoading;

  /// No description provided for @promoNoneActive.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ưu đãi nào đang hiệu lực'**
  String get promoNoneActive;

  /// No description provided for @promoExpiringSoon.
  ///
  /// In vi, this message translates to:
  /// **'Sắp hết hạn'**
  String get promoExpiringSoon;

  /// No description provided for @promoSavedToMine.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu mã {code} vào \"Ưu đãi của tôi\"'**
  String promoSavedToMine(Object code);

  /// No description provided for @promoSaveNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ lưu mã. Vui lòng thử lại sau.'**
  String get promoSaveNotSupported;

  /// No description provided for @promoSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được mã — kiểm tra đăng nhập và thử lại'**
  String get promoSaveFailed;

  /// No description provided for @promoCopiedCode.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép mã: {code}'**
  String promoCopiedCode(Object code);

  /// No description provided for @promoDiscountPercent.
  ///
  /// In vi, this message translates to:
  /// **'Giảm {percent}%'**
  String promoDiscountPercent(Object percent);

  /// No description provided for @promoDiscountAmount.
  ///
  /// In vi, this message translates to:
  /// **'Giảm {amount}'**
  String promoDiscountAmount(Object amount);

  /// No description provided for @promoDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết ưu đãi'**
  String get promoDetailTitle;

  /// No description provided for @promoOfferExpired.
  ///
  /// In vi, this message translates to:
  /// **'Ưu đãi đã hết hạn'**
  String get promoOfferExpired;

  /// No description provided for @promoCodeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã khuyến mãi'**
  String get promoCodeLabel;

  /// No description provided for @promoDiscountLevel.
  ///
  /// In vi, this message translates to:
  /// **'Mức giảm'**
  String get promoDiscountLevel;

  /// No description provided for @promoScope.
  ///
  /// In vi, this message translates to:
  /// **'Phạm vi'**
  String get promoScope;

  /// No description provided for @promoMaxDiscount.
  ///
  /// In vi, this message translates to:
  /// **'Giảm tối đa'**
  String get promoMaxDiscount;

  /// No description provided for @promoMinOrderLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đơn tối thiểu'**
  String get promoMinOrderLabel;

  /// No description provided for @promoActive.
  ///
  /// In vi, this message translates to:
  /// **'Đang hiệu lực'**
  String get promoActive;

  /// No description provided for @promoExpiredCantUse.
  ///
  /// In vi, this message translates to:
  /// **'Ưu đãi này đã hết hạn và không thể sử dụng.'**
  String get promoExpiredCantUse;

  /// No description provided for @promoStep1Any.
  ///
  /// In vi, this message translates to:
  /// **'Vào trang Thuê tủ, Gửi hàng hoặc Gửi drone và chọn tủ'**
  String get promoStep1Any;

  /// No description provided for @promoStep1At.
  ///
  /// In vi, this message translates to:
  /// **'Vào trang Thuê tủ, Gửi hàng hoặc Gửi drone tại {locker} (đơn drone: tủ drone cất cánh)'**
  String promoStep1At(Object locker);

  /// No description provided for @promoStep2.
  ///
  /// In vi, this message translates to:
  /// **'Ở mục \"Mã giảm giá\", chạm \"Chọn mã giảm giá\" rồi chọn mã này trong danh sách'**
  String get promoStep2;

  /// No description provided for @promoStep3.
  ///
  /// In vi, this message translates to:
  /// **'Mức giảm được trừ vào tổng tiền nếu đơn đủ điều kiện (đơn tối thiểu, tủ áp dụng)'**
  String get promoStep3;

  /// No description provided for @promoLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được ưu đãi'**
  String get promoLoadFailed;

  /// No description provided for @promoAtThisLocker.
  ///
  /// In vi, this message translates to:
  /// **'Ưu đãi tại tủ này'**
  String get promoAtThisLocker;

  /// No description provided for @voucherMine.
  ///
  /// In vi, this message translates to:
  /// **'Ưu đãi của tôi'**
  String get voucherMine;

  /// No description provided for @voucherMineSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Mã giảm giá & quà tặng của bạn'**
  String get voucherMineSubtitle;

  /// No description provided for @voucherExchangeTab.
  ///
  /// In vi, this message translates to:
  /// **'Đổi điểm'**
  String get voucherExchangeTab;

  /// No description provided for @voucherLoginToSee.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần đăng nhập để xem ưu đãi đã lưu'**
  String get voucherLoginToSee;

  /// No description provided for @voucherLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải ưu đãi...'**
  String get voucherLoading;

  /// No description provided for @voucherNone.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có ưu đãi nào'**
  String get voucherNone;

  /// No description provided for @voucherExploreAndSave.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá ưu đãi và lưu mã'**
  String get voucherExploreAndSave;

  /// No description provided for @voucherGift.
  ///
  /// In vi, this message translates to:
  /// **'Quà tặng'**
  String get voucherGift;

  /// No description provided for @voucherGiftUpper.
  ///
  /// In vi, this message translates to:
  /// **'QUÀ TẶNG'**
  String get voucherGiftUpper;

  /// No description provided for @voucherDiscountUpper.
  ///
  /// In vi, this message translates to:
  /// **'GIẢM GIÁ'**
  String get voucherDiscountUpper;

  /// No description provided for @voucherUsed.
  ///
  /// In vi, this message translates to:
  /// **'Đã dùng'**
  String get voucherUsed;

  /// No description provided for @voucherUsedLong.
  ///
  /// In vi, this message translates to:
  /// **'Đã sử dụng'**
  String get voucherUsedLong;

  /// No description provided for @voucherCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép mã voucher'**
  String get voucherCopied;

  /// No description provided for @voucherCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã voucher'**
  String get voucherCode;

  /// No description provided for @voucherOffer.
  ///
  /// In vi, this message translates to:
  /// **'Ưu đãi'**
  String get voucherOffer;

  /// No description provided for @voucherCampaign.
  ///
  /// In vi, this message translates to:
  /// **'Chiến dịch'**
  String get voucherCampaign;

  /// No description provided for @voucherValidUntil.
  ///
  /// In vi, this message translates to:
  /// **'Hạn sử dụng'**
  String get voucherValidUntil;

  /// No description provided for @voucherExpiredCantUse.
  ///
  /// In vi, this message translates to:
  /// **'Voucher này đã hết hạn và không thể sử dụng.'**
  String get voucherExpiredCantUse;

  /// No description provided for @voucherAlreadyUsed.
  ///
  /// In vi, this message translates to:
  /// **'Voucher này đã được sử dụng.'**
  String get voucherAlreadyUsed;

  /// No description provided for @voucherStepCopy.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép mã voucher ở trên'**
  String get voucherStepCopy;

  /// No description provided for @voucherStepBookAny.
  ///
  /// In vi, this message translates to:
  /// **'Vào trang đặt dịch vụ (Thuê tủ / Gửi hàng / Gửi drone)'**
  String get voucherStepBookAny;

  /// No description provided for @voucherStepBookAt.
  ///
  /// In vi, this message translates to:
  /// **'Đặt dịch vụ tại {locker} (đơn drone: tủ drone cất cánh)'**
  String voucherStepBookAt(Object locker);

  /// No description provided for @voucherStepEnter.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã vào ô \"Mã giảm giá\" và nhấn Áp dụng'**
  String get voucherStepEnter;

  /// No description provided for @voucherStepDeducted.
  ///
  /// In vi, this message translates to:
  /// **'Mức giảm sẽ được trừ vào tổng tiền thanh toán'**
  String get voucherStepDeducted;

  /// No description provided for @voucherExchangeNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ đổi điểm. Vui lòng thử lại sau.'**
  String get voucherExchangeNotSupported;

  /// No description provided for @voucherExchangeLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách đổi điểm. Vui lòng thử lại.'**
  String get voucherExchangeLoadFailed;

  /// No description provided for @voucherExchangeFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đổi được voucher. Vui lòng thử lại.'**
  String get voucherExchangeFailed;

  /// No description provided for @voucherWalletNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ kho ưu đãi. Vui lòng thử lại sau.'**
  String get voucherWalletNotSupported;

  /// No description provided for @voucherMineLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được ưu đãi của bạn. Vui lòng thử lại.'**
  String get voucherMineLoadFailed;

  /// No description provided for @pointsCount.
  ///
  /// In vi, this message translates to:
  /// **'{points} điểm'**
  String pointsCount(Object points);

  /// No description provided for @voucherMaxSuffix.
  ///
  /// In vi, this message translates to:
  /// **' (tối đa {amount})'**
  String voucherMaxSuffix(Object amount);

  /// No description provided for @voucherExchangeLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải voucher đổi điểm...'**
  String get voucherExchangeLoading;

  /// No description provided for @voucherExchangeNone.
  ///
  /// In vi, this message translates to:
  /// **'Hiện chưa có voucher nào để đổi điểm'**
  String get voucherExchangeNone;

  /// No description provided for @voucherExchangeQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Đổi voucher?'**
  String get voucherExchangeQuestion;

  /// No description provided for @voucherExchangeConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Dùng {points} đổi voucher \"{reward}\". Voucher sẽ nằm trong mục Khả dụng, dùng bằng mã {code} khi đặt đơn.'**
  String voucherExchangeConfirm(Object points, Object reward, Object code);

  /// No description provided for @voucherExchanged.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi voucher {code} — xem ở mục Khả dụng'**
  String voucherExchanged(Object code);

  /// No description provided for @voucherYourPoints.
  ///
  /// In vi, this message translates to:
  /// **'Điểm của bạn'**
  String get voucherYourPoints;

  /// No description provided for @voucherPointRate.
  ///
  /// In vi, this message translates to:
  /// **'1 điểm = {amount} · đổi lấy voucher giảm giá cho đơn'**
  String voucherPointRate(Object amount);

  /// No description provided for @voucherOwned.
  ///
  /// In vi, this message translates to:
  /// **'Đã có'**
  String get voucherOwned;

  /// No description provided for @voucherMissingPoints.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu {points}'**
  String voucherMissingPoints(Object points);

  /// No description provided for @voucherOrderFrom.
  ///
  /// In vi, this message translates to:
  /// **'Đơn từ {amount}'**
  String voucherOrderFrom(Object amount);

  /// No description provided for @commonDetails.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết'**
  String get commonDetails;

  /// No description provided for @commonNotYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa'**
  String get commonNotYet;

  /// No description provided for @commonNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get commonNote;

  /// No description provided for @commonReload.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại'**
  String get commonReload;

  /// No description provided for @commonService.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ'**
  String get commonService;

  /// No description provided for @commonDiscount.
  ///
  /// In vi, this message translates to:
  /// **'Giảm giá'**
  String get commonDiscount;

  /// No description provided for @commonVoucher.
  ///
  /// In vi, this message translates to:
  /// **'Voucher'**
  String get commonVoucher;

  /// No description provided for @commonAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get commonAmount;

  /// No description provided for @commonLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ'**
  String get commonLocker;

  /// No description provided for @commonBox.
  ///
  /// In vi, this message translates to:
  /// **'Ô'**
  String get commonBox;

  /// No description provided for @commonToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get commonToday;

  /// No description provided for @commonYesterday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua'**
  String get commonYesterday;

  /// No description provided for @commonUnknownDate.
  ///
  /// In vi, this message translates to:
  /// **'Không rõ ngày'**
  String get commonUnknownDate;

  /// No description provided for @dateDayMonthYear.
  ///
  /// In vi, this message translates to:
  /// **'{day} tháng {month}, {year}'**
  String dateDayMonthYear(Object day, Object month, Object year);

  /// No description provided for @hoursValue.
  ///
  /// In vi, this message translates to:
  /// **'{hours} giờ'**
  String hoursValue(int hours);

  /// No description provided for @pricePerHour.
  ///
  /// In vi, this message translates to:
  /// **'{price}/giờ'**
  String pricePerHour(Object price);

  /// No description provided for @photosMore.
  ///
  /// In vi, this message translates to:
  /// **'+{count} ảnh'**
  String photosMore(Object count);

  /// No description provided for @boxThisLower.
  ///
  /// In vi, this message translates to:
  /// **'ô này'**
  String get boxThisLower;

  /// No description provided for @boxNumberLower.
  ///
  /// In vi, this message translates to:
  /// **'ô số {number}'**
  String boxNumberLower(Object number);

  /// No description provided for @boxThis.
  ///
  /// In vi, this message translates to:
  /// **'Ô này'**
  String get boxThis;

  /// No description provided for @ordIncomingNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ mục Hàng chờ nhận. Vui lòng thử lại sau.'**
  String get ordIncomingNotSupported;

  /// No description provided for @ordNotFoundInList.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy đơn trong danh sách của bạn.'**
  String get ordNotFoundInList;

  /// No description provided for @ordEmptyRecent.
  ///
  /// In vi, this message translates to:
  /// **'Không có đơn hàng nào trong 7 ngày gần đây.'**
  String get ordEmptyRecent;

  /// No description provided for @ordEmptyActive.
  ///
  /// In vi, this message translates to:
  /// **'Hiện không có đơn hàng nào đang trong quá trình sử dụng.'**
  String get ordEmptyActive;

  /// No description provided for @ordEmptyCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đơn hàng nào đã hoàn tất.'**
  String get ordEmptyCompleted;

  /// No description provided for @ordEmptyRental.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đơn thuê tủ nào.'**
  String get ordEmptyRental;

  /// No description provided for @ordEmptySend.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đơn gửi hàng nào.'**
  String get ordEmptySend;

  /// No description provided for @ordEmptyCanceled.
  ///
  /// In vi, this message translates to:
  /// **'Không có đơn nào đã hủy.'**
  String get ordEmptyCanceled;

  /// No description provided for @ordEmptyHint.
  ///
  /// In vi, this message translates to:
  /// **'Tạo đơn Gửi hàng hoặc Thuê tủ từ màn hình chính.'**
  String get ordEmptyHint;

  /// No description provided for @ordCancelQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ đơn?'**
  String get ordCancelQuestion;

  /// No description provided for @ordCancelBody.
  ///
  /// In vi, this message translates to:
  /// **'Đơn {code} sẽ bị huỷ, mã mở ô hết hiệu lực và ô đang giữ được nhả.'**
  String ordCancelBody(Object code);

  /// No description provided for @ordCancelPaidNote.
  ///
  /// In vi, this message translates to:
  /// **' Tiền đã thanh toán không tự hoàn — sau khi huỷ, mở lại đơn và chọn \"Yêu cầu hoàn tiền\".'**
  String get ordCancelPaidNote;

  /// No description provided for @ordKeepOrder.
  ///
  /// In vi, this message translates to:
  /// **'Giữ đơn'**
  String get ordKeepOrder;

  /// No description provided for @ordCancelOrderAlt.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ đơn'**
  String get ordCancelOrderAlt;

  /// No description provided for @ordExtendRental.
  ///
  /// In vi, this message translates to:
  /// **'Gia hạn thuê'**
  String get ordExtendRental;

  /// No description provided for @ordAddHours.
  ///
  /// In vi, this message translates to:
  /// **'Thêm {hours} giờ'**
  String ordAddHours(int hours);

  /// No description provided for @ordMaxHoursPerExtension.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa {hours} giờ mỗi lần gia hạn'**
  String ordMaxHoursPerExtension(Object hours);

  /// No description provided for @ordExtend.
  ///
  /// In vi, this message translates to:
  /// **'Gia hạn'**
  String get ordExtend;

  /// No description provided for @ordExtended.
  ///
  /// In vi, this message translates to:
  /// **'Đã gia hạn {hours} giờ'**
  String ordExtended(int hours);

  /// No description provided for @ordReportFaultyBox.
  ///
  /// In vi, this message translates to:
  /// **'Báo ô lỗi'**
  String get ordReportFaultyBox;

  /// No description provided for @ordDescribeIssueHint.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả sự cố (ô không mở, kẹt cửa...)'**
  String get ordDescribeIssueHint;

  /// No description provided for @ordOnsitePhotosOptional.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hiện trường (không bắt buộc, tối đa {max})'**
  String ordOnsitePhotosOptional(Object max);

  /// No description provided for @ordPhotosHelp.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh giúp đội bảo trì xử lý nhanh hơn.'**
  String get ordPhotosHelp;

  /// No description provided for @ordDescribeOrAttach.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng mô tả sự cố hoặc đính kèm ảnh.'**
  String get ordDescribeOrAttach;

  /// No description provided for @ordUploadingPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải ảnh...'**
  String get ordUploadingPhotos;

  /// No description provided for @ordSendReport.
  ///
  /// In vi, this message translates to:
  /// **'Gửi báo lỗi'**
  String get ordSendReport;

  /// No description provided for @ordBoxFaultDefault.
  ///
  /// In vi, this message translates to:
  /// **'Ô tủ gặp sự cố (xem ảnh đính kèm)'**
  String get ordBoxFaultDefault;

  /// No description provided for @ordReportSentFor.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi báo lỗi cho {box} — đội bảo trì sẽ xử lý'**
  String ordReportSentFor(Object box);

  /// No description provided for @ordPickupAtKiosk.
  ///
  /// In vi, this message translates to:
  /// **'Lấy đồ tại kiosk'**
  String get ordPickupAtKiosk;

  /// No description provided for @ordPickupAtKioskBody.
  ///
  /// In vi, this message translates to:
  /// **'Dùng mã này tại kiosk để mở ô, lấy đồ ra, rồi đóng cửa tủ lại trước khi xác nhận kết thúc thuê. Bạn cũng có thể bấm mở trực tiếp trên app nếu đang ở gần tủ.'**
  String get ordPickupAtKioskBody;

  /// No description provided for @ordOpenBoxOnPhone.
  ///
  /// In vi, this message translates to:
  /// **'Mở {box} trên điện thoại (GPS/QR)'**
  String ordOpenBoxOnPhone(Object box);

  /// No description provided for @ordPickedUpAndClosed.
  ///
  /// In vi, this message translates to:
  /// **'Đã lấy đồ và đóng tủ'**
  String get ordPickedUpAndClosed;

  /// No description provided for @ordRentalEnded.
  ///
  /// In vi, this message translates to:
  /// **'Đã kết thúc kỳ thuê'**
  String get ordRentalEnded;

  /// No description provided for @ordNoLockerInfo.
  ///
  /// In vi, this message translates to:
  /// **'Đơn chưa có thông tin tủ.'**
  String get ordNoLockerInfo;

  /// No description provided for @ordLockerNoLocation.
  ///
  /// In vi, this message translates to:
  /// **'Tủ chưa có vị trí để chỉ đường.'**
  String get ordLockerNoLocation;

  /// No description provided for @ordExtensionPaymentFor.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán gia hạn thời gian đơn #{id}'**
  String ordExtensionPaymentFor(Object id);

  /// No description provided for @ordPaidSuccessfully.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng của bạn đã được thanh toán thành công.'**
  String get ordPaidSuccessfully;

  /// No description provided for @ordPaymentNotCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch chưa hoàn tất hoặc đã bị hủy. Vui lòng thử lại.'**
  String get ordPaymentNotCompleted;

  /// No description provided for @ordAwaitingPaymentPull.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ xác nhận thanh toán — kéo xuống để làm mới sau ít phút.'**
  String get ordAwaitingPaymentPull;

  /// No description provided for @ordAwaitingPaymentConfirmPickup.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ xác nhận thanh toán — bấm lại \"Xác nhận lấy đồ\" sau khi đơn hiện Đã thanh toán.'**
  String get ordAwaitingPaymentConfirmPickup;

  /// No description provided for @ordConfirmPickup.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lấy đồ'**
  String get ordConfirmPickup;

  /// No description provided for @ordConfirmPickupBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn xác nhận đã nhận lại đầy đủ đồ đạc của đơn hàng này? Thao tác này sẽ đóng và hoàn tất đơn hàng.'**
  String get ordConfirmPickupBody;

  /// No description provided for @ordPickedUpComplete.
  ///
  /// In vi, this message translates to:
  /// **'Đã lấy đồ — Hoàn tất'**
  String get ordPickedUpComplete;

  /// No description provided for @ordCompletedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất đơn hàng!'**
  String get ordCompletedTitle;

  /// No description provided for @ordPaidAndPickedUp.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã thanh toán và lấy đồ thành công. Đơn hàng đã hoàn tất.'**
  String get ordPaidAndPickedUp;

  /// No description provided for @ordReceivedComplete.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận đồ — đơn hoàn tất'**
  String get ordReceivedComplete;

  /// No description provided for @ordPaidNotCompletedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã thanh toán — chưa hoàn tất đơn'**
  String get ordPaidNotCompletedTitle;

  /// No description provided for @ordPaidNotCompletedBody.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống đã ghi nhận thanh toán nhưng chưa hoàn tất được đơn: {reason}\nBạn có thể thử lại \"Xác nhận lấy đồ\" hoặc gửi khiếu nại trong chi tiết đơn.'**
  String ordPaidNotCompletedBody(Object reason);

  /// No description provided for @ordNoOvertimeFeeDue.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng không có phí quá giờ cần thanh toán'**
  String get ordNoOvertimeFeeDue;

  /// No description provided for @ordLockrLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ Lock.R'**
  String get ordLockrLocker;

  /// No description provided for @ordOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Đã quá hạn'**
  String get ordOverdue;

  /// No description provided for @ordOverdueFee.
  ///
  /// In vi, this message translates to:
  /// **'Phí quá hạn'**
  String get ordOverdueFee;

  /// No description provided for @ordAwaitingPaymentOpenBox.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ xác nhận thanh toán — mở ô sau khi đơn hiện Đã thanh toán.'**
  String get ordAwaitingPaymentOpenBox;

  /// No description provided for @ordOvertimePaidOpening.
  ///
  /// In vi, this message translates to:
  /// **'Đã thanh toán phí quá giờ — chuẩn bị mở ô'**
  String get ordOvertimePaidOpening;

  /// No description provided for @ordSendingOpenCommand.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi lệnh mở {box} tới tủ...'**
  String ordSendingOpenCommand(Object box);

  /// No description provided for @ordBoxOpened.
  ///
  /// In vi, this message translates to:
  /// **'Tủ đã mở {box} — mời bạn thao tác rồi đóng cửa.'**
  String ordBoxOpened(Object box);

  /// No description provided for @ordBoxOpenFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được {box}{detail}'**
  String ordBoxOpenFailed(Object box, Object detail);

  /// No description provided for @ordNoBoxPinInfo.
  ///
  /// In vi, this message translates to:
  /// **'Đơn chưa có thông tin ô/PIN để mở tủ.'**
  String get ordNoBoxPinInfo;

  /// No description provided for @ordOverdueRentalNotice.
  ///
  /// In vi, this message translates to:
  /// **'Đơn thuê đã quá hạn. Đã ghi nhận xử lý phí quá giờ — mời bạn mở ô lấy đồ và đóng tủ để hoàn tất.'**
  String get ordOverdueRentalNotice;

  /// No description provided for @ordChangePinQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mã PIN?'**
  String get ordChangePinQuestion;

  /// No description provided for @ordChangePinReceiver.
  ///
  /// In vi, this message translates to:
  /// **'Mã PIN hiện tại sẽ hết hiệu lực. Mã mới chỉ gửi tới email người nhận — bạn không xem được mã này.'**
  String get ordChangePinReceiver;

  /// No description provided for @ordChangePinNow.
  ///
  /// In vi, this message translates to:
  /// **'Mã PIN hiện tại sẽ hết hiệu lực ngay và được thay bằng mã mới.'**
  String get ordChangePinNow;

  /// No description provided for @ordChangeCode.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mã'**
  String get ordChangeCode;

  /// No description provided for @ordPinChangedSeeDetail.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi mã PIN — xem mã mới trong chi tiết đơn.'**
  String get ordPinChangedSeeDetail;

  /// No description provided for @ordPinChangedSentToReceiver.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi mã — mã mới đã gửi tới email người nhận.'**
  String get ordPinChangedSentToReceiver;

  /// No description provided for @ordPinChangedNew.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi mã PIN mới: {pin}'**
  String ordPinChangedNew(Object pin);

  /// No description provided for @ordPinChangeNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ đổi mã PIN.'**
  String get ordPinChangeNotSupported;

  /// No description provided for @ordReceiverEmailSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu email người nhận {email}. Lock.R báo người nhận khi đơn được thanh toán.'**
  String ordReceiverEmailSaved(Object email);

  /// No description provided for @ordPickupCodeSentTo.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi mã mở tủ tới {email}.'**
  String ordPickupCodeSentTo(Object email);

  /// No description provided for @ordOrderInfoResentTo.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi lại thông tin đơn tới {email}.'**
  String ordOrderInfoResentTo(Object email);

  /// No description provided for @ordEmailCodeNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ gửi mã qua email.'**
  String get ordEmailCodeNotSupported;

  /// No description provided for @ordNewOrderCreated.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo đơn mới — xem trong danh sách'**
  String get ordNewOrderCreated;

  /// No description provided for @ordDropoffConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận bỏ đồ'**
  String get ordDropoffConfirmed;

  /// No description provided for @ordConfirmPickedUpQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã lấy đồ?'**
  String get ordConfirmPickedUpQuestion;

  /// No description provided for @ordConfirmPickedUpBody.
  ///
  /// In vi, this message translates to:
  /// **'Đơn sẽ hoàn tất và ô tủ được giải phóng. Chỉ xác nhận khi bạn đã lấy đồ ra khỏi ô.'**
  String get ordConfirmPickedUpBody;

  /// No description provided for @ordPickedUp.
  ///
  /// In vi, this message translates to:
  /// **'Đã lấy đồ'**
  String get ordPickedUp;

  /// No description provided for @ordBoxHasTicket.
  ///
  /// In vi, this message translates to:
  /// **'Ô này đã có phiếu RPT-{id} đang được KTV xử lý.'**
  String ordBoxHasTicket(Object id);

  /// No description provided for @ordCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy đơn'**
  String get ordCancelled;

  /// No description provided for @ordMyOrdersSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý các đơn hàng của bạn'**
  String get ordMyOrdersSubtitle;

  /// No description provided for @ordTabRecent.
  ///
  /// In vi, this message translates to:
  /// **'Gần đây'**
  String get ordTabRecent;

  /// No description provided for @ordTabInUse.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng'**
  String get ordTabInUse;

  /// No description provided for @ordTabCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành'**
  String get ordTabCompleted;

  /// No description provided for @ordTabCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy'**
  String get ordTabCancelled;

  /// No description provided for @ordTabAwaitingPickup.
  ///
  /// In vi, this message translates to:
  /// **'Chờ lấy'**
  String get ordTabAwaitingPickup;

  /// No description provided for @ordListLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải danh sách đơn...'**
  String get ordListLoading;

  /// No description provided for @ordNoOrdersYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đơn nào'**
  String get ordNoOrdersYet;

  /// No description provided for @ordNoMatchingOrders.
  ///
  /// In vi, this message translates to:
  /// **'Không có đơn phù hợp'**
  String get ordNoMatchingOrders;

  /// No description provided for @ordIncomingLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải hàng chờ nhận...'**
  String get ordIncomingLoading;

  /// No description provided for @ordNoIncoming.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hàng chờ nhận'**
  String get ordNoIncoming;

  /// No description provided for @ordNoIncomingHint.
  ///
  /// In vi, this message translates to:
  /// **'Khi có người gửi hàng tới số điện thoại của bạn, đơn sẽ hiện ở đây.'**
  String get ordNoIncomingHint;

  /// No description provided for @ordNoIncomingMatch.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy đơn hàng chờ nhận nào theo bộ lọc đã chọn.'**
  String get ordNoIncomingMatch;

  /// No description provided for @ordMyOrders.
  ///
  /// In vi, this message translates to:
  /// **'Đơn của tôi'**
  String get ordMyOrders;

  /// No description provided for @ordIncoming.
  ///
  /// In vi, this message translates to:
  /// **'Hàng chờ nhận'**
  String get ordIncoming;

  /// No description provided for @ordPickupDeadlineValue.
  ///
  /// In vi, this message translates to:
  /// **'Hạn lấy: {time}'**
  String ordPickupDeadlineValue(Object time);

  /// No description provided for @ordLockerNameUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tra được tên tủ'**
  String get ordLockerNameUnknown;

  /// No description provided for @ordPayAndPickup.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán & lấy đồ'**
  String get ordPayAndPickup;

  /// No description provided for @ordAwaitingTechnician.
  ///
  /// In vi, this message translates to:
  /// **'Chờ KTV xử lý'**
  String get ordAwaitingTechnician;

  /// No description provided for @ordReview.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại'**
  String get ordReview;

  /// No description provided for @ordDropIntoLocker.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ đồ vào tủ'**
  String get ordDropIntoLocker;

  /// No description provided for @ordPickupNow.
  ///
  /// In vi, this message translates to:
  /// **'Lấy đồ ngay'**
  String get ordPickupNow;

  /// No description provided for @ordOvertimePausedNoTime.
  ///
  /// In vi, this message translates to:
  /// **'Phí quá giờ tạm dừng — chờ KTV xử lý ô, chưa cần thanh toán'**
  String get ordOvertimePausedNoTime;

  /// No description provided for @ordOvertimePausedSince.
  ///
  /// In vi, this message translates to:
  /// **'Phí quá giờ tạm dừng từ {time} — chưa cần thanh toán'**
  String ordOvertimePausedSince(Object time);

  /// No description provided for @ordStorageExpiredTapPay.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn {hours} — đồ chuyển về quầy, xem Nhận đồ tại quầy'**
  String ordStorageExpiredTapPay(Object hours);

  /// No description provided for @ordOverdueMayCharge.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã quá hạn — có thể phát sinh phí'**
  String get ordOverdueMayCharge;

  /// No description provided for @ordRelocatedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã điều chuyển sang Ô số {box} an toàn'**
  String ordRelocatedTitle(Object box);

  /// No description provided for @ordRelocatedSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'KTV đã chuyển đồ từ ô cũ (#{oldBox}) sang ô mới do sự cố. Mã PIN mới đã sẵn sàng.'**
  String ordRelocatedSubtitle(Object oldBox);

  /// No description provided for @ordCheckedNoIssueTitle.
  ///
  /// In vi, this message translates to:
  /// **'KTV đã kiểm tra: {box} không có sự cố'**
  String ordCheckedNoIssueTitle(Object box);

  /// No description provided for @ordCheckedNoIssueSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Ô hoạt động bình thường, bạn lấy đồ bằng mã PIN như thường lệ. Xem phản hồi của KTV trong phiếu.'**
  String get ordCheckedNoIssueSubtitle;

  /// No description provided for @ordResolvedTitle.
  ///
  /// In vi, this message translates to:
  /// **'{box} đã được KTV kiểm tra & xử lý xong'**
  String ordResolvedTitle(Object box);

  /// No description provided for @ordResolvedSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài sản trong ô được bảo vệ an toàn.'**
  String get ordResolvedSubtitle;

  /// No description provided for @ordReportedTitle.
  ///
  /// In vi, this message translates to:
  /// **'{box} đã được báo sự cố'**
  String ordReportedTitle(Object box);

  /// No description provided for @ordReportedCancelHint.
  ///
  /// In vi, this message translates to:
  /// **'Hãy hủy đơn này và đặt ô khác (hoặc liên hệ KTV).'**
  String get ordReportedCancelHint;

  /// No description provided for @ordReportedBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Đồ của bạn vẫn được giữ an toàn trong ô. KTV đang xử lý — phí quá giờ tạm dừng, bạn chưa cần thanh toán.'**
  String get ordReportedBlocked;

  /// No description provided for @ordReportedCanOpen.
  ///
  /// In vi, this message translates to:
  /// **'KTV sẽ tới kiểm tra ô. Bạn vẫn mở ô bằng mã PIN để lấy đồ được — phí quá giờ tạm dừng từ lúc báo.'**
  String get ordReportedCanOpen;

  /// No description provided for @ordReasonValue.
  ///
  /// In vi, this message translates to:
  /// **'Lý do: {reason}'**
  String ordReasonValue(Object reason);

  /// No description provided for @ordViewRelocation.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết điều chuyển & ảnh KTV'**
  String get ordViewRelocation;

  /// No description provided for @ordViewRecord.
  ///
  /// In vi, this message translates to:
  /// **'Xem biên bản & ảnh minh chứng'**
  String get ordViewRecord;

  /// No description provided for @ordPayOvertimeFee.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán phí quá giờ'**
  String get ordPayOvertimeFee;

  /// No description provided for @ordOriginalDeadline.
  ///
  /// In vi, this message translates to:
  /// **'Hạn trả ban đầu'**
  String get ordOriginalDeadline;

  /// No description provided for @ordOverdueDuration.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian quá hạn'**
  String get ordOverdueDuration;

  /// No description provided for @ordOvertimeRate.
  ///
  /// In vi, this message translates to:
  /// **'Đơn giá quá giờ'**
  String get ordOvertimeRate;

  /// No description provided for @ordCapRule.
  ///
  /// In vi, this message translates to:
  /// **'Quy định mức trần'**
  String get ordCapRule;

  /// No description provided for @ordCapMax.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa {amount}'**
  String ordCapMax(Object amount);

  /// No description provided for @ordCapPercent.
  ///
  /// In vi, this message translates to:
  /// **'{percent}% đơn'**
  String ordCapPercent(Object percent);

  /// No description provided for @ordOvertimeFee.
  ///
  /// In vi, this message translates to:
  /// **'Phí quá giờ'**
  String get ordOvertimeFee;

  /// No description provided for @ordAmountDue.
  ///
  /// In vi, this message translates to:
  /// **'Cần thanh toán:'**
  String get ordAmountDue;

  /// No description provided for @ordPayAmount.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán {amount}'**
  String ordPayAmount(Object amount);

  /// No description provided for @ordOpenBoxPickup.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô lấy đồ'**
  String get ordOpenBoxPickup;

  /// No description provided for @ordBoxReleased.
  ///
  /// In vi, this message translates to:
  /// **'Đã giải phóng ô'**
  String get ordBoxReleased;

  /// No description provided for @ordBoxNotAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gán ô'**
  String get ordBoxNotAssigned;

  /// No description provided for @ordPinCancelledSecurity.
  ///
  /// In vi, this message translates to:
  /// **'•••••• (Đã hủy để bảo mật)'**
  String get ordPinCancelledSecurity;

  /// No description provided for @ordTechInCharge.
  ///
  /// In vi, this message translates to:
  /// **'KTV phụ trách'**
  String get ordTechInCharge;

  /// No description provided for @ordRelocationRecordUpper.
  ///
  /// In vi, this message translates to:
  /// **'HỒ SƠ ĐIỀU CHUYỂN Ô AN TOÀN'**
  String get ordRelocationRecordUpper;

  /// No description provided for @ordRelocationRecordSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hàng đã được chuyển sang ô mới do ô cũ gặp sự cố kỹ thuật'**
  String get ordRelocationRecordSubtitle;

  /// No description provided for @ordOriginalBoxUpper.
  ///
  /// In vi, this message translates to:
  /// **'Ô BAN ĐẦU'**
  String get ordOriginalBoxUpper;

  /// No description provided for @ordBoxNumberHash.
  ///
  /// In vi, this message translates to:
  /// **'Ô số #{number}'**
  String ordBoxNumberHash(Object number);

  /// No description provided for @ordTechnicalIssue.
  ///
  /// In vi, this message translates to:
  /// **'Gặp sự cố kỹ thuật'**
  String get ordTechnicalIssue;

  /// No description provided for @ordNewBoxUpper.
  ///
  /// In vi, this message translates to:
  /// **'Ô TIẾP NHẬN MỚI'**
  String get ordNewBoxUpper;

  /// No description provided for @ordHoldingSafely.
  ///
  /// In vi, this message translates to:
  /// **'Đang chứa hàng an toàn'**
  String get ordHoldingSafely;

  /// No description provided for @ordOldBoxCheckedAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian mở ô cũ kiểm tra'**
  String get ordOldBoxCheckedAt;

  /// No description provided for @ordMovedAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian chuyển qua ô mới'**
  String get ordMovedAt;

  /// No description provided for @ordOriginalBoxPin.
  ///
  /// In vi, this message translates to:
  /// **'Mã PIN ô ban đầu'**
  String get ordOriginalBoxPin;

  /// No description provided for @ordPinDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Đã vô hiệu hoá (Mã cũ hết hạn)'**
  String get ordPinDisabled;

  /// No description provided for @ordNewBoxPin.
  ///
  /// In vi, this message translates to:
  /// **'Mã PIN mở ô mới (#{box})'**
  String ordNewBoxPin(Object box);

  /// No description provided for @ordPinActive.
  ///
  /// In vi, this message translates to:
  /// **'{pin} (Đang kích hoạt)'**
  String ordPinActive(Object pin);

  /// No description provided for @ordTechPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh KTV chụp quá trình kiểm tra & chuyển ô ({count} ảnh):'**
  String ordTechPhotos(Object count);

  /// No description provided for @ordViewFullRecord.
  ///
  /// In vi, this message translates to:
  /// **'Xem toàn bộ biên bản sự cố KTV & nhật ký ➔'**
  String get ordViewFullRecord;

  /// No description provided for @ordOrderDetailHash.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết đơn #{id}'**
  String ordOrderDetailHash(Object id);

  /// No description provided for @ordServiceHash.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ #{id}'**
  String ordServiceHash(Object id);

  /// No description provided for @ordReviewDroneJourney.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại hành trình drone'**
  String get ordReviewDroneJourney;

  /// No description provided for @ordTrackDrone.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi giao drone'**
  String get ordTrackDrone;

  /// No description provided for @ordPayAndCompletePickup.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán ({amount}) & Lấy đồ hoàn tất'**
  String ordPayAndCompletePickup(Object amount);

  /// No description provided for @ordOpenBoxToPickup.
  ///
  /// In vi, this message translates to:
  /// **'Mở {box} để lấy đồ'**
  String ordOpenBoxToPickup(Object box);

  /// No description provided for @ordReorder.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại đơn'**
  String get ordReorder;

  /// No description provided for @ordOpenBoxToDrop.
  ///
  /// In vi, this message translates to:
  /// **'Mở {box} để bỏ đồ'**
  String ordOpenBoxToDrop(Object box);

  /// No description provided for @ordIDroppedOff.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đã bỏ đồ vào ô'**
  String get ordIDroppedOff;

  /// No description provided for @ordPayOvertimeAndOpen.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán phí quá giờ ({amount}) & Mở ô'**
  String ordPayOvertimeAndOpen(Object amount);

  /// No description provided for @ordIPickedUpComplete.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đã lấy đồ — hoàn tất'**
  String get ordIPickedUpComplete;

  /// No description provided for @ordOpenBoxToReturn.
  ///
  /// In vi, this message translates to:
  /// **'Mở {box} để trả tủ & lấy đồ'**
  String ordOpenBoxToReturn(Object box);

  /// No description provided for @ordEndRentalPickup.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc thuê & lấy đồ'**
  String get ordEndRentalPickup;

  /// No description provided for @ordChangePin.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mã PIN'**
  String get ordChangePin;

  /// No description provided for @ordAddReceiverEmail.
  ///
  /// In vi, this message translates to:
  /// **'Thêm email người nhận'**
  String get ordAddReceiverEmail;

  /// No description provided for @ordChangeReceiverEmail.
  ///
  /// In vi, this message translates to:
  /// **'Đổi email người nhận'**
  String get ordChangeReceiverEmail;

  /// No description provided for @ordResendToReceiver.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại thông tin cho người nhận'**
  String get ordResendToReceiver;

  /// No description provided for @ordCancelOrder.
  ///
  /// In vi, this message translates to:
  /// **'Hủy đơn'**
  String get ordCancelOrder;

  /// No description provided for @ordDirectionsToLocker.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đường tới tủ'**
  String get ordDirectionsToLocker;

  /// No description provided for @ordRequestRefund.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu hoàn tiền'**
  String get ordRequestRefund;

  /// No description provided for @ordStorageExpiredPay.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã quá hạn lưu tủ {hours} nên không lấy tại tủ được nữa. Đồ được kỹ thuật viên mang về quầy; mở Nhận đồ tại quầy để xem tình trạng, bản đồ và thanh toán số tiền còn thiếu.'**
  String ordStorageExpiredPay(Object hours);

  /// No description provided for @ordStorageExpiredCheck.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã quá hạn lưu tủ {hours} nên không lấy tại tủ được nữa. Đồ được kỹ thuật viên mang về quầy; mở Nhận đồ tại quầy để xem tình trạng và bản đồ, chờ thông báo đồ đã tới quầy rồi tới nhận.'**
  String ordStorageExpiredCheck(Object hours);

  /// No description provided for @ordOverduePaidOpen.
  ///
  /// In vi, this message translates to:
  /// **'Đơn quá hạn đã thanh toán phí quá giờ. Mời bạn mở ô để lấy đồ và hoàn tất trả tủ.'**
  String get ordOverduePaidOpen;

  /// No description provided for @ordOverdueNeedPay.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã quá hạn lấy — cần thanh toán phí quá giờ để mở tủ. {policy}'**
  String ordOverdueNeedPay(Object policy);

  /// No description provided for @ordOverdueHandedOver.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã quá hạn lấy nhưng người nhận chưa lấy hàng. Phí quá hạn đang được tính: người nhận trả phí trong app để mở ô, hoặc bạn bấm Trả phí quá hạn thay người nhận.'**
  String get ordOverdueHandedOver;

  /// No description provided for @ordUnpaidHold.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng chưa thanh toán. Vui lòng thanh toán trong vòng {minutes} phút để giữ chỗ tủ, hoặc bấm \"Hủy đơn\" bên dưới để giải phóng ô tủ ngay.'**
  String ordUnpaidHold(Object minutes);

  /// No description provided for @ordPlace.
  ///
  /// In vi, this message translates to:
  /// **'Địa điểm'**
  String get ordPlace;

  /// No description provided for @ordNewBox.
  ///
  /// In vi, this message translates to:
  /// **'Ô mới tiếp nhận'**
  String get ordNewBox;

  /// No description provided for @ordNewBoxValue.
  ///
  /// In vi, this message translates to:
  /// **'Ô số {box} (Đang an toàn)'**
  String ordNewBoxValue(Object box);

  /// No description provided for @ordOriginalBox.
  ///
  /// In vi, this message translates to:
  /// **'Ô ban đầu'**
  String get ordOriginalBox;

  /// No description provided for @ordOriginalBoxValue.
  ///
  /// In vi, this message translates to:
  /// **'Ô số {box} (Gặp sự cố)'**
  String ordOriginalBoxValue(Object box);

  /// No description provided for @ordOldBoxOpenedAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian mở ô cũ'**
  String get ordOldBoxOpenedAt;

  /// No description provided for @ordBoxMovedAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian chuyển ô'**
  String get ordBoxMovedAt;

  /// No description provided for @ordOriginalPin.
  ///
  /// In vi, this message translates to:
  /// **'Mã PIN ban đầu'**
  String get ordOriginalPin;

  /// No description provided for @ordOrderDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày đặt'**
  String get ordOrderDate;

  /// No description provided for @ordRentalDuration.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian thuê'**
  String get ordRentalDuration;

  /// No description provided for @ordInitialDuration.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian ban đầu'**
  String get ordInitialDuration;

  /// No description provided for @ordExtendedDuration.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian gia hạn thêm'**
  String get ordExtendedDuration;

  /// No description provided for @ordTotalRentalDuration.
  ///
  /// In vi, this message translates to:
  /// **'Tổng thời gian thuê'**
  String get ordTotalRentalDuration;

  /// No description provided for @ordTotalStorageDuration.
  ///
  /// In vi, this message translates to:
  /// **'Tổng thời gian giữ hàng'**
  String get ordTotalStorageDuration;

  /// No description provided for @ordOriginalDeadlineShort.
  ///
  /// In vi, this message translates to:
  /// **'Hạn ban đầu'**
  String get ordOriginalDeadlineShort;

  /// No description provided for @ordCapRuleShort.
  ///
  /// In vi, this message translates to:
  /// **'Quy định trần'**
  String get ordCapRuleShort;

  /// No description provided for @ordOvertimeFeeEstimate.
  ///
  /// In vi, this message translates to:
  /// **'Phí quá giờ tạm tính'**
  String get ordOvertimeFeeEstimate;

  /// No description provided for @ordPenaltyStatus.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái phạt'**
  String get ordPenaltyStatus;

  /// No description provided for @ordDueToOpen.
  ///
  /// In vi, this message translates to:
  /// **'Cần nộp để mở ô'**
  String get ordDueToOpen;

  /// No description provided for @ordRecipient.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận'**
  String get ordRecipient;

  /// No description provided for @ordRecipientEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email người nhận'**
  String get ordRecipientEmail;

  /// No description provided for @ordDelegatedAt.
  ///
  /// In vi, this message translates to:
  /// **'Ủy quyền lúc'**
  String get ordDelegatedAt;

  /// No description provided for @ordExpectedPickup.
  ///
  /// In vi, this message translates to:
  /// **'Dự kiến người nhận lấy'**
  String get ordExpectedPickup;

  /// No description provided for @ordDeliveryAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ giao'**
  String get ordDeliveryAddress;

  /// No description provided for @ordFromLocker.
  ///
  /// In vi, this message translates to:
  /// **'Gửi từ tủ'**
  String get ordFromLocker;

  /// No description provided for @ordFlightDistance.
  ///
  /// In vi, this message translates to:
  /// **'Quãng đường bay'**
  String get ordFlightDistance;

  /// No description provided for @ordBasePrice.
  ///
  /// In vi, this message translates to:
  /// **'Giá gốc'**
  String get ordBasePrice;

  /// No description provided for @ordExtraFees.
  ///
  /// In vi, this message translates to:
  /// **'Phí phát sinh'**
  String get ordExtraFees;

  /// No description provided for @ordPointsUsed.
  ///
  /// In vi, this message translates to:
  /// **'Điểm đã dùng'**
  String get ordPointsUsed;

  /// No description provided for @ordTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng tiền'**
  String get ordTotal;

  /// No description provided for @ordRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Còn phải trả'**
  String get ordRemaining;

  /// No description provided for @ordPaidAt.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán lúc'**
  String get ordPaidAt;

  /// No description provided for @ordParcel.
  ///
  /// In vi, this message translates to:
  /// **'Kiện hàng'**
  String get ordParcel;

  /// No description provided for @ordDeliveryIncident.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố giao hàng'**
  String get ordDeliveryIncident;

  /// No description provided for @ordPaused.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạm dừng'**
  String get ordPaused;

  /// No description provided for @ordPausedAt.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng lúc'**
  String get ordPausedAt;

  /// No description provided for @ordDeliveryIncomplete.
  ///
  /// In vi, this message translates to:
  /// **'Giao không hoàn tất'**
  String get ordDeliveryIncomplete;

  /// No description provided for @ordRecordedAt.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận lúc'**
  String get ordRecordedAt;

  /// No description provided for @ordParcelReturned.
  ///
  /// In vi, this message translates to:
  /// **'Đã trả kiện cho bạn'**
  String get ordParcelReturned;

  /// No description provided for @ordNewBoxPinUpper.
  ///
  /// In vi, this message translates to:
  /// **'Mã PIN mở Ô MỚI (#{box}):'**
  String ordNewBoxPinUpper(Object box);

  /// No description provided for @ordOldPinDisabledNote.
  ///
  /// In vi, this message translates to:
  /// **'🔒 Mã PIN ô cũ đã bị vô hiệu hoá. Chỉ sử dụng mã trên để mở ô mới an toàn.'**
  String get ordOldPinDisabledNote;

  /// No description provided for @ordPickupCodeForTech.
  ///
  /// In vi, this message translates to:
  /// **'Mã lấy hàng — đọc cho kỹ thuật viên khi tới lấy'**
  String get ordPickupCodeForTech;

  /// No description provided for @ordTimeline.
  ///
  /// In vi, this message translates to:
  /// **'Mốc thời gian'**
  String get ordTimeline;

  /// No description provided for @payMethodWallet.
  ///
  /// In vi, this message translates to:
  /// **'Ví Lock.R'**
  String get payMethodWallet;

  /// No description provided for @payMethodSepay.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển khoản (SePay)'**
  String get payMethodSepay;

  /// No description provided for @payMethodCash.
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt'**
  String get payMethodCash;

  /// No description provided for @ordPaymentMethod.
  ///
  /// In vi, this message translates to:
  /// **'Hình thức thanh toán'**
  String get ordPaymentMethod;

  /// No description provided for @ordTransactionId.
  ///
  /// In vi, this message translates to:
  /// **'Mã giao dịch'**
  String get ordTransactionId;

  /// No description provided for @ordPaymentTime.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian thanh toán'**
  String get ordPaymentTime;

  /// No description provided for @ordTransferred.
  ///
  /// In vi, this message translates to:
  /// **'Đã chuyển tiền'**
  String get ordTransferred;

  /// No description provided for @ordRejected.
  ///
  /// In vi, this message translates to:
  /// **'Bị từ chối'**
  String get ordRejected;

  /// No description provided for @ordAwaitingTransfer.
  ///
  /// In vi, this message translates to:
  /// **'Chờ chuyển khoản'**
  String get ordAwaitingTransfer;

  /// No description provided for @ordRefundHash.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tiền #{id}'**
  String ordRefundHash(Object id);

  /// No description provided for @ordRefundAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền hoàn'**
  String get ordRefundAmount;

  /// No description provided for @ordReceivingAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản nhận'**
  String get ordReceivingAccount;

  /// No description provided for @ordCompletedAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian hoàn tất'**
  String get ordCompletedAt;

  /// No description provided for @ordRequestedAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian yêu cầu'**
  String get ordRequestedAt;

  /// No description provided for @ordSeeRefunds.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết ở mục Hoàn tiền'**
  String get ordSeeRefunds;

  /// No description provided for @ordExtensionPayment.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán gia hạn thời gian'**
  String get ordExtensionPayment;

  /// No description provided for @ordAttemptN.
  ///
  /// In vi, this message translates to:
  /// **'Lần {n}'**
  String ordAttemptN(Object n);

  /// No description provided for @ordInterventionRecord.
  ///
  /// In vi, this message translates to:
  /// **'Biên bản can thiệp & bảo vệ tài sản:'**
  String get ordInterventionRecord;

  /// No description provided for @ordBoxIncidentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố ô tủ - Đơn hàng #{code}'**
  String ordBoxIncidentTitle(Object code);

  /// No description provided for @ordViewTechEvidence.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết & ảnh minh chứng KTV'**
  String get ordViewTechEvidence;

  /// No description provided for @ordInfoRelocated.
  ///
  /// In vi, this message translates to:
  /// **'ℹ️ Hàng của bạn đã được chuyển sang ô mới. Vui lòng kiểm tra mã mở ô mới trong app.'**
  String get ordInfoRelocated;

  /// No description provided for @ordInfoSealedHub.
  ///
  /// In vi, this message translates to:
  /// **'ℹ️ Hàng được niêm phong an toàn và đưa về Hub. Nhân viên sẽ liên hệ bạn để thu xếp lại.'**
  String get ordInfoSealedHub;

  /// No description provided for @ordInfoHandedOver.
  ///
  /// In vi, this message translates to:
  /// **'ℹ️ Hàng đã được bàn giao trực tiếp. Nếu có thắc mắc vui lòng liên hệ bộ phận CSKH.'**
  String get ordInfoHandedOver;

  /// No description provided for @ordEmailWithCode.
  ///
  /// In vi, this message translates to:
  /// **'Lock.R gửi lại mã mở tủ, nơi lấy và hạn lấy hàng tới email này. Sửa email nếu người nhận chưa nhận được thư.'**
  String get ordEmailWithCode;

  /// No description provided for @ordEmailOrderInfo.
  ///
  /// In vi, this message translates to:
  /// **'Hàng chưa vào tủ: Lock.R gửi lại thư báo có đơn sắp tới (chưa kèm mã). Mã mở tủ được gửi khi bạn bỏ hàng vào ô.'**
  String get ordEmailOrderInfo;

  /// No description provided for @ordEmailSaveOnly.
  ///
  /// In vi, this message translates to:
  /// **'Đơn chưa thanh toán. Lock.R báo người nhận qua email này khi đơn được thanh toán, và gửi mã mở tủ khi bạn bỏ hàng vào ô.'**
  String get ordEmailSaveOnly;

  /// No description provided for @ordEnterRecipientEmail.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email người nhận'**
  String get ordEnterRecipientEmail;

  /// No description provided for @ordSaveEmail.
  ///
  /// In vi, this message translates to:
  /// **'Lưu email'**
  String get ordSaveEmail;

  /// No description provided for @ordSendEmail.
  ///
  /// In vi, this message translates to:
  /// **'Gửi email'**
  String get ordSendEmail;

  /// No description provided for @commonCopy.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép'**
  String get commonCopy;

  /// No description provided for @commonCopyTapHint.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để sao chép'**
  String get commonCopyTapHint;

  /// No description provided for @commonRemove.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ'**
  String get commonRemove;

  /// No description provided for @commonFullNameShort.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên'**
  String get commonFullNameShort;

  /// No description provided for @commonSubtotal.
  ///
  /// In vi, this message translates to:
  /// **'Tạm tính'**
  String get commonSubtotal;

  /// No description provided for @commonDiscountCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã giảm giá'**
  String get commonDiscountCode;

  /// No description provided for @commonRewardPoints.
  ///
  /// In vi, this message translates to:
  /// **'Điểm thưởng'**
  String get commonRewardPoints;

  /// No description provided for @commonChooseLocker.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tủ'**
  String get commonChooseLocker;

  /// No description provided for @commonBoxType.
  ///
  /// In vi, this message translates to:
  /// **'Loại ô'**
  String get commonBoxType;

  /// No description provided for @commonSelectedLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ đã chọn'**
  String get commonSelectedLocker;

  /// No description provided for @commonNoFreeBoxes.
  ///
  /// In vi, this message translates to:
  /// **'Hết ô'**
  String get commonNoFreeBoxes;

  /// No description provided for @commonFreeBoxes.
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} ô trống'**
  String commonFreeBoxes(Object count);

  /// No description provided for @commonStayToPay.
  ///
  /// In vi, this message translates to:
  /// **'Ở lại thanh toán'**
  String get commonStayToPay;

  /// No description provided for @commonCancelAndExit.
  ///
  /// In vi, this message translates to:
  /// **'Hủy đơn & Thoát'**
  String get commonCancelAndExit;

  /// No description provided for @commonPaymentEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'LOCK.R • THANH TOÁN'**
  String get commonPaymentEyebrow;

  /// No description provided for @commonOrderCode.
  ///
  /// In vi, this message translates to:
  /// **'Đơn {code}'**
  String commonOrderCode(Object code);

  /// No description provided for @commonScanQrPayHold.
  ///
  /// In vi, this message translates to:
  /// **'Quét mã QR trên và chuyển khoản trong {minutes} phút để giữ ô — mã bỏ hàng sẽ tự hiện sau khi thanh toán.'**
  String commonScanQrPayHold(Object minutes);

  /// No description provided for @commonScanQrPayHoldRent.
  ///
  /// In vi, this message translates to:
  /// **'Quét mã QR trên và chuyển khoản trong {minutes} phút để giữ ô — mã mở ô sẽ tự hiện sau khi thanh toán.'**
  String commonScanQrPayHoldRent(Object minutes);

  /// No description provided for @commonPaySuccessPinReady.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán thành công! Mã PIN mở ô tủ đã sẵn sàng.'**
  String get commonPaySuccessPinReady;

  /// No description provided for @daysValue.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày'**
  String daysValue(int days);

  /// No description provided for @pricePerDay.
  ///
  /// In vi, this message translates to:
  /// **'{price}/ngày'**
  String pricePerDay(Object price);

  /// No description provided for @sizeSmallShort.
  ///
  /// In vi, this message translates to:
  /// **'Nhỏ'**
  String get sizeSmallShort;

  /// No description provided for @sizeMediumShort.
  ///
  /// In vi, this message translates to:
  /// **'Vừa'**
  String get sizeMediumShort;

  /// No description provided for @sizeLargeShort.
  ///
  /// In vi, this message translates to:
  /// **'Lớn'**
  String get sizeLargeShort;

  /// No description provided for @boxOfOrder.
  ///
  /// In vi, this message translates to:
  /// **'ô của đơn'**
  String get boxOfOrder;

  /// No description provided for @sendBoxOpened.
  ///
  /// In vi, this message translates to:
  /// **'Ô đã mở — đặt hàng vào, đóng cửa rồi bấm xác nhận.'**
  String get sendBoxOpened;

  /// No description provided for @sendBoxOpenFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được ô'**
  String get sendBoxOpenFailed;

  /// No description provided for @sendDroppedShare.
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ hàng. Gửi mã lấy hàng cho người nhận bằng nút Chia sẻ bên dưới.'**
  String get sendDroppedShare;

  /// No description provided for @sendEnterRecipientEmail.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email người nhận để Lock.R gửi mã mở tủ'**
  String get sendEnterRecipientEmail;

  /// No description provided for @sendEnterRecipientPhone.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số điện thoại người nhận'**
  String get sendEnterRecipientPhone;

  /// No description provided for @sendPhone10Digits.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại gồm 10 số, bắt đầu bằng 0'**
  String get sendPhone10Digits;

  /// No description provided for @sendCancelCreateQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Hủy tạo đơn hàng?'**
  String get sendCancelCreateQuestion;

  /// No description provided for @sendCancelCreateBody.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng chưa được thanh toán. Nếu bạn thoát bây giờ hoặc không hoàn tất thanh toán trong vòng {minutes} phút, đơn hàng sẽ bị hủy và ô tủ sẽ được giải phóng.'**
  String sendCancelCreateBody(Object minutes);

  /// No description provided for @sendCancelledReleased.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy đơn hàng và giải phóng ô tủ.'**
  String get sendCancelledReleased;

  /// No description provided for @sendTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi hàng qua tủ'**
  String get sendTitle;

  /// No description provided for @sendSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đồ nhanh chóng & tiện lợi'**
  String get sendSubtitle;

  /// No description provided for @sendCreateAndGetPin.
  ///
  /// In vi, this message translates to:
  /// **'Tạo đơn gửi hàng'**
  String get sendCreateAndGetPin;

  /// No description provided for @sendLoadingLockers.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải danh sách tủ...'**
  String get sendLoadingLockers;

  /// No description provided for @sendIntro.
  ///
  /// In vi, this message translates to:
  /// **'Gửi hàng qua tủ 2 bước: (1) Bạn mở ô 1 lần để bỏ hàng rồi xác nhận → (2) Hệ thống cấp OTP mới gửi người nhận qua email/app; sau đó bạn chỉ xem được chi tiết đơn.'**
  String get sendIntro;

  /// No description provided for @sendCellTypesNote.
  ///
  /// In vi, this message translates to:
  /// **'Gửi hàng dùng ô thường hoặc ô vali (XL). Ô vali có phí gửi riêng, đắt hơn ô thường; giữ quá số giờ đã gồm thì giờ thêm tính theo giá thuê của loại ô (ô vali theo giá ô vali). Hãy chắc kiện hàng vừa ô trước khi tạo đơn.'**
  String get sendCellTypesNote;

  /// No description provided for @sendXlFeeAndRate.
  ///
  /// In vi, this message translates to:
  /// **'Phí gửi {fee} · giờ thêm {price}/giờ'**
  String sendXlFeeAndRate(String fee, String price);

  /// No description provided for @sendRecipientPhoneHint.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại người nhận'**
  String get sendRecipientPhoneHint;

  /// No description provided for @sendRecipientNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Tên người nhận (tùy chọn)'**
  String get sendRecipientNameHint;

  /// No description provided for @sendRecipientEmailHint.
  ///
  /// In vi, this message translates to:
  /// **'Email người nhận'**
  String get sendRecipientEmailHint;

  /// No description provided for @sendEmailInfo.
  ///
  /// In vi, this message translates to:
  /// **'Lock.R báo người nhận qua email sau khi thanh toán và tự động gửi kèm mã OTP mở ô ngay khi bạn xác nhận đã bỏ hàng vào tủ. Có thể bấm gửi lại email trong chi tiết đơn.'**
  String get sendEmailInfo;

  /// No description provided for @sendRecipientMessage.
  ///
  /// In vi, this message translates to:
  /// **'Lời nhắn cho người nhận'**
  String get sendRecipientMessage;

  /// No description provided for @sendMessageHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Hàng dễ vỡ, mở nhẹ tay (tùy chọn)'**
  String get sendMessageHint;

  /// No description provided for @sendBoxSize.
  ///
  /// In vi, this message translates to:
  /// **'Ô {size}'**
  String sendBoxSize(Object size);

  /// No description provided for @sendSelectedBox.
  ///
  /// In vi, this message translates to:
  /// **'Ô đã chọn'**
  String get sendSelectedBox;

  /// No description provided for @sendFeePerParcel.
  ///
  /// In vi, this message translates to:
  /// **'{price}/lượt gửi'**
  String sendFeePerParcel(Object price);

  /// No description provided for @sendBoxTaken.
  ///
  /// In vi, this message translates to:
  /// **'Ô vừa được đặt — chọn ô khác'**
  String get sendBoxTaken;

  /// No description provided for @sendStep1Title.
  ///
  /// In vi, this message translates to:
  /// **'Bước 1 — Bỏ hàng vào ô'**
  String get sendStep1Title;

  /// No description provided for @sendStep1Body.
  ///
  /// In vi, this message translates to:
  /// **'Đến tủ, nhập PIN bên dưới để mở {box}, đặt hàng vào rồi đóng cửa.'**
  String sendStep1Body(Object box);

  /// No description provided for @sendStep2Title.
  ///
  /// In vi, this message translates to:
  /// **'Bước 2 — Đã bỏ hàng & bàn giao'**
  String get sendStep2Title;

  /// No description provided for @sendPinSentToRecipient.
  ///
  /// In vi, this message translates to:
  /// **'OTP mở ô mới đã được gửi qua email và mục Hàng chờ nhận của người nhận (OTP ẩn khỏi phía người gửi).'**
  String get sendPinSentToRecipient;

  /// No description provided for @sendSharePinWithRecipient.
  ///
  /// In vi, this message translates to:
  /// **'OTP mở ô mới đã được gửi tự động tới email người nhận (OTP ẩn khỏi phía người gửi).'**
  String get sendSharePinWithRecipient;

  /// No description provided for @sendPaySuccessHandedOver.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán thành công! Hãy mở ô 1 lần để bỏ hàng vào tủ rồi bấm xác nhận.'**
  String get sendPaySuccessHandedOver;

  /// No description provided for @sendRecipientEntersPin.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận nhập PIN tại tủ để lấy hàng'**
  String get sendRecipientEntersPin;

  /// No description provided for @sendEnterPinToDrop.
  ///
  /// In vi, this message translates to:
  /// **'PIN bỏ hàng 1 lần (nhập tại tủ để mở ô bỏ đồ; xác nhận xong sẽ đổi sang OTP mới gửi người nhận)'**
  String get sendEnterPinToDrop;

  /// No description provided for @sendLockrAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản Lock.R'**
  String get sendLockrAccount;

  /// No description provided for @sendHasAccount.
  ///
  /// In vi, this message translates to:
  /// **'Đã có — OTP gửi vào app & email sau khi bỏ hàng'**
  String get sendHasAccount;

  /// No description provided for @sendNoAccount.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có — OTP sẽ gửi qua email sau khi bỏ hàng'**
  String get sendNoAccount;

  /// No description provided for @sendPickupBefore.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận cần lấy hàng trước {deadline} ({remaining}). {policy}'**
  String sendPickupBefore(Object deadline, Object remaining, Object policy);

  /// No description provided for @sendDropInstructions.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô 1 lần bằng nút bên dưới hoặc nhập PIN tại tủ, đặt hàng vào, đóng cửa rồi xác nhận. Xác nhận ngay trên màn hình tủ cũng được.'**
  String get sendDropInstructions;

  /// No description provided for @sendOpenToDrop.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô để bỏ hàng'**
  String get sendOpenToDrop;

  /// No description provided for @sendIDropped.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đã bỏ hàng vào ô'**
  String get sendIDropped;

  /// No description provided for @sendStepDrop.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ hàng'**
  String get sendStepDrop;

  /// No description provided for @sendStepRecipientPicks.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận lấy'**
  String get sendStepRecipientPicks;

  /// No description provided for @sendClosedCompletedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận đã lấy hàng'**
  String get sendClosedCompletedTitle;

  /// No description provided for @sendClosedCompletedBody.
  ///
  /// In vi, this message translates to:
  /// **'Đơn gửi đã hoàn tất — ô đã trả lại cho tủ, mã mở ô không còn dùng được.'**
  String get sendClosedCompletedBody;

  /// No description provided for @sendClosedCanceledTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn gửi đã huỷ'**
  String get sendClosedCanceledTitle;

  /// No description provided for @sendClosedCanceledBody.
  ///
  /// In vi, this message translates to:
  /// **'Đơn không còn dùng được: không mở ô, không xác nhận bỏ hàng. Muốn gửi lại thì tạo đơn mới.'**
  String get sendClosedCanceledBody;

  /// No description provided for @sendClosedExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn lấy hàng'**
  String get sendClosedExpiredTitle;

  /// No description provided for @sendClosedExpiredBody.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận chưa lấy kịp nên hàng được mang về quầy. Xem cách nhận lại trong Đơn của tôi.'**
  String get sendClosedExpiredBody;

  /// No description provided for @sendConfirmAfterOpen.
  ///
  /// In vi, this message translates to:
  /// **'Nút xác nhận sáng lên khi ô đã được mở bằng mã gửi (nút trên hoặc nhập PIN tại tủ).'**
  String get sendConfirmAfterOpen;

  /// No description provided for @orderClosedOtherTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã kết thúc'**
  String get orderClosedOtherTitle;

  /// No description provided for @orderClosedOtherBody.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái hiện tại: {status}. Xem chi tiết trong Đơn của tôi.'**
  String orderClosedOtherBody(Object status);

  /// No description provided for @rentClosedCompletedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lượt thuê đã kết thúc'**
  String get rentClosedCompletedTitle;

  /// No description provided for @rentClosedCompletedBody.
  ///
  /// In vi, this message translates to:
  /// **'Ô đã trả lại cho tủ, mã PIN mở ô không còn dùng được.'**
  String get rentClosedCompletedBody;

  /// No description provided for @rentClosedCanceledTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn thuê đã huỷ'**
  String get rentClosedCanceledTitle;

  /// No description provided for @rentClosedCanceledBody.
  ///
  /// In vi, this message translates to:
  /// **'Mã PIN mở ô không còn dùng được. Muốn thuê lại thì tạo đơn mới.'**
  String get rentClosedCanceledBody;

  /// No description provided for @rentClosedExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn thuê'**
  String get rentClosedExpiredTitle;

  /// No description provided for @rentClosedExpiredBody.
  ///
  /// In vi, this message translates to:
  /// **'Đồ được mang về quầy. Xem cách nhận lại trong Đơn của tôi.'**
  String get rentClosedExpiredBody;

  /// No description provided for @rentPaymentWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ xác nhận thanh toán, vui lòng đợi giây lát'**
  String get rentPaymentWaiting;

  /// No description provided for @rentOpenedStart.
  ///
  /// In vi, this message translates to:
  /// **'Ô đã mở thành công — bắt đầu kỳ thuê!'**
  String get rentOpenedStart;

  /// No description provided for @rentOpenSimulated.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được ô thật (giả lập: đã xác nhận bỏ đồ & bắt đầu kỳ thuê)'**
  String get rentOpenSimulated;

  /// No description provided for @rentCancelQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Hủy tạo đơn thuê tủ?'**
  String get rentCancelQuestion;

  /// No description provided for @rentCancelBody.
  ///
  /// In vi, this message translates to:
  /// **'Đơn thuê tủ chưa được thanh toán. Nếu bạn thoát bây giờ hoặc không hoàn tất thanh toán trong vòng {minutes} phút, đơn sẽ bị hủy và ô tủ sẽ được giải phóng.'**
  String rentCancelBody(Object minutes);

  /// No description provided for @rentCancelledReleased.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy đơn thuê tủ và giải phóng ô tủ.'**
  String get rentCancelledReleased;

  /// No description provided for @rentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thuê tủ giữ đồ'**
  String get rentTitle;

  /// No description provided for @rentSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn điểm tủ & thời gian sử dụng'**
  String get rentSubtitle;

  /// No description provided for @rentNow.
  ///
  /// In vi, this message translates to:
  /// **'Thuê ngay'**
  String get rentNow;

  /// No description provided for @rentLoadingInfo.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải thông tin điểm tủ...'**
  String get rentLoadingInfo;

  /// No description provided for @rentIntro.
  ///
  /// In vi, this message translates to:
  /// **'Thuê ô để giữ đồ cá nhân theo giờ hoặc theo ngày. Mã PIN mở ô được dùng nhiều lần trong suốt kỳ thuê.'**
  String get rentIntro;

  /// No description provided for @rentDuration.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian thuê'**
  String get rentDuration;

  /// No description provided for @rentOptionalHint.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chọn...'**
  String get rentOptionalHint;

  /// No description provided for @rentDiscountValue.
  ///
  /// In vi, this message translates to:
  /// **'Giảm: -{amount}'**
  String rentDiscountValue(Object amount);

  /// No description provided for @rentPointsValue.
  ///
  /// In vi, this message translates to:
  /// **'Điểm thưởng: {value}'**
  String rentPointsValue(Object value);

  /// No description provided for @rentByHour.
  ///
  /// In vi, this message translates to:
  /// **'Theo giờ'**
  String get rentByHour;

  /// No description provided for @rentByDay.
  ///
  /// In vi, this message translates to:
  /// **'Theo ngày'**
  String get rentByDay;

  /// No description provided for @rentMinusDay.
  ///
  /// In vi, this message translates to:
  /// **'Bớt 1 ngày'**
  String get rentMinusDay;

  /// No description provided for @rentDaysHours.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày · {hours} giờ'**
  String rentDaysHours(Object days, Object hours);

  /// No description provided for @rentPlusDay.
  ///
  /// In vi, this message translates to:
  /// **'Thêm 1 ngày'**
  String get rentPlusDay;

  /// No description provided for @rentRunning.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ thuê đang chạy'**
  String get rentRunning;

  /// No description provided for @rentPinUntil.
  ///
  /// In vi, this message translates to:
  /// **'Mã PIN mở ô dùng nhiều lần tới {time}.'**
  String rentPinUntil(Object time);

  /// No description provided for @rentPinMultiUse.
  ///
  /// In vi, this message translates to:
  /// **'Mã PIN mở ô dùng nhiều lần trong kỳ thuê'**
  String get rentPinMultiUse;

  /// No description provided for @rentExpiresAt.
  ///
  /// In vi, this message translates to:
  /// **'Hết hạn thuê: {deadline} ({remaining}). {policy}'**
  String rentExpiresAt(Object deadline, Object remaining, Object policy);

  /// No description provided for @rentHeldDropOff.
  ///
  /// In vi, this message translates to:
  /// **'Đã giữ ô — bỏ đồ vào'**
  String get rentHeldDropOff;

  /// No description provided for @rentEnterPinToOpen.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã PIN mở ô để mở {box} hoặc mở bằng nút bên dưới để bắt đầu kỳ thuê.'**
  String rentEnterPinToOpen(Object box);

  /// No description provided for @rentOpenToDrop.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô để bỏ đồ'**
  String get rentOpenToDrop;

  /// No description provided for @rentExtensionUnpaid.
  ///
  /// In vi, this message translates to:
  /// **'Còn phí gia hạn chưa thanh toán — cần trả trước khi kết thúc thuê.'**
  String get rentExtensionUnpaid;

  /// No description provided for @rentDoneSeeOrders.
  ///
  /// In vi, this message translates to:
  /// **'Xong — xem trong Đơn của tôi'**
  String get rentDoneSeeOrders;

  /// No description provided for @cellAvailable.
  ///
  /// In vi, this message translates to:
  /// **'Trống'**
  String get cellAvailable;

  /// No description provided for @cellReservedHeld.
  ///
  /// In vi, this message translates to:
  /// **'Đã giữ chỗ'**
  String get cellReservedHeld;

  /// No description provided for @cellOccupied.
  ///
  /// In vi, this message translates to:
  /// **'Có đồ'**
  String get cellOccupied;

  /// No description provided for @cellAwaitingTechCheck.
  ///
  /// In vi, this message translates to:
  /// **'Chờ KTV kiểm tra'**
  String get cellAwaitingTechCheck;

  /// No description provided for @cellCleaning.
  ///
  /// In vi, this message translates to:
  /// **'Đang vệ sinh'**
  String get cellCleaning;

  /// No description provided for @stAwaitingDropoff.
  ///
  /// In vi, this message translates to:
  /// **'Chờ bỏ đồ'**
  String get stAwaitingDropoff;

  /// No description provided for @stAwaitingDispatch.
  ///
  /// In vi, this message translates to:
  /// **'Chờ điều phối'**
  String get stAwaitingDispatch;

  /// No description provided for @stAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Đã tiếp nhận'**
  String get stAccepted;

  /// No description provided for @stLaunching.
  ///
  /// In vi, this message translates to:
  /// **'Đang khởi phóng'**
  String get stLaunching;

  /// No description provided for @stDropReported.
  ///
  /// In vi, this message translates to:
  /// **'Đã báo rơi kiện'**
  String get stDropReported;

  /// No description provided for @stPickupAssigned.
  ///
  /// In vi, this message translates to:
  /// **'KTV đang tới lấy hàng'**
  String get stPickupAssigned;

  /// No description provided for @stPickedUpByTech.
  ///
  /// In vi, this message translates to:
  /// **'KTV đã lấy hàng'**
  String get stPickedUpByTech;

  /// No description provided for @stFailed.
  ///
  /// In vi, this message translates to:
  /// **'Giao không thành công'**
  String get stFailed;

  /// No description provided for @stDeparted.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã rời trạm'**
  String get stDeparted;

  /// No description provided for @stEnRoute.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang bay'**
  String get stEnRoute;

  /// No description provided for @stApproaching.
  ///
  /// In vi, this message translates to:
  /// **'Drone sắp đến'**
  String get stApproaching;

  /// No description provided for @stArrived.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã đến tủ'**
  String get stArrived;

  /// No description provided for @stReadyForPickup.
  ///
  /// In vi, this message translates to:
  /// **'Chờ nhận hàng'**
  String get stReadyForPickup;

  /// No description provided for @stStoring.
  ///
  /// In vi, this message translates to:
  /// **'Đang trong tủ'**
  String get stStoring;

  /// No description provided for @stCollected.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu gom'**
  String get stCollected;

  /// No description provided for @stProcessing.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý'**
  String get stProcessing;

  /// No description provided for @stReadyToReturn.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng trả'**
  String get stReadyToReturn;

  /// No description provided for @stNew.
  ///
  /// In vi, this message translates to:
  /// **'Mới'**
  String get stNew;

  /// No description provided for @stDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã xong'**
  String get stDone;

  /// No description provided for @stNotConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Không xác nhận'**
  String get stNotConfirmed;

  /// No description provided for @typeLaundry.
  ///
  /// In vi, this message translates to:
  /// **'Giặt ủi'**
  String get typeLaundry;

  /// No description provided for @typeStorage.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đồ'**
  String get typeStorage;

  /// No description provided for @typeParcel.
  ///
  /// In vi, this message translates to:
  /// **'Nhận hàng'**
  String get typeParcel;

  /// No description provided for @incidentSince.
  ///
  /// In vi, this message translates to:
  /// **' từ {time}'**
  String incidentSince(Object time);

  /// No description provided for @incidentReportedCanOpen.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã báo sự cố ô — kỹ thuật viên sẽ tới kiểm tra. Bạn vẫn có thể mở ô bằng mã PIN để lấy đồ; phí quá giờ tạm dừng{since}.'**
  String incidentReportedCanOpen(Object since);

  /// No description provided for @incidentBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Ô đang chờ kỹ thuật viên xử lý sự cố. Đồ của bạn vẫn được giữ an toàn trong ô, phí quá giờ tạm dừng{since} — bạn chưa cần thanh toán hay gia hạn. Lock.R sẽ báo khi lấy được đồ.'**
  String incidentBlocked(Object since);

  /// No description provided for @durDaysHours.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày {hours} giờ'**
  String durDaysHours(Object days, Object hours);

  /// No description provided for @durHoursMinutes.
  ///
  /// In vi, this message translates to:
  /// **'{hours} giờ {minutes} phút'**
  String durHoursMinutes(Object hours, Object minutes);

  /// No description provided for @durUnderMinute.
  ///
  /// In vi, this message translates to:
  /// **'dưới 1 phút'**
  String get durUnderMinute;

  /// No description provided for @timeRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Còn {time}'**
  String timeRemaining(Object time);

  /// No description provided for @timeOverdueBy.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn {time}'**
  String timeOverdueBy(Object time);

  /// No description provided for @credEnterPinAtLocker.
  ///
  /// In vi, this message translates to:
  /// **'Nhập PIN tại màn hình tủ để mở ô'**
  String get credEnterPinAtLocker;

  /// No description provided for @credPinCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép mã PIN'**
  String get credPinCopied;

  /// No description provided for @credAt.
  ///
  /// In vi, this message translates to:
  /// **'Tại: {name}'**
  String credAt(Object name);

  /// No description provided for @unlockOpenBox.
  ///
  /// In vi, this message translates to:
  /// **'Mở {box}'**
  String unlockOpenBox(Object box);

  /// No description provided for @unlockOverdueRental.
  ///
  /// In vi, this message translates to:
  /// **'Đơn thuê đã quá hạn. Đã ghi nhận xử lý phí quá giờ — mời bạn lấy đồ và đóng tủ để hoàn tất trả tủ.'**
  String get unlockOverdueRental;

  /// No description provided for @unlockEndsRental.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô sẽ kết thúc kỳ thuê và giải phóng ô tủ. Vui lòng lấy hết đồ.'**
  String get unlockEndsRental;

  /// No description provided for @extrasNotEligible.
  ///
  /// In vi, this message translates to:
  /// **'Đơn chưa đủ điều kiện áp mã này'**
  String get extrasNotEligible;

  /// No description provided for @extrasCodeInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Mã không hợp lệ hoặc đã hết hạn'**
  String get extrasCodeInvalid;

  /// No description provided for @extrasCodeApplied.
  ///
  /// In vi, this message translates to:
  /// **'Đã áp mã \"{code}\"'**
  String extrasCodeApplied(Object code);

  /// No description provided for @extrasChooseCode.
  ///
  /// In vi, this message translates to:
  /// **'Chọn mã giảm giá'**
  String get extrasChooseCode;

  /// No description provided for @extrasNoCodes.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có mã giảm giá nào.'**
  String get extrasNoCodes;

  /// No description provided for @extrasNoCodesHere.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có mã giảm giá dùng được ở tủ này.'**
  String get extrasNoCodesHere;

  /// No description provided for @tierBronze.
  ///
  /// In vi, this message translates to:
  /// **'Đồng'**
  String get tierBronze;

  /// No description provided for @tierSilver.
  ///
  /// In vi, this message translates to:
  /// **'Bạc'**
  String get tierSilver;

  /// No description provided for @tierGold.
  ///
  /// In vi, this message translates to:
  /// **'Vàng'**
  String get tierGold;

  /// No description provided for @tierPlatinum.
  ///
  /// In vi, this message translates to:
  /// **'Bạch kim'**
  String get tierPlatinum;

  /// No description provided for @tierNextPoints.
  ///
  /// In vi, this message translates to:
  /// **'còn {points} điểm lên hạng {tier}'**
  String tierNextPoints(Object points, Object tier);

  /// No description provided for @tierYouHavePoints.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang có {points} điểm'**
  String tierYouHavePoints(Object points);

  /// No description provided for @tierRank.
  ///
  /// In vi, this message translates to:
  /// **'hạng {tier}'**
  String tierRank(Object tier);

  /// No description provided for @tierHighest.
  ///
  /// In vi, this message translates to:
  /// **'hạng cao nhất'**
  String get tierHighest;

  /// No description provided for @payStatusPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đã thanh toán'**
  String get payStatusPaid;

  /// No description provided for @payStatusPending.
  ///
  /// In vi, this message translates to:
  /// **'Chờ thanh toán'**
  String get payStatusPending;

  /// No description provided for @payStatusFailed.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán lỗi'**
  String get payStatusFailed;

  /// No description provided for @payStatusNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thanh toán'**
  String get payStatusNone;

  /// No description provided for @rulesRentRange.
  ///
  /// In vi, this message translates to:
  /// **'Thuê từ {min} đến {max}.'**
  String rulesRentRange(Object min, Object max);

  /// No description provided for @rulesEvery24h.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi 24 giờ tính {price}.'**
  String rulesEvery24h(Object price);

  /// No description provided for @rulesDailyCapFrom.
  ///
  /// In vi, this message translates to:
  /// **'Thuê từ {hours} giờ trong một ngày chỉ tính giá ngày {price}.'**
  String rulesDailyCapFrom(Object hours, Object price);

  /// No description provided for @rulesRentalOvertime.
  ///
  /// In vi, this message translates to:
  /// **'Quá giờ thuê tính {rate} cho tới khi lấy đồ hoặc gia hạn.'**
  String rulesRentalOvertime(Object rate);

  /// No description provided for @rulesNoOvertimeFee.
  ///
  /// In vi, this message translates to:
  /// **'Không tính phí quá giờ.'**
  String get rulesNoOvertimeFee;

  /// No description provided for @rulesPercentOfOrder.
  ///
  /// In vi, this message translates to:
  /// **'{percent}% giá trị đơn'**
  String rulesPercentOfOrder(Object percent);

  /// No description provided for @rulesCapSuffix.
  ///
  /// In vi, this message translates to:
  /// **' (tối đa {caps})'**
  String rulesCapSuffix(Object caps);

  /// No description provided for @rulesAnd.
  ///
  /// In vi, this message translates to:
  /// **' và '**
  String get rulesAnd;

  /// No description provided for @rulesOvertimeFee.
  ///
  /// In vi, this message translates to:
  /// **'Phí quá giờ {rate}{cap}.'**
  String rulesOvertimeFee(Object rate, Object cap);

  /// No description provided for @rulesSendPickup.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận có {hours} giờ để lấy hàng kể từ lúc bạn bỏ hàng vào ô. {policy}'**
  String rulesSendPickup(Object hours, Object policy);

  /// No description provided for @rulesDronePickup.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng được lưu trữ {hours} giờ kể từ lúc drone thả hàng vào ô. Giờ và ngày hết hạn sẽ được báo ngay khi hàng vào ô. {policy}'**
  String rulesDronePickup(Object hours, Object policy);

  /// No description provided for @rulesDroneStoredUntil.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng được lưu trữ {hours} giờ, vui lòng lấy trước {deadline}.'**
  String rulesDroneStoredUntil(Object hours, Object deadline);

  /// No description provided for @rulesLoyaltyEarn.
  ///
  /// In vi, this message translates to:
  /// **'Tích {percent}% số tiền bạn thanh toán thành điểm (1 điểm = {value}), cộng khi đơn hoàn tất.'**
  String rulesLoyaltyEarn(Object percent, Object value);

  /// No description provided for @rulesRedeemDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Hiện chưa áp dụng dùng điểm để thanh toán.'**
  String get rulesRedeemDisabled;

  /// No description provided for @rulesRedeemMin.
  ///
  /// In vi, this message translates to:
  /// **' (từ {points} điểm)'**
  String rulesRedeemMin(Object points);

  /// No description provided for @rulesRedeem.
  ///
  /// In vi, this message translates to:
  /// **'1 điểm = {value} khi thanh toán, dùng tối đa {percent}% giá trị đơn{min}.'**
  String rulesRedeem(Object value, Object percent, Object min);

  /// No description provided for @loyaltyRedeemDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Hiện chưa áp dụng dùng điểm để thanh toán'**
  String get loyaltyRedeemDisabled;

  /// No description provided for @loyaltyFullyDiscounted.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã được giảm hết, không cần dùng điểm'**
  String get loyaltyFullyDiscounted;

  /// No description provided for @loyaltyNoPoints.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có điểm — điểm được cộng khi đơn hoàn tất'**
  String get loyaltyNoPoints;

  /// No description provided for @loyaltyBelowMin.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có {balance} điểm, cần tối thiểu {min} điểm mỗi lần dùng'**
  String loyaltyBelowMin(Object balance, Object min);

  /// No description provided for @loyaltyOrderTooSmall.
  ///
  /// In vi, this message translates to:
  /// **'Đơn chưa đủ giá trị để dùng tối thiểu {min} điểm'**
  String loyaltyOrderTooSmall(Object min);

  /// No description provided for @loyaltyOffer.
  ///
  /// In vi, this message translates to:
  /// **'Dùng {points} điểm · giảm {amount}'**
  String loyaltyOffer(Object points, Object amount);

  /// No description provided for @loyaltyYouHave.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có {balance} điểm'**
  String loyaltyYouHave(Object balance);

  /// No description provided for @loyaltyRule.
  ///
  /// In vi, this message translates to:
  /// **'1 điểm = {value}, tối đa {percent}% giá trị đơn'**
  String loyaltyRule(Object value, Object percent);

  /// No description provided for @loyaltyPointsDiscount.
  ///
  /// In vi, this message translates to:
  /// **'-{amount} ({points} điểm)'**
  String loyaltyPointsDiscount(Object amount, Object points);

  /// No description provided for @loyaltyCantUseNow.
  ///
  /// In vi, this message translates to:
  /// **'Chưa dùng được điểm thưởng lúc này — đơn được tính đủ giá.'**
  String get loyaltyCantUseNow;

  /// No description provided for @loyaltyPlusPoints.
  ///
  /// In vi, this message translates to:
  /// **'+{points} điểm'**
  String loyaltyPlusPoints(Object points);

  /// No description provided for @loyaltyWillEarn.
  ///
  /// In vi, this message translates to:
  /// **'Điểm sẽ được cộng'**
  String get loyaltyWillEarn;

  /// No description provided for @loyaltyEarned.
  ///
  /// In vi, this message translates to:
  /// **'Điểm được cộng'**
  String get loyaltyEarned;

  /// No description provided for @loyaltyNotRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận'**
  String get loyaltyNotRecorded;

  /// No description provided for @loyaltyReversed.
  ///
  /// In vi, this message translates to:
  /// **'{text} · đã thu hồi {points}'**
  String loyaltyReversed(Object text, Object points);

  /// No description provided for @loyaltyChecking.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra điểm thưởng...'**
  String get loyaltyChecking;

  /// No description provided for @loyaltyLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được điểm thưởng — đơn được tính đủ giá.'**
  String get loyaltyLoadFailed;

  /// No description provided for @loyaltyUsePoints.
  ///
  /// In vi, this message translates to:
  /// **'Dùng điểm thưởng'**
  String get loyaltyUsePoints;

  /// No description provided for @sepayCreateFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tạo được giao dịch thanh toán. Vui lòng thử lại.'**
  String get sepayCreateFailed;

  /// No description provided for @sepayNoQr.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa trả mã VietQR cho giao dịch này. Vui lòng thử lại sau.'**
  String get sepayNoQr;

  /// No description provided for @sepayNoTxForSim.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có mã giao dịch để giả lập. Vui lòng thử lại.'**
  String get sepayNoTxForSim;

  /// No description provided for @sepayReceivedUpdating.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống đã nhận được tiền, đơn hàng đang được cập nhật...'**
  String get sepayReceivedUpdating;

  /// No description provided for @sepayPartial.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận {received} — còn thiếu {remaining}. Mã QR bên dưới là số còn thiếu.'**
  String sepayPartial(Object received, Object remaining);

  /// No description provided for @sepayScanToPay.
  ///
  /// In vi, this message translates to:
  /// **'Quét mã VietQR để thanh toán'**
  String get sepayScanToPay;

  /// No description provided for @sepayQrLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được mã QR'**
  String get sepayQrLoadFailed;

  /// No description provided for @sepayAccountNumber.
  ///
  /// In vi, this message translates to:
  /// **'Số tài khoản:'**
  String get sepayAccountNumber;

  /// No description provided for @sepayAmountToTransfer.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền cần chuyển:'**
  String get sepayAmountToTransfer;

  /// No description provided for @sepayTransferContent.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung chuyển khoản:'**
  String get sepayTransferContent;

  /// No description provided for @sepayContentCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép nội dung chuyển khoản'**
  String get sepayContentCopied;

  /// No description provided for @sepayWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ xác nhận thanh toán…'**
  String get sepayWaiting;

  /// No description provided for @sepayAutoUpdate.
  ///
  /// In vi, this message translates to:
  /// **'Tự động cập nhật ngay sau khi nhận được tiền.'**
  String get sepayAutoUpdate;

  /// No description provided for @sepayPayWithBankApp.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán bằng app ngân hàng'**
  String get sepayPayWithBankApp;

  /// No description provided for @sepayTransferExact.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển khoản đúng số tài khoản, số tiền và nội dung bên dưới.'**
  String get sepayTransferExact;

  /// No description provided for @sepayCreatingQr.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo mã thanh toán…'**
  String get sepayCreatingQr;

  /// No description provided for @apiErrBleTestNotGranted.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản chưa được admin cho thử mở ô qua Bluetooth ở tủ này.'**
  String get apiErrBleTestNotGranted;

  /// No description provided for @apiErrResolutionPhotoRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần ít nhất 1 ảnh nghiệm thu trước khi hoàn tất phiếu.'**
  String get apiErrResolutionPhotoRequired;

  /// No description provided for @apiErrLandingPadAbsent.
  ///
  /// In vi, this message translates to:
  /// **'Tủ này không có bãi đáp drone.'**
  String get apiErrLandingPadAbsent;

  /// No description provided for @apiErrLandingPadStatusInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái bãi đáp không hợp lệ.'**
  String get apiErrLandingPadStatusInvalid;

  /// No description provided for @apiErrReportNotClaimable.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu không còn ở trạng thái chờ nhận.'**
  String get apiErrReportNotClaimable;

  /// No description provided for @apiErrDroneRouteRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần chọn cả tủ gửi và tủ nhận.'**
  String get apiErrDroneRouteRequired;

  /// No description provided for @apiErrDroneRouteInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Tủ gửi và tủ nhận phải khác nhau.'**
  String get apiErrDroneRouteInvalid;

  /// No description provided for @apiErrDroneRouteTooFar.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nhận nằm ngoài tầm bay của drone từ khu vực lấy hàng này.'**
  String get apiErrDroneRouteTooFar;

  /// No description provided for @apiErrDroneRouteTooShort.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nhận ở quá gần điểm lấy hàng nên không cần giao bằng drone — hãy gửi thẳng vào tủ nhận.'**
  String get apiErrDroneRouteTooShort;

  /// No description provided for @apiErrDronePickupOutOfRange.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí ghim nằm ngoài bán kính lấy hàng của tủ gửi drone. Khoảng cách này tính từ nhà bạn đến tủ gửi, khác quãng đường bay giữa hai tủ. Hãy kiểm tra ghim trên bản đồ rồi chọn lại vị trí.'**
  String get apiErrDronePickupOutOfRange;

  /// No description provided for @apiErrDroneNoSourceLocker.
  ///
  /// In vi, this message translates to:
  /// **'Hiện chưa có tủ nào gần bạn sẵn sàng phóng drone. Vui lòng thử lại sau.'**
  String get apiErrDroneNoSourceLocker;

  /// No description provided for @apiErrDroneLockerLocationMissing.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nhận chưa có toạ độ nên chưa giao drone tới được.'**
  String get apiErrDroneLockerLocationMissing;

  /// No description provided for @apiErrDronePickupAddressRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần nhập địa chỉ lấy hàng.'**
  String get apiErrDronePickupAddressRequired;

  /// No description provided for @apiErrDronePickupLocationRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần chọn vị trí lấy hàng trên bản đồ.'**
  String get apiErrDronePickupLocationRequired;

  /// No description provided for @apiErrDroneSenderNameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần nhập tên người gửi.'**
  String get apiErrDroneSenderNameRequired;

  /// No description provided for @apiErrDroneSenderPhoneInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại người gửi không hợp lệ.'**
  String get apiErrDroneSenderPhoneInvalid;

  /// No description provided for @apiErrDroneSenderEmailInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Email người gửi không hợp lệ.'**
  String get apiErrDroneSenderEmailInvalid;

  /// No description provided for @apiErrDroneReceiverNameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần nhập tên người nhận.'**
  String get apiErrDroneReceiverNameRequired;

  /// No description provided for @apiErrDroneReceiverEmailInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Email người nhận không hợp lệ.'**
  String get apiErrDroneReceiverEmailInvalid;

  /// No description provided for @apiErrSendToSelf.
  ///
  /// In vi, this message translates to:
  /// **'Email / số điện thoại người nhận là tài khoản của chính bạn. Gửi hàng là gửi cho người khác — muốn giữ đồ cho mình, hãy dùng Thuê ô.'**
  String get apiErrSendToSelf;

  /// No description provided for @apiErrDroneParcelCategoryRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần chọn loại hàng.'**
  String get apiErrDroneParcelCategoryRequired;

  /// No description provided for @apiErrDronePickupNotOffered.
  ///
  /// In vi, this message translates to:
  /// **'Việc lấy hàng này không còn được mời cho bạn.'**
  String get apiErrDronePickupNotOffered;

  /// No description provided for @apiErrDronePickupOfferExpired.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời lấy hàng đã hết hạn.'**
  String get apiErrDronePickupOfferExpired;

  /// No description provided for @apiErrDronePickupNotAssignedToUser.
  ///
  /// In vi, this message translates to:
  /// **'Việc lấy hàng này không thuộc về bạn.'**
  String get apiErrDronePickupNotAssignedToUser;

  /// No description provided for @apiErrDronePickupNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Đơn chưa có việc lấy hàng (có thể chưa thanh toán).'**
  String get apiErrDronePickupNotFound;

  /// No description provided for @apiErrDronePickupCodeInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Mã lấy hàng không đúng. Nhờ người gửi đọc lại mã trong đơn.'**
  String get apiErrDronePickupCodeInvalid;

  /// No description provided for @apiErrDronePickupParcelNotVerified.
  ///
  /// In vi, this message translates to:
  /// **'Cần xác nhận kiện đúng khai báo, hoặc báo không lấy được hàng.'**
  String get apiErrDronePickupParcelNotVerified;

  /// No description provided for @apiErrDroneParcelNotPickedUp.
  ///
  /// In vi, this message translates to:
  /// **'Kiện chưa được lấy từ người gửi.'**
  String get apiErrDroneParcelNotPickedUp;

  /// No description provided for @apiErrDroneOrderBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đang tạm dừng vì sự cố, chưa đi lấy hàng lúc này.'**
  String get apiErrDroneOrderBlocked;

  /// No description provided for @apiErrDroneTechnicianLocationRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần bật định vị để vào ca nhận việc lấy hàng.'**
  String get apiErrDroneTechnicianLocationRequired;

  /// No description provided for @apiErrDroneTechnicianHasActivePickup.
  ///
  /// In vi, this message translates to:
  /// **'Bạn còn việc lấy hàng đã nhận. Hoàn tất hoặc báo không lấy được trước khi ra ca.'**
  String get apiErrDroneTechnicianHasActivePickup;

  /// No description provided for @apiErrDroneTechnicianOffDuty.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên này chưa vào ca.'**
  String get apiErrDroneTechnicianOffDuty;

  /// No description provided for @apiErrDroneTechnicianBusy.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên này đang bận việc khác.'**
  String get apiErrDroneTechnicianBusy;

  /// No description provided for @apiErrRecoveryAlreadyClaimed.
  ///
  /// In vi, this message translates to:
  /// **'Việc thu hồi này đã có KTV khác nhận.'**
  String get apiErrRecoveryAlreadyClaimed;

  /// No description provided for @apiErrRecoveryOfferNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không nằm trong danh sách được báo việc này.'**
  String get apiErrRecoveryOfferNotFound;

  /// No description provided for @apiErrDroneFailureReasonInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Lý do không hợp lệ cho thao tác này.'**
  String get apiErrDroneFailureReasonInvalid;

  /// No description provided for @apiErrDroneUnchanged.
  ///
  /// In vi, this message translates to:
  /// **'Drone này đang được gán cho nhiệm vụ rồi.'**
  String get apiErrDroneUnchanged;

  /// No description provided for @apiErrDroneFlightsSuspended.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ giao drone đang tạm dừng (thời tiết hoặc sự cố vận hành).'**
  String get apiErrDroneFlightsSuspended;

  /// No description provided for @apiErrDroneOutsideFlightHours.
  ///
  /// In vi, this message translates to:
  /// **'Ngoài khung giờ được phép phóng drone.'**
  String get apiErrDroneOutsideFlightHours;

  /// No description provided for @apiErrDroneOpenOrderLimit.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang có quá nhiều đơn drone chưa hoàn tất. Hoàn tất hoặc huỷ bớt rồi đặt tiếp.'**
  String get apiErrDroneOpenOrderLimit;

  /// No description provided for @apiErrDroneProhibitedItemsNotDeclared.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần cam kết kiện không chứa hàng cấm bay.'**
  String get apiErrDroneProhibitedItemsNotDeclared;

  /// No description provided for @apiErrDroneParcelSizeInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Nhập đủ dài, rộng, cao của kiện hoặc bỏ trống cả ba.'**
  String get apiErrDroneParcelSizeInvalid;

  /// No description provided for @apiErrDroneParcelTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'Kiện không lọt khoang hàng của drone.'**
  String get apiErrDroneParcelTooLarge;

  /// No description provided for @apiErrDroneParcelCategoryInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Loại hàng không hợp lệ.'**
  String get apiErrDroneParcelCategoryInvalid;

  /// No description provided for @apiErrDroneDeclaredValueTooHigh.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị khai báo vượt mức drone được phép chở.'**
  String get apiErrDroneDeclaredValueTooHigh;

  /// No description provided for @apiErrDroneParcelNotDropped.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi chưa xác nhận bỏ kiện vào ô gửi nên chưa thể tiếp nhận.'**
  String get apiErrDroneParcelNotDropped;

  /// No description provided for @apiErrDroneParcelReturnNotPending.
  ///
  /// In vi, this message translates to:
  /// **'Đơn này không có kiện nào chờ trả.'**
  String get apiErrDroneParcelReturnNotPending;

  /// No description provided for @apiErrDroneBatteryUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa biết mức pin của drone, hãy cập nhật pin trước khi bay.'**
  String get apiErrDroneBatteryUnknown;

  /// No description provided for @apiErrDroneSurchargeNotOwed.
  ///
  /// In vi, this message translates to:
  /// **'Đơn không còn nợ phụ thu cân lệch.'**
  String get apiErrDroneSurchargeNotOwed;

  /// No description provided for @apiErrDroneSourceNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy tủ gửi.'**
  String get apiErrDroneSourceNotFound;

  /// No description provided for @apiErrDroneDestinationNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy tủ nhận.'**
  String get apiErrDroneDestinationNotFound;

  /// No description provided for @apiErrDroneLockerInactive.
  ///
  /// In vi, this message translates to:
  /// **'Tủ gửi hoặc tủ nhận đang ngừng hoạt động.'**
  String get apiErrDroneLockerInactive;

  /// No description provided for @apiErrDroneSourceCellUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Ô drone ở tủ gửi đang có đơn khác. Vui lòng chờ đội bay nạp hàng hoặc chọn tủ khác.'**
  String get apiErrDroneSourceCellUnavailable;

  /// No description provided for @apiErrDroneSourceCellMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Ô drone đã chọn không thuộc tủ gửi này.'**
  String get apiErrDroneSourceCellMismatch;

  /// No description provided for @apiErrDroneCellRequired.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đặt giao drone được ở ô drone.'**
  String get apiErrDroneCellRequired;

  /// No description provided for @apiErrBoxNotAvailable.
  ///
  /// In vi, this message translates to:
  /// **'Ô tủ không còn trống. Vui lòng chọn ô hoặc tủ khác.'**
  String get apiErrBoxNotAvailable;

  /// No description provided for @apiErrDroneDemoNotAllowed.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản chưa được dùng chế độ mô phỏng drone.'**
  String get apiErrDroneDemoNotAllowed;

  /// No description provided for @apiErrDroneOrderUnpaid.
  ///
  /// In vi, this message translates to:
  /// **'Đơn chưa thanh toán nên chưa thể tiếp nhận.'**
  String get apiErrDroneOrderUnpaid;

  /// No description provided for @apiErrDroneOrderStatusInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Đơn không còn ở bước cho phép thao tác này.'**
  String get apiErrDroneOrderStatusInvalid;

  /// No description provided for @apiErrDroneMissionAlreadyExists.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã có điều phối viên khác tiếp nhận.'**
  String get apiErrDroneMissionAlreadyExists;

  /// No description provided for @apiErrDroneMissionStatusInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ không còn ở bước cho phép thao tác này.'**
  String get apiErrDroneMissionStatusInvalid;

  /// No description provided for @apiErrDroneMissionNotAssignedToUser.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ điều phối viên đã tiếp nhận mới thao tác được nhiệm vụ này.'**
  String get apiErrDroneMissionNotAssignedToUser;

  /// No description provided for @apiErrDroneWrongSourceLocker.
  ///
  /// In vi, this message translates to:
  /// **'Drone được chọn không đỗ tại tủ gửi của đơn.'**
  String get apiErrDroneWrongSourceLocker;

  /// No description provided for @apiErrDroneInactive.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã ngừng hoạt động.'**
  String get apiErrDroneInactive;

  /// No description provided for @apiErrDroneNotIdle.
  ///
  /// In vi, this message translates to:
  /// **'Drone không còn sẵn sàng, hãy chọn drone khác.'**
  String get apiErrDroneNotIdle;

  /// No description provided for @apiErrDroneBatteryTooLow.
  ///
  /// In vi, this message translates to:
  /// **'Pin drone quá thấp để bay, cần sạc trước.'**
  String get apiErrDroneBatteryTooLow;

  /// No description provided for @apiErrDroneStatusConflict.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái drone vừa thay đổi, hãy tải lại và thử lại.'**
  String get apiErrDroneStatusConflict;

  /// No description provided for @apiErrDroneReservationLost.
  ///
  /// In vi, this message translates to:
  /// **'Drone không còn được giữ cho nhiệm vụ này (có thể đã báo lỗi).'**
  String get apiErrDroneReservationLost;

  /// No description provided for @apiErrDronePayloadTooHeavy.
  ///
  /// In vi, this message translates to:
  /// **'Kiện hàng vượt tải trọng cho phép của drone.'**
  String get apiErrDronePayloadTooHeavy;

  /// No description provided for @apiErrDroneLoadingNotConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Cần xác nhận nạp hàng trước khi phóng.'**
  String get apiErrDroneLoadingNotConfirmed;

  /// No description provided for @apiErrDroneSurchargeUnpaid.
  ///
  /// In vi, this message translates to:
  /// **'Kiện nặng hơn khai báo. Chờ khách trả thêm phần phí chênh rồi mới phóng được.'**
  String get apiErrDroneSurchargeUnpaid;

  /// No description provided for @apiErrDroneParcelWeightInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Khối lượng kiện hàng không hợp lệ.'**
  String get apiErrDroneParcelWeightInvalid;

  /// No description provided for @apiErrDroneAlreadyInFlight.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã cất cánh, không thể huỷ nhiệm vụ.'**
  String get apiErrDroneAlreadyInFlight;

  /// No description provided for @apiErrDroneCancelNoteRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần nhập ghi chú khi chọn lý do Khác.'**
  String get apiErrDroneCancelNoteRequired;

  /// No description provided for @apiErrDroneStageAutomated.
  ///
  /// In vi, this message translates to:
  /// **'Đơn mô phỏng tự chuyển chặng, không cần xác nhận tay.'**
  String get apiErrDroneStageAutomated;

  /// No description provided for @apiErrDroneReceiverPhoneInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại người nhận không hợp lệ.'**
  String get apiErrDroneReceiverPhoneInvalid;

  /// No description provided for @apiErrLockerInactive.
  ///
  /// In vi, this message translates to:
  /// **'Tủ đang ngừng hoạt động.'**
  String get apiErrLockerInactive;

  /// No description provided for @apiErrLandingPadUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Bãi đáp drone chưa sẵn sàng.'**
  String get apiErrLandingPadUnavailable;

  /// No description provided for @apiErrDroneOwnershipRequired.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần nhận phụ trách drone này trước.'**
  String get apiErrDroneOwnershipRequired;

  /// No description provided for @apiErrDroneAlreadyAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã có kỹ thuật viên khác phụ trách.'**
  String get apiErrDroneAlreadyAssigned;

  /// No description provided for @apiErrDroneActiveMission.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang có nhiệm vụ, chỉ được báo lỗi (FAULT).'**
  String get apiErrDroneActiveMission;

  /// No description provided for @apiErrDroneFaultReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần nhập lý do khi báo drone lỗi.'**
  String get apiErrDroneFaultReasonRequired;

  /// No description provided for @apiErrDronePaymentRequiredBeforePickup.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng thanh toán đơn drone trước khi mở tủ nhận hàng.'**
  String get apiErrDronePaymentRequiredBeforePickup;

  /// No description provided for @apiErrOrderStatusInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Đơn không còn ở trạng thái cho phép thao tác này.'**
  String get apiErrOrderStatusInvalid;

  /// No description provided for @apiErrNotSupportedUpdate.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ chức năng này. Vui lòng cập nhật hệ thống rồi thử lại.'**
  String get apiErrNotSupportedUpdate;

  /// No description provided for @apiErrForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền thực hiện thao tác này'**
  String get apiErrForbidden;

  /// No description provided for @apiErrConnection.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi kết nối máy chủ'**
  String get apiErrConnection;

  /// No description provided for @apiErrGeneric.
  ///
  /// In vi, this message translates to:
  /// **'Đã xảy ra lỗi'**
  String get apiErrGeneric;

  /// No description provided for @commonSending.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi...'**
  String get commonSending;

  /// No description provided for @commonDescription.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả'**
  String get commonDescription;

  /// No description provided for @commonNo.
  ///
  /// In vi, this message translates to:
  /// **'Không'**
  String get commonNo;

  /// No description provided for @commonOrder.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng'**
  String get commonOrder;

  /// No description provided for @commonTime.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get commonTime;

  /// No description provided for @commonMessage.
  ///
  /// In vi, this message translates to:
  /// **'Lời nhắn'**
  String get commonMessage;

  /// No description provided for @recvLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được chi tiết đơn. Vui lòng thử lại.'**
  String get recvLoadFailed;

  /// No description provided for @recvNotInList.
  ///
  /// In vi, this message translates to:
  /// **'Đơn không còn trong danh sách của bạn (có thể đã được ủy quyền cho người khác). Đang hiện thông tin đã lưu.'**
  String get recvNotInList;

  /// No description provided for @recvSummaryOnly.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ xem chi tiết đầy đủ — đang hiện thông tin tóm tắt.'**
  String get recvSummaryOnly;

  /// No description provided for @recvEmailSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi thông tin đơn{withCode} tới {email}.'**
  String recvEmailSent(Object withCode, Object email);

  /// No description provided for @recvWithCode.
  ///
  /// In vi, this message translates to:
  /// **' kèm mã mở tủ'**
  String get recvWithCode;

  /// No description provided for @recvYourEmail.
  ///
  /// In vi, this message translates to:
  /// **'email của bạn'**
  String get recvYourEmail;

  /// No description provided for @recvNoEmail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có email'**
  String get recvNoEmail;

  /// No description provided for @recvNoEmailBody.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản của bạn chưa có email để nhận thông tin đơn. Bổ sung email trong Hồ sơ rồi gửi lại.'**
  String get recvNoEmailBody;

  /// No description provided for @recvAddEmail.
  ///
  /// In vi, this message translates to:
  /// **'Bổ sung email'**
  String get recvAddEmail;

  /// No description provided for @recvDelegateDetail.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết đơn lấy hộ'**
  String get recvDelegateDetail;

  /// No description provided for @recvDetail.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết đơn nhận'**
  String get recvDetail;

  /// No description provided for @recvDelegator.
  ///
  /// In vi, this message translates to:
  /// **'Người ủy quyền'**
  String get recvDelegator;

  /// No description provided for @recvSender.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi'**
  String get recvSender;

  /// No description provided for @recvPickupCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã lấy hàng'**
  String get recvPickupCode;

  /// No description provided for @recvOpenBoxPickup.
  ///
  /// In vi, this message translates to:
  /// **'Mở {box} lấy hàng'**
  String recvOpenBoxPickup(Object box);

  /// No description provided for @recvTrackDrone.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi drone'**
  String get recvTrackDrone;

  /// No description provided for @recvSendingEmail.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi email…'**
  String get recvSendingEmail;

  /// No description provided for @recvResendEmail.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại thông tin qua email'**
  String get recvResendEmail;

  /// No description provided for @recvSenderPhone.
  ///
  /// In vi, this message translates to:
  /// **'SĐT người gửi'**
  String get recvSenderPhone;

  /// No description provided for @recvSenderEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email người gửi'**
  String get recvSenderEmail;

  /// No description provided for @recvRecipientName.
  ///
  /// In vi, this message translates to:
  /// **'Tên người nhận'**
  String get recvRecipientName;

  /// No description provided for @recvRecipientPhone.
  ///
  /// In vi, this message translates to:
  /// **'SĐT người nhận'**
  String get recvRecipientPhone;

  /// No description provided for @recvDelegatePerson.
  ///
  /// In vi, this message translates to:
  /// **'Người lấy hộ'**
  String get recvDelegatePerson;

  /// No description provided for @recvYouSuffix.
  ///
  /// In vi, this message translates to:
  /// **'{name} (bạn)'**
  String recvYouSuffix(Object name);

  /// No description provided for @recvYou.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get recvYou;

  /// No description provided for @recvDelegatePhone.
  ///
  /// In vi, this message translates to:
  /// **'SĐT lấy hộ'**
  String get recvDelegatePhone;

  /// No description provided for @recvDelegation.
  ///
  /// In vi, this message translates to:
  /// **'Ủy quyền'**
  String get recvDelegation;

  /// No description provided for @recvOwnerDelegated.
  ///
  /// In vi, this message translates to:
  /// **'Chủ đơn đã ủy quyền người khác lấy hộ'**
  String get recvOwnerDelegated;

  /// No description provided for @recvLockerAndBox.
  ///
  /// In vi, this message translates to:
  /// **'Tủ & ô'**
  String get recvLockerAndBox;

  /// No description provided for @recvReceivingLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nhận'**
  String get recvReceivingLocker;

  /// No description provided for @recvLockerCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã tủ'**
  String get recvLockerCode;

  /// No description provided for @recvBoxSize.
  ///
  /// In vi, this message translates to:
  /// **'Kích cỡ ô'**
  String get recvBoxSize;

  /// No description provided for @recvSourceAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ tủ gửi'**
  String get recvSourceAddress;

  /// No description provided for @recvSenderNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú người gửi'**
  String get recvSenderNote;

  /// No description provided for @recvPickupDeadline.
  ///
  /// In vi, this message translates to:
  /// **'Hạn lấy'**
  String get recvPickupDeadline;

  /// No description provided for @recvTimeLeft.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại'**
  String get recvTimeLeft;

  /// No description provided for @recvExpectedPickup.
  ///
  /// In vi, this message translates to:
  /// **'Dự kiến lấy'**
  String get recvExpectedPickup;

  /// No description provided for @recvCreatedAt.
  ///
  /// In vi, this message translates to:
  /// **'Tạo đơn lúc'**
  String get recvCreatedAt;

  /// No description provided for @recvCompletedAt.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất lúc'**
  String get recvCompletedAt;

  /// No description provided for @recvUpdatedAt.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật lần cuối'**
  String get recvUpdatedAt;

  /// No description provided for @recvTimeline.
  ///
  /// In vi, this message translates to:
  /// **'Dòng thời gian'**
  String get recvTimeline;

  /// No description provided for @recvDroneJourney.
  ///
  /// In vi, this message translates to:
  /// **'Hành trình drone'**
  String get recvDroneJourney;

  /// No description provided for @recvCurrentStage.
  ///
  /// In vi, this message translates to:
  /// **'Chặng hiện tại'**
  String get recvCurrentStage;

  /// No description provided for @recvEta.
  ///
  /// In vi, this message translates to:
  /// **'Dự kiến tới tủ'**
  String get recvEta;

  /// No description provided for @recvArrived.
  ///
  /// In vi, this message translates to:
  /// **'Đã tới'**
  String get recvArrived;

  /// No description provided for @recvAboutMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Khoảng {minutes} phút'**
  String recvAboutMinutes(Object minutes);

  /// No description provided for @recvIncident.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố'**
  String get recvIncident;

  /// No description provided for @recvParcelReturnedToSender.
  ///
  /// In vi, this message translates to:
  /// **'Đã trả kiện cho người gửi'**
  String get recvParcelReturnedToSender;

  /// No description provided for @recvCodeMovedToDelegate.
  ///
  /// In vi, this message translates to:
  /// **'Chủ đơn đã ủy quyền người khác lấy hộ nên mã lấy hàng không còn hiện ở đây.'**
  String get recvCodeMovedToDelegate;

  /// No description provided for @recvCredCaption.
  ///
  /// In vi, this message translates to:
  /// **'Nhập PIN hoặc quét QR tại tủ, hoặc mở ô ngay trên app'**
  String get recvCredCaption;

  /// No description provided for @recvOverdueMayCharge.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã quá hạn lấy — có thể phát sinh phí quá giờ.'**
  String get recvOverdueMayCharge;

  /// No description provided for @recvCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã hoàn tất — hàng đã được lấy.'**
  String get recvCompleted;

  /// No description provided for @recvCompletedAtTime.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã hoàn tất — hàng đã được lấy lúc {time}.'**
  String recvCompletedAtTime(Object time);

  /// No description provided for @recvCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã hủy nên không còn mã lấy hàng.'**
  String get recvCancelled;

  /// No description provided for @recvExpired.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã quá hạn lấy, ô đã được thu hồi. Vui lòng liên hệ người gửi hoặc hỗ trợ Lock.R.'**
  String get recvExpired;

  /// No description provided for @recvDroneNotReady.
  ///
  /// In vi, this message translates to:
  /// **'{stage}. Mã lấy hàng sẽ hiện khi drone đã đặt kiện vào ô tủ nhận.'**
  String recvDroneNotReady(Object stage);

  /// No description provided for @recvSenderNotDropped.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi chưa bỏ hàng vào ô. Mã lấy hàng sẽ hiện khi hàng đã nằm trong ô.'**
  String get recvSenderNotDropped;

  /// No description provided for @recvNotReady.
  ///
  /// In vi, this message translates to:
  /// **'Hàng chưa sẵn sàng. Mã lấy hàng sẽ hiện khi hàng đã nằm trong ô.'**
  String get recvNotReady;

  /// No description provided for @recvSenderPaid.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi đã thanh toán'**
  String get recvSenderPaid;

  /// No description provided for @recvRefundingSender.
  ///
  /// In vi, this message translates to:
  /// **'Đang hoàn tiền cho người gửi'**
  String get recvRefundingSender;

  /// No description provided for @recvSenderRefunded.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tiền cho người gửi'**
  String get recvSenderRefunded;

  /// No description provided for @recvSenderUnpaid.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi chưa thanh toán'**
  String get recvSenderUnpaid;

  /// No description provided for @recvOrderCodeCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép mã đơn'**
  String get recvOrderCodeCopied;

  /// No description provided for @recvCopyOrderCode.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép mã đơn'**
  String get recvCopyOrderCode;

  /// No description provided for @recvYouAreDelegate.
  ///
  /// In vi, this message translates to:
  /// **'Bạn được ủy quyền lấy hộ đơn này.'**
  String get recvYouAreDelegate;

  /// No description provided for @recvYouAreRecipient.
  ///
  /// In vi, this message translates to:
  /// **'Bạn là người nhận của đơn này.'**
  String get recvYouAreRecipient;

  /// No description provided for @recvOverdueBy.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã quá hạn lấy {duration} — lấy hàng sớm để tránh phí quá giờ.'**
  String recvOverdueBy(Object duration);

  /// No description provided for @recvNoCodeYet.
  ///
  /// In vi, this message translates to:
  /// **'Đơn chưa có mã lấy hàng — hàng có thể chưa được bỏ vào ô.'**
  String get recvNoCodeYet;

  /// No description provided for @recvBoxOpenedPickup.
  ///
  /// In vi, this message translates to:
  /// **'Tủ đã mở {box} — lấy hàng rồi đóng cửa tủ lại.'**
  String recvBoxOpenedPickup(Object box);

  /// No description provided for @recvOpenByCodeNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ mở ô bằng mã. Hãy nhập mã tại màn hình tủ.'**
  String get recvOpenByCodeNotSupported;

  /// No description provided for @recvLockerWithCode.
  ///
  /// In vi, this message translates to:
  /// **'Tủ {code}'**
  String recvLockerWithCode(Object code);

  /// No description provided for @recvSenderColon.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi:'**
  String get recvSenderColon;

  /// No description provided for @recvIncomingParcel.
  ///
  /// In vi, this message translates to:
  /// **'Hàng nhận'**
  String get recvIncomingParcel;

  /// No description provided for @recvStorageBox.
  ///
  /// In vi, this message translates to:
  /// **'Ô lưu đồ'**
  String get recvStorageBox;

  /// No description provided for @recvCodeMovedShort.
  ///
  /// In vi, this message translates to:
  /// **'Chủ đơn đã ủy quyền người khác lấy hộ nên mã lấy hàng không còn hiện ở đây.'**
  String get recvCodeMovedShort;

  /// No description provided for @recvCredCaptionShort.
  ///
  /// In vi, this message translates to:
  /// **'Nhập PIN tại tủ hoặc mở ô ngay trên app'**
  String get recvCredCaptionShort;

  /// No description provided for @recvReceived.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận hàng'**
  String get recvReceived;

  /// No description provided for @recvDelegated.
  ///
  /// In vi, this message translates to:
  /// **'Đã ủy quyền lấy hộ'**
  String get recvDelegated;

  /// No description provided for @recvOverdueHurry.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã quá hạn lấy — hãy lấy hàng sớm để tránh phát sinh thêm phí.'**
  String get recvOverdueHurry;

  /// No description provided for @recvCodeTransferred.
  ///
  /// In vi, this message translates to:
  /// **'Chủ đơn đã ủy quyền người khác lấy hộ — mã lấy hàng đã chuyển sang người lấy hộ.'**
  String get recvCodeTransferred;

  /// No description provided for @detailCantCall.
  ///
  /// In vi, this message translates to:
  /// **'Máy này không gọi điện được.'**
  String get detailCantCall;

  /// No description provided for @detailCopiedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép {label}'**
  String detailCopiedLabel(Object label);

  /// No description provided for @detailCallLabel.
  ///
  /// In vi, this message translates to:
  /// **'Gọi {label}'**
  String detailCallLabel(Object label);

  /// No description provided for @detailCopyLabel.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép {label}'**
  String detailCopyLabel(Object label);

  /// No description provided for @parcelCategory.
  ///
  /// In vi, this message translates to:
  /// **'Loại hàng'**
  String get parcelCategory;

  /// No description provided for @parcelWeight.
  ///
  /// In vi, this message translates to:
  /// **'Cân nặng'**
  String get parcelWeight;

  /// No description provided for @parcelSize.
  ///
  /// In vi, this message translates to:
  /// **'Kích thước'**
  String get parcelSize;

  /// No description provided for @parcelFragile.
  ///
  /// In vi, this message translates to:
  /// **'Hàng dễ vỡ'**
  String get parcelFragile;

  /// No description provided for @parcelFragileYes.
  ///
  /// In vi, this message translates to:
  /// **'Có — nhẹ tay'**
  String get parcelFragileYes;

  /// No description provided for @parcelDeclaredValue.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị khai báo'**
  String get parcelDeclaredValue;

  /// No description provided for @parcelNoProhibited.
  ///
  /// In vi, this message translates to:
  /// **'Cam kết không hàng cấm'**
  String get parcelNoProhibited;

  /// No description provided for @delegatePhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại người lấy hộ'**
  String get delegatePhone;

  /// No description provided for @delegateName.
  ///
  /// In vi, this message translates to:
  /// **'Tên người lấy hộ (không bắt buộc)'**
  String get delegateName;

  /// No description provided for @shareCopiedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép tin nhắn, dán vào Zalo, Messenger hoặc SMS để gửi cho người nhận.'**
  String get shareCopiedMessage;

  /// No description provided for @shareCantOpenSheet.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được bảng chia sẻ'**
  String get shareCantOpenSheet;

  /// No description provided for @shareCantOpenSms.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được ứng dụng tin nhắn'**
  String get shareCantOpenSms;

  /// No description provided for @shareTheRecipient.
  ///
  /// In vi, this message translates to:
  /// **'người nhận'**
  String get shareTheRecipient;

  /// No description provided for @shareTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã cho người nhận'**
  String get shareTitle;

  /// No description provided for @shareBody.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận nhập mã tại màn hình tủ để mở ô. Gửi tin nhắn soạn sẵn cho {who} qua Zalo, Messenger hoặc SMS.'**
  String shareBody(Object who);

  /// No description provided for @shareButton.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ mã cho người nhận'**
  String get shareButton;

  /// No description provided for @shareSms.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn SMS'**
  String get shareSms;

  /// No description provided for @shareCopyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép tin nhắn'**
  String get shareCopyMessage;

  /// No description provided for @shareMsgLocker.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có kiện hàng gửi tới tủ {where}.'**
  String shareMsgLocker(Object where);

  /// No description provided for @shareMsgDrone.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có kiện hàng giao bằng drone đang chờ tại tủ {where}.'**
  String shareMsgDrone(Object where);

  /// No description provided for @shareMsgBox.
  ///
  /// In vi, this message translates to:
  /// **'Ô số {number}.'**
  String shareMsgBox(Object number);

  /// No description provided for @shareMsgCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã lấy hàng: {code}.'**
  String shareMsgCode(Object code);

  /// No description provided for @shareMsgDeadline.
  ///
  /// In vi, this message translates to:
  /// **'Hạn lấy: {deadline}.'**
  String shareMsgDeadline(Object deadline);

  /// No description provided for @shareMsgHowTo.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã tại màn hình tủ (kiosk) để mở ô.'**
  String get shareMsgHowTo;

  /// No description provided for @timelineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử trạng thái'**
  String get timelineTitle;

  /// No description provided for @timelineLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được lịch sử trạng thái.'**
  String get timelineLoadFailed;

  /// No description provided for @timelineEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có chuyển trạng thái nào.'**
  String get timelineEmpty;

  /// No description provided for @timelineFrom.
  ///
  /// In vi, this message translates to:
  /// **'Từ {status}'**
  String timelineFrom(Object status);

  /// No description provided for @pickerNoLockers.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tủ khả dụng'**
  String get pickerNoLockers;

  /// No description provided for @pickerTapToChange.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để chọn tủ khác'**
  String get pickerTapToChange;

  /// No description provided for @pickerUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Tạm không khả dụng: {reason}'**
  String pickerUnavailable(Object reason);

  /// No description provided for @payTransferAmount.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán chuyển khoản · {amount}'**
  String payTransferAmount(Object amount);

  /// No description provided for @payScanAnyBank.
  ///
  /// In vi, this message translates to:
  /// **'Quét mã bằng app ngân hàng bất kỳ hoặc mở thẳng app ngân hàng.'**
  String get payScanAnyBank;

  /// No description provided for @svcRentSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Thuê ô theo giờ, PIN dùng nhiều lần'**
  String get svcRentSubtitle;

  /// No description provided for @svcSendSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ hàng vào ô, gửi PIN cho người nhận'**
  String get svcSendSubtitle;

  /// No description provided for @qrEnterLockerCode.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mã tủ.'**
  String get qrEnterLockerCode;

  /// No description provided for @qrThisLocker.
  ///
  /// In vi, this message translates to:
  /// **'tủ này'**
  String get qrThisLocker;

  /// No description provided for @qrLockerCodeMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Mã tủ không khớp với {locker}.'**
  String qrLockerCodeMismatch(Object locker);

  /// No description provided for @qrEnterLockerCodeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã tủ'**
  String get qrEnterLockerCodeTitle;

  /// No description provided for @qrLockerCodeHint.
  ///
  /// In vi, this message translates to:
  /// **'Mã in trên thân tủ'**
  String get qrLockerCodeHint;

  /// No description provided for @qrCodeMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Mã QR không khớp với {locker}.\nVui lòng quét đúng mã QR dán trên thân tủ.'**
  String qrCodeMismatch(Object locker);

  /// No description provided for @qrLockerBoxGeneric.
  ///
  /// In vi, this message translates to:
  /// **'ô tủ'**
  String get qrLockerBoxGeneric;

  /// No description provided for @qrScanToOpen.
  ///
  /// In vi, this message translates to:
  /// **'Quét mở {box}'**
  String qrScanToOpen(Object box);

  /// No description provided for @qrLockerCodeValue.
  ///
  /// In vi, this message translates to:
  /// **'Mã tủ: {code}'**
  String qrLockerCodeValue(Object code);

  /// No description provided for @qrPointCamera.
  ///
  /// In vi, this message translates to:
  /// **'Hướng camera về phía tem mã QR dán trên mặt tủ để xác thực bạn đang đứng tại tủ.'**
  String get qrPointCamera;

  /// No description provided for @qrCantScan.
  ///
  /// In vi, this message translates to:
  /// **'Không quét được? Nhập mã tủ'**
  String get qrCantScan;

  /// No description provided for @secondsValue.
  ///
  /// In vi, this message translates to:
  /// **'{seconds} giây'**
  String secondsValue(Object seconds);

  /// No description provided for @durDays.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày'**
  String durDays(int days);

  /// No description provided for @durDaysHoursLong.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày {hours} giờ'**
  String durDaysHoursLong(Object days, Object hours);

  /// No description provided for @durHours.
  ///
  /// In vi, this message translates to:
  /// **'{hours} giờ'**
  String durHours(int hours);

  /// No description provided for @durHoursMinutesLong.
  ///
  /// In vi, this message translates to:
  /// **'{hours} giờ {minutes} phút'**
  String durHoursMinutesLong(Object hours, Object minutes);

  /// No description provided for @durMinutesSeconds.
  ///
  /// In vi, this message translates to:
  /// **'{minutes} phút {seconds} giây'**
  String durMinutesSeconds(Object minutes, Object seconds);

  /// No description provided for @incStReported.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận'**
  String get incStReported;

  /// No description provided for @incStEvidencePending.
  ///
  /// In vi, this message translates to:
  /// **'Đang thu thập bằng chứng'**
  String get incStEvidencePending;

  /// No description provided for @incStInvestigating.
  ///
  /// In vi, this message translates to:
  /// **'Đang điều tra'**
  String get incStInvestigating;

  /// No description provided for @incStRecoveryInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang thu hồi kiện'**
  String get incStRecoveryInProgress;

  /// No description provided for @incStAwaitingAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Chờ quản trị viên xem xét'**
  String get incStAwaitingAdmin;

  /// No description provided for @incStResolutionProposed.
  ///
  /// In vi, this message translates to:
  /// **'Đã có phương án xử lý'**
  String get incStResolutionProposed;

  /// No description provided for @incStAwaitingCustomer.
  ///
  /// In vi, this message translates to:
  /// **'Chờ bạn phản hồi phương án'**
  String get incStAwaitingCustomer;

  /// No description provided for @incStResolutionInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang thực hiện phương án'**
  String get incStResolutionInProgress;

  /// No description provided for @incStDisputed.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem xét lại theo yêu cầu'**
  String get incStDisputed;

  /// No description provided for @incStResolved.
  ///
  /// In vi, this message translates to:
  /// **'Đã xử lý xong'**
  String get incStResolved;

  /// No description provided for @incStClosed.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng'**
  String get incStClosed;

  /// No description provided for @incStManual.
  ///
  /// In vi, this message translates to:
  /// **'Nhân viên đang xử lý trực tiếp'**
  String get incStManual;

  /// No description provided for @recStOpen.
  ///
  /// In vi, this message translates to:
  /// **'Mới mở'**
  String get recStOpen;

  /// No description provided for @recStAwaitingAssignment.
  ///
  /// In vi, this message translates to:
  /// **'Chờ phân công người thu hồi'**
  String get recStAwaitingAssignment;

  /// No description provided for @recStOffered.
  ///
  /// In vi, this message translates to:
  /// **'Đã báo KTV quanh vùng — chờ nhận việc'**
  String get recStOffered;

  /// No description provided for @recStAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Đã phân công'**
  String get recStAssigned;

  /// No description provided for @recStAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Nhân viên đã nhận việc'**
  String get recStAccepted;

  /// No description provided for @recStSearching.
  ///
  /// In vi, this message translates to:
  /// **'Đang tìm kiện'**
  String get recStSearching;

  /// No description provided for @recStFound.
  ///
  /// In vi, this message translates to:
  /// **'Đã tìm thấy kiện'**
  String get recStFound;

  /// No description provided for @recStNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tìm thấy kiện'**
  String get recStNotFound;

  /// No description provided for @recStRecovered.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu hồi kiện'**
  String get recStRecovered;

  /// No description provided for @recStSubmitted.
  ///
  /// In vi, this message translates to:
  /// **'Đã báo kết quả thu hồi'**
  String get recStSubmitted;

  /// No description provided for @recStVerified.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác minh kết quả'**
  String get recStVerified;

  /// No description provided for @recStClosed.
  ///
  /// In vi, this message translates to:
  /// **'Đã bàn giao kiện về kho'**
  String get recStClosed;

  /// No description provided for @recStCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã huỷ'**
  String get recStCancelled;

  /// No description provided for @parStInTransit.
  ///
  /// In vi, this message translates to:
  /// **'Đang vận chuyển'**
  String get parStInTransit;

  /// No description provided for @parStDropReported.
  ///
  /// In vi, this message translates to:
  /// **'Đã báo rơi'**
  String get parStDropReported;

  /// No description provided for @parStRecoveryPending.
  ///
  /// In vi, this message translates to:
  /// **'Chờ thu hồi'**
  String get parStRecoveryPending;

  /// No description provided for @parStFound.
  ///
  /// In vi, this message translates to:
  /// **'Đã tìm thấy'**
  String get parStFound;

  /// No description provided for @parStRecovered.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu hồi'**
  String get parStRecovered;

  /// No description provided for @parStDamaged.
  ///
  /// In vi, this message translates to:
  /// **'Bị hư hỏng'**
  String get parStDamaged;

  /// No description provided for @parStLost.
  ///
  /// In vi, this message translates to:
  /// **'Thất lạc'**
  String get parStLost;

  /// No description provided for @parStReturnedToHub.
  ///
  /// In vi, this message translates to:
  /// **'Đã về kho Lock.R'**
  String get parStReturnedToHub;

  /// No description provided for @parStRedeliveryPending.
  ///
  /// In vi, this message translates to:
  /// **'Chờ giao lại'**
  String get parStRedeliveryPending;

  /// No description provided for @parStRedelivered.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao lại'**
  String get parStRedelivered;

  /// No description provided for @parStCompensated.
  ///
  /// In vi, this message translates to:
  /// **'Đã bồi thường'**
  String get parStCompensated;

  /// No description provided for @incEvReported.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận kiện rơi khỏi drone'**
  String get incEvReported;

  /// No description provided for @incEvStallDetected.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống phát hiện drone dừng bất thường'**
  String get incEvStallDetected;

  /// No description provided for @incEvRecoveryOffered.
  ///
  /// In vi, this message translates to:
  /// **'Báo việc cho KTV quanh vùng'**
  String get incEvRecoveryOffered;

  /// No description provided for @incEvRecoveryNoCandidates.
  ///
  /// In vi, this message translates to:
  /// **'Không có KTV trong bán kính — chờ admin phân công'**
  String get incEvRecoveryNoCandidates;

  /// No description provided for @incEvRecoveryClaimed.
  ///
  /// In vi, this message translates to:
  /// **'KTV đã nhận việc'**
  String get incEvRecoveryClaimed;

  /// No description provided for @incEvRecoveryAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Phân công người thu hồi kiện'**
  String get incEvRecoveryAssigned;

  /// No description provided for @incEvRecoveryAccept.
  ///
  /// In vi, this message translates to:
  /// **'Nhân viên nhận việc thu hồi'**
  String get incEvRecoveryAccept;

  /// No description provided for @incEvRecoverySearching.
  ///
  /// In vi, this message translates to:
  /// **'Nhân viên bắt đầu tìm kiện'**
  String get incEvRecoverySearching;

  /// No description provided for @incEvReturnFlightConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã về trạm'**
  String get incEvReturnFlightConfirmed;

  /// No description provided for @incEvRecoverySubmitted.
  ///
  /// In vi, this message translates to:
  /// **'Báo kết quả thu hồi'**
  String get incEvRecoverySubmitted;

  /// No description provided for @incEvRecoveryVerified.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh kết quả thu hồi'**
  String get incEvRecoveryVerified;

  /// No description provided for @incEvStationDispatched.
  ///
  /// In vi, this message translates to:
  /// **'Kiện được điều phối về trạm bay để giao lại'**
  String get incEvStationDispatched;

  /// No description provided for @incEvStationUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Đang điều phối trạm nhận kiện'**
  String get incEvStationUnavailable;

  /// No description provided for @incEvReturnedToHub.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đã về kho Lock.R'**
  String get incEvReturnedToHub;

  /// No description provided for @incEvResolutionProposed.
  ///
  /// In vi, this message translates to:
  /// **'Lock.R đề xuất phương án'**
  String get incEvResolutionProposed;

  /// No description provided for @incEvCustomerAccept.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đồng ý phương án'**
  String get incEvCustomerAccept;

  /// No description provided for @incEvCustomerReview.
  ///
  /// In vi, this message translates to:
  /// **'Bạn yêu cầu xem xét lại'**
  String get incEvCustomerReview;

  /// No description provided for @incEvReturnFlightUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật chuyến bay về trạm'**
  String get incEvReturnFlightUpdated;

  /// No description provided for @incEvRedeliveryRequested.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo đơn giao lại'**
  String get incEvRedeliveryRequested;

  /// No description provided for @incEvRedeliveryUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tạo được đơn giao lại — nhân viên sẽ liên hệ'**
  String get incEvRedeliveryUnavailable;

  /// No description provided for @incEvRedeliveryCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao lại thành công'**
  String get incEvRedeliveryCompleted;

  /// No description provided for @incEvCompensationSubmitted.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi yêu cầu chi bồi thường'**
  String get incEvCompensationSubmitted;

  /// No description provided for @incEvCompensationPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đã chi bồi thường'**
  String get incEvCompensationPaid;

  /// No description provided for @incEvCompensationFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chi bồi thường chưa thành công'**
  String get incEvCompensationFailed;

  /// No description provided for @incEvResolved.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất xử lý sự cố'**
  String get incEvResolved;

  /// No description provided for @resFreeRedelivery.
  ///
  /// In vi, this message translates to:
  /// **'Giao lại miễn phí'**
  String get resFreeRedelivery;

  /// No description provided for @resRedeliveryPartial.
  ///
  /// In vi, this message translates to:
  /// **'Giao lại kèm bồi thường một phần'**
  String get resRedeliveryPartial;

  /// No description provided for @resCompensationOnly.
  ///
  /// In vi, this message translates to:
  /// **'Bồi thường'**
  String get resCompensationOnly;

  /// No description provided for @resManual.
  ///
  /// In vi, this message translates to:
  /// **'Thỏa thuận riêng'**
  String get resManual;

  /// No description provided for @condIntact.
  ///
  /// In vi, this message translates to:
  /// **'còn nguyên vẹn'**
  String get condIntact;

  /// No description provided for @condMinor.
  ///
  /// In vi, this message translates to:
  /// **'hư hại nhẹ'**
  String get condMinor;

  /// No description provided for @condMajor.
  ///
  /// In vi, this message translates to:
  /// **'hư hại nặng'**
  String get condMajor;

  /// No description provided for @condUnusable.
  ///
  /// In vi, this message translates to:
  /// **'không thể sử dụng'**
  String get condUnusable;

  /// No description provided for @propAwaiting.
  ///
  /// In vi, this message translates to:
  /// **'Chờ bạn phản hồi'**
  String get propAwaiting;

  /// No description provided for @propAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã đồng ý'**
  String get propAccepted;

  /// No description provided for @propDisputed.
  ///
  /// In vi, this message translates to:
  /// **'Đã yêu cầu xem xét lại'**
  String get propDisputed;

  /// No description provided for @propSuperseded.
  ///
  /// In vi, this message translates to:
  /// **'Đã thay bằng phương án mới'**
  String get propSuperseded;

  /// No description provided for @incEvRecoveryUpdate.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật thu hồi kiện'**
  String get incEvRecoveryUpdate;

  /// No description provided for @incEvCompensationUpdate.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật bồi thường'**
  String get incEvCompensationUpdate;

  /// No description provided for @incEvRedeliveryUpdate.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật giao lại'**
  String get incEvRedeliveryUpdate;

  /// No description provided for @msNotInit.
  ///
  /// In vi, this message translates to:
  /// **'Chưa khởi tạo'**
  String get msNotInit;

  /// No description provided for @msAwaitingLoading.
  ///
  /// In vi, this message translates to:
  /// **'Chờ nạp hàng'**
  String get msAwaitingLoading;

  /// No description provided for @msReadyToLaunch.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng phóng'**
  String get msReadyToLaunch;

  /// No description provided for @msLaunching.
  ///
  /// In vi, this message translates to:
  /// **'Đang khởi phóng'**
  String get msLaunching;

  /// No description provided for @msDeparted.
  ///
  /// In vi, this message translates to:
  /// **'Đã rời trạm'**
  String get msDeparted;

  /// No description provided for @msEnRoute.
  ///
  /// In vi, this message translates to:
  /// **'Đang bay'**
  String get msEnRoute;

  /// No description provided for @msApproaching.
  ///
  /// In vi, this message translates to:
  /// **'Sắp tới tủ nhận'**
  String get msApproaching;

  /// No description provided for @msArrived.
  ///
  /// In vi, this message translates to:
  /// **'Đã tới tủ nhận'**
  String get msArrived;

  /// No description provided for @msDeposited.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi hàng vào ô'**
  String get msDeposited;

  /// No description provided for @msFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chuyến bay thất bại'**
  String get msFailed;

  /// No description provided for @msDropReported.
  ///
  /// In vi, this message translates to:
  /// **'Dừng do sự cố rơi kiện'**
  String get msDropReported;

  /// No description provided for @dosAwaitingDispatch.
  ///
  /// In vi, this message translates to:
  /// **'Đang giao bằng drone'**
  String get dosAwaitingDispatch;

  /// No description provided for @dosStoring.
  ///
  /// In vi, this message translates to:
  /// **'Hàng đang trong tủ nhận'**
  String get dosStoring;

  /// No description provided for @dosExpired.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn nhận'**
  String get dosExpired;

  /// No description provided for @cancelWeather.
  ///
  /// In vi, this message translates to:
  /// **'Thời tiết xấu'**
  String get cancelWeather;

  /// No description provided for @cancelDroneFault.
  ///
  /// In vi, this message translates to:
  /// **'Drone lỗi'**
  String get cancelDroneFault;

  /// No description provided for @cancelPadNotReady.
  ///
  /// In vi, this message translates to:
  /// **'Bãi đáp không sẵn sàng'**
  String get cancelPadNotReady;

  /// No description provided for @cancelOperational.
  ///
  /// In vi, this message translates to:
  /// **'Lý do vận hành'**
  String get cancelOperational;

  /// No description provided for @cancelOther.
  ///
  /// In vi, this message translates to:
  /// **'Lý do khác'**
  String get cancelOther;

  /// No description provided for @cancelReasonCode.
  ///
  /// In vi, this message translates to:
  /// **'Lý do #{code}'**
  String cancelReasonCode(Object code);

  /// No description provided for @modeDemo.
  ///
  /// In vi, this message translates to:
  /// **'Mô phỏng (DEMO)'**
  String get modeDemo;

  /// No description provided for @modeStandard.
  ///
  /// In vi, this message translates to:
  /// **'Drone thật'**
  String get modeStandard;

  /// No description provided for @stgTitleAwaitingTech.
  ///
  /// In vi, this message translates to:
  /// **'Chờ kỹ thuật viên nhận lấy hàng'**
  String get stgTitleAwaitingTech;

  /// No description provided for @stgTitleTechOnWay.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên đang tới lấy hàng'**
  String get stgTitleTechOnWay;

  /// No description provided for @stgTitlePickedUp.
  ///
  /// In vi, this message translates to:
  /// **'Đã lấy hàng, đang mang tới drone'**
  String get stgTitlePickedUp;

  /// No description provided for @stgTitleLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang nạp hàng lên drone'**
  String get stgTitleLoading;

  /// No description provided for @stgTitleLaunching.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang khởi phóng'**
  String get stgTitleLaunching;

  /// No description provided for @stgTitleDeparted.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã rời trạm'**
  String get stgTitleDeparted;

  /// No description provided for @stgTitleEnRoute.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang trên đường'**
  String get stgTitleEnRoute;

  /// No description provided for @stgTitleApproaching.
  ///
  /// In vi, this message translates to:
  /// **'Drone sắp đến'**
  String get stgTitleApproaching;

  /// No description provided for @stgTitleArrived.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã đến tủ'**
  String get stgTitleArrived;

  /// No description provided for @stgTitleReady.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng nhận hàng'**
  String get stgTitleReady;

  /// No description provided for @stgTitleDelayed.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng bị chậm'**
  String get stgTitleDelayed;

  /// No description provided for @stgTitleFailed.
  ///
  /// In vi, this message translates to:
  /// **'Giao không hoàn tất'**
  String get stgTitleFailed;

  /// No description provided for @stgTitleDrop.
  ///
  /// In vi, this message translates to:
  /// **'Kiện hàng gặp sự cố rơi'**
  String get stgTitleDrop;

  /// No description provided for @stgTitleCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đơn drone đã huỷ'**
  String get stgTitleCancelled;

  /// No description provided for @stgTitleReceived.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận hàng'**
  String get stgTitleReceived;

  /// No description provided for @stgTitleExpired.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn nhận hàng'**
  String get stgTitleExpired;

  /// No description provided for @stgTitleUpdate.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật đơn hàng'**
  String get stgTitleUpdate;

  /// No description provided for @stgDescAwaitingTech.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi thanh toán, hệ thống tìm kỹ thuật viên drone rảnh gần bạn nhất'**
  String get stgDescAwaitingTech;

  /// No description provided for @stgDescTechOnWay.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên đang tới điểm lấy hàng, chuẩn bị kiện và mã lấy hàng'**
  String get stgDescTechOnWay;

  /// No description provided for @stgDescPickedUp.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đang được mang tới drone để nạp trực tiếp; không bỏ vào ô tủ bay'**
  String get stgDescPickedUp;

  /// No description provided for @stgDescLoading.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã được gán, kỹ thuật viên đang cân và nạp kiện'**
  String get stgDescLoading;

  /// No description provided for @stgDescLaunching.
  ///
  /// In vi, this message translates to:
  /// **'Đội bay đang thực hiện quy trình khởi phóng'**
  String get stgDescLaunching;

  /// No description provided for @stgDescDeparted.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã cất cánh khỏi trạm nguồn'**
  String get stgDescDeparted;

  /// No description provided for @stgDescEnRoute.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang bay tới tủ nhận'**
  String get stgDescEnRoute;

  /// No description provided for @stgDescEnRouteEta.
  ///
  /// In vi, this message translates to:
  /// **'Drone dự kiến đến trong {eta}'**
  String stgDescEnRouteEta(Object eta);

  /// No description provided for @stgDescApproaching.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang tiếp cận tủ nhận của bạn'**
  String get stgDescApproaching;

  /// No description provided for @stgDescArrived.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã đến và đang gửi kiện hàng vào tủ'**
  String get stgDescArrived;

  /// No description provided for @stgDescReady.
  ///
  /// In vi, this message translates to:
  /// **'Kiện hàng đã nằm trong tủ nhận, dùng mã PIN/QR của đơn để mở ô'**
  String get stgDescReady;

  /// No description provided for @stgTitleReadySender.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đã vào tủ nhận'**
  String get stgTitleReadySender;

  /// No description provided for @stgDescApproachingSender.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang tiếp cận tủ nhận'**
  String get stgDescApproachingSender;

  /// No description provided for @stgDescReadySender.
  ///
  /// In vi, this message translates to:
  /// **'Kiện hàng đã nằm trong ô tủ nhận. Mã lấy hàng đã gửi cho người nhận.'**
  String get stgDescReadySender;

  /// No description provided for @stgDescDelayed.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đang bị chậm so với dự kiến'**
  String get stgDescDelayed;

  /// No description provided for @stgDescDelayedEta.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đang bị chậm, dự kiến tới {eta}'**
  String stgDescDelayedEta(Object eta);

  /// No description provided for @stgDescFailed.
  ///
  /// In vi, this message translates to:
  /// **'Đơn giao không hoàn tất'**
  String get stgDescFailed;

  /// No description provided for @stgDescDrop.
  ///
  /// In vi, this message translates to:
  /// **'Kiện được báo rơi khỏi drone trong chuyến bay. Tiến trình thu hồi và phương án xử lý xem ở thẻ sự cố của đơn.'**
  String get stgDescDrop;

  /// No description provided for @stgDescCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã dừng trước khi drone cất cánh'**
  String get stgDescCancelled;

  /// No description provided for @stgDescReceived.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận đã lấy kiện hàng khỏi tủ'**
  String get stgDescReceived;

  /// No description provided for @stgDescExpired.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn lấy tại tủ — đồ được mang về quầy để nhận lại'**
  String get stgDescExpired;

  /// No description provided for @stgDescUpdate.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng của bạn có cập nhật mới'**
  String get stgDescUpdate;

  /// No description provided for @droneNoWeatherData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu thời tiết.'**
  String get droneNoWeatherData;

  /// No description provided for @failWeather.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng bay do thời tiết hoặc lệnh điều hành'**
  String get failWeather;

  /// No description provided for @failWeatherUnsafe.
  ///
  /// In vi, this message translates to:
  /// **'Thời tiết tuyến bay không an toàn'**
  String get failWeatherUnsafe;

  /// No description provided for @failStationSuspended.
  ///
  /// In vi, this message translates to:
  /// **'Trạm bay đang tạm dừng'**
  String get failStationSuspended;

  /// No description provided for @failDroneFault.
  ///
  /// In vi, this message translates to:
  /// **'Drone gặp sự cố'**
  String get failDroneFault;

  /// No description provided for @failNoDrone.
  ///
  /// In vi, this message translates to:
  /// **'Tủ gửi không còn drone sẵn sàng'**
  String get failNoDrone;

  /// No description provided for @failSourceLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ gửi gặp sự cố'**
  String get failSourceLocker;

  /// No description provided for @failDestinationLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nhận gặp sự cố'**
  String get failDestinationLocker;

  /// No description provided for @failLandingPad.
  ///
  /// In vi, this message translates to:
  /// **'Bãi đáp drone không sẵn sàng'**
  String get failLandingPad;

  /// No description provided for @failNoTechnician.
  ///
  /// In vi, this message translates to:
  /// **'Không có kỹ thuật viên nhận lấy hàng'**
  String get failNoTechnician;

  /// No description provided for @failLaunchOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn phóng drone sau khi lấy hàng'**
  String get failLaunchOverdue;

  /// No description provided for @failCustomerAbsent.
  ///
  /// In vi, this message translates to:
  /// **'Không gặp được người gửi tại điểm lấy hàng'**
  String get failCustomerAbsent;

  /// No description provided for @failParcelRejected.
  ///
  /// In vi, this message translates to:
  /// **'Kiện hàng không đúng khai báo'**
  String get failParcelRejected;

  /// No description provided for @failAddressNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy địa chỉ lấy hàng'**
  String get failAddressNotFound;

  /// No description provided for @failFlightIncident.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố trong lúc bay'**
  String get failFlightIncident;

  /// No description provided for @failShortCustomerAbsent.
  ///
  /// In vi, this message translates to:
  /// **'Không gặp được người gửi'**
  String get failShortCustomerAbsent;

  /// No description provided for @failShortParcelRejected.
  ///
  /// In vi, this message translates to:
  /// **'Kiện không đúng khai báo'**
  String get failShortParcelRejected;

  /// No description provided for @failShortAddressNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy địa chỉ'**
  String get failShortAddressNotFound;

  /// No description provided for @failShortNoDrone.
  ///
  /// In vi, this message translates to:
  /// **'Không còn drone'**
  String get failShortNoDrone;

  /// No description provided for @failShortSourceLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ gửi lỗi'**
  String get failShortSourceLocker;

  /// No description provided for @failShortDestinationLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nhận lỗi'**
  String get failShortDestinationLocker;

  /// No description provided for @failShortFlightIncident.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố lúc bay'**
  String get failShortFlightIncident;

  /// No description provided for @catDocument.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu'**
  String get catDocument;

  /// No description provided for @catFood.
  ///
  /// In vi, this message translates to:
  /// **'Đồ ăn'**
  String get catFood;

  /// No description provided for @catClothing.
  ///
  /// In vi, this message translates to:
  /// **'Quần áo'**
  String get catClothing;

  /// No description provided for @catElectronics.
  ///
  /// In vi, this message translates to:
  /// **'Điện tử'**
  String get catElectronics;

  /// No description provided for @catCosmetics.
  ///
  /// In vi, this message translates to:
  /// **'Mỹ phẩm'**
  String get catCosmetics;

  /// No description provided for @heldSourceBox.
  ///
  /// In vi, this message translates to:
  /// **'Còn trong ô gửi'**
  String get heldSourceBox;

  /// No description provided for @heldFlightTeam.
  ///
  /// In vi, this message translates to:
  /// **'Đội bay đang giữ'**
  String get heldFlightTeam;

  /// No description provided for @blockDisconnected.
  ///
  /// In vi, this message translates to:
  /// **'mất kết nối'**
  String get blockDisconnected;

  /// No description provided for @blockMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'đang bảo trì'**
  String get blockMaintenance;

  /// No description provided for @blockSuspended.
  ///
  /// In vi, this message translates to:
  /// **'tạm ngưng'**
  String get blockSuspended;

  /// No description provided for @blockNoTechnician.
  ///
  /// In vi, this message translates to:
  /// **'chưa có kỹ thuật viên phụ trách — tạm ngưng nhận đơn'**
  String get blockNoTechnician;

  /// No description provided for @blockNoPad.
  ///
  /// In vi, this message translates to:
  /// **'chưa có bãi đáp drone'**
  String get blockNoPad;

  /// No description provided for @blockPadMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'bãi đáp đang bảo trì'**
  String get blockPadMaintenance;

  /// No description provided for @blockPadFault.
  ///
  /// In vi, this message translates to:
  /// **'bãi đáp đang lỗi'**
  String get blockPadFault;

  /// No description provided for @droneErrOwnerOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ người đặt đơn mới thực hiện được thao tác này.'**
  String get droneErrOwnerOnly;

  /// No description provided for @droneErrNotYourIncident.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố này không thuộc đơn của bạn.'**
  String get droneErrNotYourIncident;

  /// No description provided for @droneErrNoReview.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách của đơn không cho yêu cầu xem xét lại phương án.'**
  String get droneErrNoReview;

  /// No description provided for @droneErrAlreadyResponded.
  ///
  /// In vi, this message translates to:
  /// **'Phương án này đã được phản hồi. Vui lòng tải lại.'**
  String get droneErrAlreadyResponded;

  /// No description provided for @droneErrNoProposal.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có phương án nào chờ bạn phản hồi.'**
  String get droneErrNoProposal;

  /// No description provided for @droneErrInvalidChoice.
  ///
  /// In vi, this message translates to:
  /// **'Lựa chọn không hợp lệ.'**
  String get droneErrInvalidChoice;

  /// No description provided for @droneErrRecipientLookup.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tra được thông tin người nhận. Vui lòng thử lại sau.'**
  String get droneErrRecipientLookup;

  /// No description provided for @droneNoPermission.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền xem đơn drone này. Chỉ người đặt và người nhận theo dõi được đơn.'**
  String get droneNoPermission;

  /// No description provided for @droneStatusLoadFailedRetrying.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được trạng thái giao hàng. Đang thử lại...'**
  String get droneStatusLoadFailedRetrying;

  /// No description provided for @dronePickupCodeNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ tra mã nhận hàng trong ứng dụng. Hãy dùng mã PIN đã gửi qua thông báo, email hoặc SMS.'**
  String get dronePickupCodeNotSupported;

  /// No description provided for @droneTrackingDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Tính năng theo dõi giao drone đang tạm tắt.'**
  String get droneTrackingDisabled;

  /// No description provided for @droneStatusLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được trạng thái giao hàng.'**
  String get droneStatusLoadFailed;

  /// No description provided for @ddTlPayment.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán'**
  String get ddTlPayment;

  /// No description provided for @ddTlParcelDropped.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ kiện vào ô gửi'**
  String get ddTlParcelDropped;

  /// No description provided for @ddTlHomePickup.
  ///
  /// In vi, this message translates to:
  /// **'Lấy hàng tại nhà người gửi'**
  String get ddTlHomePickup;

  /// No description provided for @ddTlLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Nạp hàng lên drone'**
  String get ddTlLoaded;

  /// No description provided for @ddTlReady.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng phóng'**
  String get ddTlReady;

  /// No description provided for @ddTlCodeSent.
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã cho người nhận'**
  String get ddTlCodeSent;

  /// No description provided for @ddTlPickupDeadline.
  ///
  /// In vi, this message translates to:
  /// **'Hạn nhận hàng'**
  String get ddTlPickupDeadline;

  /// No description provided for @ddTlReceived.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận lấy hàng'**
  String get ddTlReceived;

  /// No description provided for @ddProgress.
  ///
  /// In vi, this message translates to:
  /// **'Tiến trình giao hàng'**
  String get ddProgress;

  /// No description provided for @ddClosedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn drone đã đóng'**
  String get ddClosedTitle;

  /// No description provided for @ddClosedBody.
  ///
  /// In vi, this message translates to:
  /// **'Chuyến bay không hoàn tất nên đơn này đã đóng; phương án xử lý xem ở phần sự cố của đơn.'**
  String get ddClosedBody;

  /// No description provided for @ddAwaitingPaymentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chờ thanh toán'**
  String get ddAwaitingPaymentTitle;

  /// No description provided for @ddAwaitingPaymentBody.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán xong hệ thống mới tìm kỹ thuật viên drone tới lấy hàng'**
  String get ddAwaitingPaymentBody;

  /// No description provided for @ddAwaitingTeamTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chờ đội bay tiếp nhận'**
  String get ddAwaitingTeamTitle;

  /// No description provided for @ddAwaitingTeamBody.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đã sẵn sàng tại trạm Lock.R, chờ kỹ thuật viên drone nạp hàng và phóng'**
  String get ddAwaitingTeamBody;

  /// No description provided for @ddReadyBody.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đã được nạp và niêm phong trên drone, chờ đội bay phóng'**
  String get ddReadyBody;

  /// No description provided for @ddAboutMinutesLeft.
  ///
  /// In vi, this message translates to:
  /// **'Còn khoảng {minutes} phút'**
  String ddAboutMinutesLeft(Object minutes);

  /// No description provided for @ddSince.
  ///
  /// In vi, this message translates to:
  /// **'Từ {time}'**
  String ddSince(Object time);

  /// No description provided for @ddOverdueAt.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng đã quá hạn lấy lúc {deadline}. {policy}'**
  String ddOverdueAt(Object deadline, Object policy);

  /// No description provided for @ddPickupDeadline.
  ///
  /// In vi, this message translates to:
  /// **'Hạn người nhận lấy hàng: {deadline} (lưu trữ {hours} giờ).'**
  String ddPickupDeadline(Object deadline, Object hours);

  /// No description provided for @ddFlightIncompleteClosed.
  ///
  /// In vi, this message translates to:
  /// **'Chuyến bay không hoàn tất nên đơn này đã đóng. Phương án xử lý (giao lại hoặc bồi thường) xem ở phần sự cố của đơn.'**
  String get ddFlightIncompleteClosed;

  /// No description provided for @ddUnpaidSearch.
  ///
  /// In vi, this message translates to:
  /// **'Đơn chưa thanh toán. Thanh toán xong hệ thống mới bắt đầu tìm kỹ thuật viên drone tới lấy hàng.'**
  String get ddUnpaidSearch;

  /// No description provided for @ddAt.
  ///
  /// In vi, this message translates to:
  /// **'Lúc: {time}'**
  String ddAt(Object time);

  /// No description provided for @ddReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do: {reason}'**
  String ddReason(Object reason);

  /// No description provided for @ddNoteValue.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú: {note}'**
  String ddNoteValue(Object note);

  /// No description provided for @ddTicket.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu sự cố: #{id}'**
  String ddTicket(Object id);

  /// No description provided for @ddParcelWithSender.
  ///
  /// In vi, this message translates to:
  /// **'Kiện hàng chưa được lấy, vẫn ở chỗ người gửi.'**
  String get ddParcelWithSender;

  /// No description provided for @ddRefundRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu hoàn tiền đã được ghi nhận. Admin sẽ chuyển khoản về tài khoản ngân hàng của người đặt.'**
  String get ddRefundRecorded;

  /// No description provided for @ddRefundDone.
  ///
  /// In vi, this message translates to:
  /// **'Tiền đã được chuyển khoản hoàn cho người đặt.'**
  String get ddRefundDone;

  /// No description provided for @ddRefundByIncident.
  ///
  /// In vi, this message translates to:
  /// **'Khoản đã trả được xử lý theo phương án sự cố: giao lại miễn phí hoặc bồi thường chuyển khoản về tài khoản ngân hàng đã liên kết.'**
  String get ddRefundByIncident;

  /// No description provided for @ddRefundNotRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận được yêu cầu hoàn tiền — vui lòng liên hệ hỗ trợ.'**
  String get ddRefundNotRecorded;

  /// No description provided for @ddWeightOver.
  ///
  /// In vi, this message translates to:
  /// **'Kiện cân thực tế {actual}, nặng hơn mức {expected} đã khai báo.'**
  String ddWeightOver(Object actual, Object expected);

  /// No description provided for @ddSurchargeOperator.
  ///
  /// In vi, this message translates to:
  /// **'Chờ khách trả thêm {amount} rồi mới phóng được.'**
  String ddSurchargeOperator(Object amount);

  /// No description provided for @ddSurchargeReceiver.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ người gửi trả thêm {amount} để drone cất cánh.'**
  String ddSurchargeReceiver(Object amount);

  /// No description provided for @ddSurchargeSender.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần trả thêm {amount} để drone cất cánh. Không đồng ý thì bạn có thể huỷ đơn: phần đã trả được hoàn và đội bay trả lại kiện.'**
  String ddSurchargeSender(Object amount);

  /// No description provided for @ddUnpaidOperator.
  ///
  /// In vi, this message translates to:
  /// **'Khách chưa thanh toán. Chỉ tiếp nhận được sau khi đơn đã thanh toán.'**
  String get ddUnpaidOperator;

  /// No description provided for @ddUnpaidReceiver.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi chưa thanh toán đơn. Đội bay tiếp nhận sau khi người gửi thanh toán.'**
  String get ddUnpaidReceiver;

  /// No description provided for @ddUnpaidSender.
  ///
  /// In vi, this message translates to:
  /// **'Đơn chưa thanh toán. Đội bay chỉ tiếp nhận sau khi bạn thanh toán.'**
  String get ddUnpaidSender;

  /// No description provided for @ddPaySurcharge.
  ///
  /// In vi, this message translates to:
  /// **'Trả thêm phí chênh'**
  String get ddPaySurcharge;

  /// No description provided for @ddPayNow.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán ngay'**
  String get ddPayNow;

  /// No description provided for @ddDeclineSurcharge.
  ///
  /// In vi, this message translates to:
  /// **'Không đồng ý · huỷ đơn và nhận hoàn tiền'**
  String get ddDeclineSurcharge;

  /// No description provided for @ddIncidentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đang gặp sự cố: {label}'**
  String ddIncidentLabel(Object label);

  /// No description provided for @ddFromTime.
  ///
  /// In vi, this message translates to:
  /// **'Từ lúc: {time}'**
  String ddFromTime(Object time);

  /// No description provided for @ddAutoCloseOperator.
  ///
  /// In vi, this message translates to:
  /// **'Chưa khắc phục trước {time} thì đơn tự kết thúc \"giao không hoàn tất\" và hoàn tiền cho khách.'**
  String ddAutoCloseOperator(Object time);

  /// No description provided for @ddAutoCloseCustomer.
  ///
  /// In vi, this message translates to:
  /// **'Nếu chưa khắc phục được trước {time}, đơn sẽ kết thúc và bạn được hoàn tiền.'**
  String ddAutoCloseCustomer(Object time);

  /// No description provided for @ddChangePlan.
  ///
  /// In vi, this message translates to:
  /// **'Đổi phương án hoặc xác nhận giao không hoàn tất.'**
  String get ddChangePlan;

  /// No description provided for @ddTeamHandling.
  ///
  /// In vi, this message translates to:
  /// **'Đội bay đang xử lý.'**
  String get ddTeamHandling;

  /// No description provided for @ddPickedUp.
  ///
  /// In vi, this message translates to:
  /// **'Đã lấy hàng{at}'**
  String ddPickedUp(Object at);

  /// No description provided for @ddPickedUpAt.
  ///
  /// In vi, this message translates to:
  /// **' lúc {time}'**
  String ddPickedUpAt(Object time);

  /// No description provided for @ddTechnician.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên'**
  String get ddTechnician;

  /// No description provided for @ddYouHeadingToPickup.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang tới lấy hàng'**
  String get ddYouHeadingToPickup;

  /// No description provided for @ddTechHeadingToPickup.
  ///
  /// In vi, this message translates to:
  /// **'{who} đang tới lấy hàng'**
  String ddTechHeadingToPickup(Object who);

  /// No description provided for @ddYouAreInvited.
  ///
  /// In vi, this message translates to:
  /// **'Bạn được mời lấy hàng'**
  String get ddYouAreInvited;

  /// No description provided for @ddSearchingTech.
  ///
  /// In vi, this message translates to:
  /// **'Đang tìm kỹ thuật viên drone gần bạn nhất'**
  String get ddSearchingTech;

  /// No description provided for @ddAwaitingDispatchPickup.
  ///
  /// In vi, this message translates to:
  /// **'Chờ điều phối lấy hàng'**
  String get ddAwaitingDispatchPickup;

  /// No description provided for @ddTechAfterPayment.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên sẽ tới lấy hàng sau khi đơn được thanh toán'**
  String get ddTechAfterPayment;

  /// No description provided for @ddHomePickup.
  ///
  /// In vi, this message translates to:
  /// **'Lấy hàng tận nhà'**
  String get ddHomePickup;

  /// No description provided for @ddPickupCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã lấy hàng'**
  String get ddPickupCode;

  /// No description provided for @ddPickupCodeHint.
  ///
  /// In vi, this message translates to:
  /// **'Đọc mã này cho kỹ thuật viên khi giao kiện. Không gửi mã cho người khác.'**
  String get ddPickupCodeHint;

  /// No description provided for @ddPickupPoint.
  ///
  /// In vi, this message translates to:
  /// **'Điểm lấy hàng'**
  String get ddPickupPoint;

  /// No description provided for @ddDirections.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ dẫn'**
  String get ddDirections;

  /// No description provided for @ddTechPhone.
  ///
  /// In vi, this message translates to:
  /// **'SĐT kỹ thuật viên'**
  String get ddTechPhone;

  /// No description provided for @ddDistanceAtAccept.
  ///
  /// In vi, this message translates to:
  /// **'Cách điểm lấy lúc nhận việc'**
  String get ddDistanceAtAccept;

  /// No description provided for @ddPickupToSource.
  ///
  /// In vi, this message translates to:
  /// **'Điểm lấy hàng → tủ gửi'**
  String get ddPickupToSource;

  /// No description provided for @ddPickupNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú lúc lấy hàng'**
  String get ddPickupNote;

  /// No description provided for @ddPickupPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh kiện lúc lấy hàng'**
  String get ddPickupPhoto;

  /// No description provided for @ddPhotoTakenAt.
  ///
  /// In vi, this message translates to:
  /// **'Chụp lúc {time}'**
  String ddPhotoTakenAt(Object time);

  /// No description provided for @ddDroneBoxAtSource.
  ///
  /// In vi, this message translates to:
  /// **'ô drone ở tủ gửi'**
  String get ddDroneBoxAtSource;

  /// No description provided for @ddDroneBoxNumberAtSource.
  ///
  /// In vi, this message translates to:
  /// **'ô drone số {box} ở tủ gửi'**
  String ddDroneBoxNumberAtSource(Object box);

  /// No description provided for @ddSenderNotDroppedOperator.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi chưa xác nhận bỏ kiện vào {where}. Chỉ tiếp nhận được sau khi kiện đã nằm trong ô.'**
  String ddSenderNotDroppedOperator(Object where);

  /// No description provided for @ddWaitingSenderDrop.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ người gửi bỏ kiện vào {where}.'**
  String ddWaitingSenderDrop(Object where);

  /// No description provided for @ddDropThenConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ kiện vào {where} rồi xác nhận bên dưới. Đội bay chỉ tiếp nhận đơn sau khi bạn xác nhận.'**
  String ddDropThenConfirm(Object where);

  /// No description provided for @ddIDropped.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đã bỏ kiện vào ô'**
  String get ddIDropped;

  /// No description provided for @ddParcelReturnedAt.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đã được trả lại cho người gửi lúc {time}.'**
  String ddParcelReturnedAt(Object time);

  /// No description provided for @ddParcelInBoxOperator.
  ///
  /// In vi, this message translates to:
  /// **'Kiện còn trong ô gửi. Lấy kiện ra, trả cho người gửi rồi xác nhận đã trả.'**
  String get ddParcelInBoxOperator;

  /// No description provided for @ddParcelWithTeamOperator.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đang do đội bay giữ. Trả cho người gửi rồi xác nhận đã trả.'**
  String get ddParcelWithTeamOperator;

  /// No description provided for @ddParcelInBoxCustomer.
  ///
  /// In vi, this message translates to:
  /// **'Kiện của bạn còn trong ô gửi. Đội bay sẽ liên hệ để trả lại kiện.'**
  String get ddParcelInBoxCustomer;

  /// No description provided for @ddParcelHeldByTech.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đang do kỹ thuật viên giữ và sẽ được mang trả lại{where}.'**
  String ddParcelHeldByTech(Object where);

  /// No description provided for @ddToSender.
  ///
  /// In vi, this message translates to:
  /// **' cho người gửi'**
  String get ddToSender;

  /// No description provided for @ddAtAddress.
  ///
  /// In vi, this message translates to:
  /// **' tại {address}'**
  String ddAtAddress(Object address);

  /// No description provided for @ddCancelOrder.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ đơn'**
  String get ddCancelOrder;

  /// No description provided for @ddCancelAllowed.
  ///
  /// In vi, this message translates to:
  /// **'Bạn huỷ được đơn khi đội bay chưa tiếp nhận.'**
  String get ddCancelAllowed;

  /// No description provided for @ddRoute.
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình giao hàng'**
  String get ddRoute;

  /// No description provided for @ddSystemPickedStation.
  ///
  /// In vi, this message translates to:
  /// **'Tủ bay do hệ thống chọn (KTV nạp kiện trực tiếp lên drone)'**
  String get ddSystemPickedStation;

  /// No description provided for @ddLegacyBox.
  ///
  /// In vi, this message translates to:
  /// **'Đơn cũ: kiện từng được gửi vào ô số {box}'**
  String ddLegacyBox(Object box);

  /// No description provided for @ddSentAt.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đi lúc: {time}'**
  String ddSentAt(Object time);

  /// No description provided for @ddNotSentYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi'**
  String get ddNotSentYet;

  /// No description provided for @ddDirectionsToDrone.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đường tới drone tại tủ bay'**
  String get ddDirectionsToDrone;

  /// No description provided for @ddReceiverLockerOperator.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nhận khách đã chọn (người nhận lấy hàng)'**
  String get ddReceiverLockerOperator;

  /// No description provided for @ddReceiverLockerCustomer.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nhận bạn đã chọn (người nhận lấy hàng)'**
  String get ddReceiverLockerCustomer;

  /// No description provided for @ddReceiveBox.
  ///
  /// In vi, this message translates to:
  /// **'Ô nhận số {box}'**
  String ddReceiveBox(Object box);

  /// No description provided for @ddDepositedAt.
  ///
  /// In vi, this message translates to:
  /// **'Hàng vào tủ lúc: {time}'**
  String ddDepositedAt(Object time);

  /// No description provided for @ddNotArrived.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tới'**
  String get ddNotArrived;

  /// No description provided for @ddCodeSentAt.
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã cho người nhận lúc: {time}'**
  String ddCodeSentAt(Object time);

  /// No description provided for @ddReceivedAt.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận lấy hàng lúc: {time}'**
  String ddReceivedAt(Object time);

  /// No description provided for @ddNotReceived.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nhận'**
  String get ddNotReceived;

  /// No description provided for @ddDirectionsToReceiver.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đường tới tủ nhận'**
  String get ddDirectionsToReceiver;

  /// No description provided for @ddLockerNoAddress.
  ///
  /// In vi, this message translates to:
  /// **'Tủ này chưa có địa chỉ hoặc toạ độ để chỉ đường.'**
  String get ddLockerNoAddress;

  /// No description provided for @ddOrderInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin đơn hàng'**
  String get ddOrderInfo;

  /// No description provided for @ddOrderCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã đơn'**
  String get ddOrderCode;

  /// No description provided for @ddOrderStatus.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái đơn'**
  String get ddOrderStatus;

  /// No description provided for @ddPausedDrop.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng do sự cố rơi kiện'**
  String get ddPausedDrop;

  /// No description provided for @ddDroneFee.
  ///
  /// In vi, this message translates to:
  /// **'Phí giao drone'**
  String get ddDroneFee;

  /// No description provided for @ddWeightSurcharge.
  ///
  /// In vi, this message translates to:
  /// **'Trong đó thu thêm do cân lệch'**
  String get ddWeightSurcharge;

  /// No description provided for @ddDiscountCodeValue.
  ///
  /// In vi, this message translates to:
  /// **'Mã giảm giá {code}'**
  String ddDiscountCodeValue(Object code);

  /// No description provided for @ddUsePoints.
  ///
  /// In vi, this message translates to:
  /// **'Dùng {points} điểm'**
  String ddUsePoints(Object points);

  /// No description provided for @ddAmountPaid.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền thanh toán'**
  String get ddAmountPaid;

  /// No description provided for @ddMethod.
  ///
  /// In vi, this message translates to:
  /// **'Phương thức'**
  String get ddMethod;

  /// No description provided for @ddPaymentRef.
  ///
  /// In vi, this message translates to:
  /// **'Mã thanh toán'**
  String get ddPaymentRef;

  /// No description provided for @ddBoxAtLocker.
  ///
  /// In vi, this message translates to:
  /// **'Ô nhận tại tủ'**
  String get ddBoxAtLocker;

  /// No description provided for @ddDeclaredWeight.
  ///
  /// In vi, this message translates to:
  /// **'Khối lượng khai báo'**
  String get ddDeclaredWeight;

  /// No description provided for @ddParcelSize.
  ///
  /// In vi, this message translates to:
  /// **'Kích thước kiện'**
  String get ddParcelSize;

  /// No description provided for @ddCaution.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý'**
  String get ddCaution;

  /// No description provided for @ddDroppedAtLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ kiện vào ô gửi lúc'**
  String get ddDroppedAtLabel;

  /// No description provided for @ddTechReceivedAt.
  ///
  /// In vi, this message translates to:
  /// **'KTV nhận kiện lúc'**
  String get ddTechReceivedAt;

  /// No description provided for @ddParcelDescription.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả kiện hàng'**
  String get ddParcelDescription;

  /// No description provided for @ddNoDescription.
  ///
  /// In vi, this message translates to:
  /// **'Không có mô tả'**
  String get ddNoDescription;

  /// No description provided for @ddFlightMode.
  ///
  /// In vi, this message translates to:
  /// **'Hình thức bay'**
  String get ddFlightMode;

  /// No description provided for @ddPeople.
  ///
  /// In vi, this message translates to:
  /// **'Người liên quan'**
  String get ddPeople;

  /// No description provided for @ddDroneTech.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên drone'**
  String get ddDroneTech;

  /// No description provided for @ddNoTechYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có người nhận việc'**
  String get ddNoTechYet;

  /// No description provided for @ddTechAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận việc'**
  String get ddTechAccepted;

  /// No description provided for @ddLoader.
  ///
  /// In vi, this message translates to:
  /// **'Người nạp hàng'**
  String get ddLoader;

  /// No description provided for @ddNotLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nạp hàng'**
  String get ddNotLoaded;

  /// No description provided for @ddLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Đã nạp'**
  String get ddLoaded;

  /// No description provided for @ddNotChecked.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kiểm'**
  String get ddNotChecked;

  /// No description provided for @ddPass.
  ///
  /// In vi, this message translates to:
  /// **'Đạt'**
  String get ddPass;

  /// No description provided for @ddFail.
  ///
  /// In vi, this message translates to:
  /// **'Không đạt'**
  String get ddFail;

  /// No description provided for @ddMissionRecord.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ bay & hồ sơ nạp hàng'**
  String get ddMissionRecord;

  /// No description provided for @ddMissionCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã nhiệm vụ'**
  String get ddMissionCode;

  /// No description provided for @ddNotAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Chưa phân công'**
  String get ddNotAssigned;

  /// No description provided for @ddMissionStatus.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái nhiệm vụ'**
  String get ddMissionStatus;

  /// No description provided for @ddDronePosition.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí drone hiện tại'**
  String get ddDronePosition;

  /// No description provided for @ddNoData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu'**
  String get ddNoData;

  /// No description provided for @ddActualWeight.
  ///
  /// In vi, this message translates to:
  /// **'Khối lượng thực tế'**
  String get ddActualWeight;

  /// No description provided for @ddSealCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã niêm phong'**
  String get ddSealCode;

  /// No description provided for @ddNotSealed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa niêm phong'**
  String get ddNotSealed;

  /// No description provided for @ddParcelMatched.
  ///
  /// In vi, this message translates to:
  /// **'Đúng kiện, đúng đơn'**
  String get ddParcelMatched;

  /// No description provided for @ddPayloadSecured.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đã cố định'**
  String get ddPayloadSecured;

  /// No description provided for @ddCompartmentLocked.
  ///
  /// In vi, this message translates to:
  /// **'Khoang hàng đã khoá'**
  String get ddCompartmentLocked;

  /// No description provided for @ddLoadingNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú nạp hàng'**
  String get ddLoadingNote;

  /// No description provided for @ddEvLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Đã nạp hàng lên drone'**
  String get ddEvLoaded;

  /// No description provided for @ddEvCodeSent.
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã nhận hàng cho người nhận'**
  String get ddEvCodeSent;

  /// No description provided for @ddEvCreated.
  ///
  /// In vi, this message translates to:
  /// **'Đơn drone được tạo'**
  String get ddEvCreated;

  /// No description provided for @ddJourneyLog.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký hành trình · mới nhất trước'**
  String get ddJourneyLog;

  /// No description provided for @ddNoJourney.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có mốc hành trình nào.'**
  String get ddNoJourney;

  /// No description provided for @ddSystem.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống'**
  String get ddSystem;

  /// No description provided for @ddLockrStaff.
  ///
  /// In vi, this message translates to:
  /// **'Nhân viên Lock.R'**
  String get ddLockrStaff;

  /// No description provided for @ddNewest.
  ///
  /// In vi, this message translates to:
  /// **'Mới nhất'**
  String get ddNewest;

  /// No description provided for @dbBoxTaken.
  ///
  /// In vi, this message translates to:
  /// **'{box} vừa được người khác giữ. Hãy chọn ô drone khác.'**
  String dbBoxTaken(Object box);

  /// No description provided for @dbYourBox.
  ///
  /// In vi, this message translates to:
  /// **'Ô bạn chọn'**
  String get dbYourBox;

  /// No description provided for @dbCheckingBoxes.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra ô drone…'**
  String get dbCheckingBoxes;

  /// No description provided for @dbNoFreeBoxes.
  ///
  /// In vi, this message translates to:
  /// **'Không còn ô drone nhận trống'**
  String get dbNoFreeBoxes;

  /// No description provided for @dbChooseBox.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ô người nhận sẽ lấy hàng'**
  String get dbChooseBox;

  /// No description provided for @dbDistancePrefix.
  ///
  /// In vi, this message translates to:
  /// **'Cách bạn {distance} · '**
  String dbDistancePrefix(Object distance);

  /// No description provided for @dbNoPad.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bãi đáp drone'**
  String get dbNoPad;

  /// No description provided for @dbNoCoordinates.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có toạ độ tủ'**
  String get dbNoCoordinates;

  /// No description provided for @dbCheckingBoxesShort.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra ô drone'**
  String get dbCheckingBoxesShort;

  /// No description provided for @dbOutOfBoxes.
  ///
  /// In vi, this message translates to:
  /// **'Hết ô drone trống'**
  String get dbOutOfBoxes;

  /// No description provided for @dbFreeBoxes.
  ///
  /// In vi, this message translates to:
  /// **'{count} ô drone trống'**
  String dbFreeBoxes(Object count);

  /// No description provided for @dbEnterName.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên {who}'**
  String dbEnterName(Object who);

  /// No description provided for @dbInvalidPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại {who} không hợp lệ'**
  String dbInvalidPhone(Object who);

  /// No description provided for @dbInvalidEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email {who} không hợp lệ'**
  String dbInvalidEmail(Object who);

  /// No description provided for @dbChoosePickup.
  ///
  /// In vi, this message translates to:
  /// **'Chọn điểm lấy hàng'**
  String get dbChoosePickup;

  /// No description provided for @dbWhoSender.
  ///
  /// In vi, this message translates to:
  /// **'người gửi'**
  String get dbWhoSender;

  /// No description provided for @dbWhoReceiver.
  ///
  /// In vi, this message translates to:
  /// **'người nhận'**
  String get dbWhoReceiver;

  /// No description provided for @dbChooseReceiverLocker.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tủ nhận'**
  String get dbChooseReceiverLocker;

  /// No description provided for @dbCheckingReceiverBoxes.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra ô drone trống của tủ nhận, vui lòng chờ một chút'**
  String get dbCheckingReceiverBoxes;

  /// No description provided for @dbReceiverFull.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nhận này đã hết ô drone trống, hãy chọn tủ khác'**
  String get dbReceiverFull;

  /// No description provided for @dbChooseReceiverBox.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ô drone nhận còn trống tại tủ nhận'**
  String get dbChooseReceiverBox;

  /// No description provided for @dbChooseCategory.
  ///
  /// In vi, this message translates to:
  /// **'Chọn loại hàng'**
  String get dbChooseCategory;

  /// No description provided for @dbSizeAllOrNone.
  ///
  /// In vi, this message translates to:
  /// **'Nhập đủ dài, rộng, cao của kiện (cm) hoặc bỏ trống cả ba'**
  String get dbSizeAllOrNone;

  /// No description provided for @dbTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'Kiện không lọt khoang drone (tối đa {l} × {w} × {h} cm)'**
  String dbTooLarge(Object l, Object w, Object h);

  /// No description provided for @dbMaxValue.
  ///
  /// In vi, this message translates to:
  /// **'Drone chỉ nhận kiện có giá trị tới {amount}'**
  String dbMaxValue(Object amount);

  /// No description provided for @dbConfirmNoProhibited.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần cam kết kiện không chứa hàng cấm bay'**
  String get dbConfirmNoProhibited;

  /// No description provided for @dbPaidByVoucher.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã được thanh toán bằng ưu đãi. Đội bay sẽ tiếp nhận đơn của bạn.'**
  String get dbPaidByVoucher;

  /// No description provided for @dbCreatedNotPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo đơn drone nhưng chưa thanh toán được: {error}'**
  String dbCreatedNotPaid(Object error);

  /// No description provided for @dbTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi hàng bằng drone'**
  String get dbTitle;

  /// No description provided for @dbSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn điểm lấy, tủ nhận & kiện hàng'**
  String get dbSubtitle;

  /// No description provided for @dbIntro.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên drone gần nhất tới lấy kiện tận nơi, nạp lên drone rồi bay tới ô bạn chọn. Người nhận mở ô bằng mã gửi qua email.'**
  String get dbIntro;

  /// No description provided for @dbSuspended.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ giao drone đang tạm dừng (thời tiết hoặc sự cố vận hành). Vui lòng thử lại sau.'**
  String get dbSuspended;

  /// No description provided for @dbPickupAt.
  ///
  /// In vi, this message translates to:
  /// **'Lấy hàng tại'**
  String get dbPickupAt;

  /// No description provided for @dbTechInstructions.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ dẫn cho kỹ thuật viên (tuỳ chọn)'**
  String get dbTechInstructions;

  /// No description provided for @dbTechInstructionsHint.
  ///
  /// In vi, this message translates to:
  /// **'Tầng, cổng, giờ có nhà…'**
  String get dbTechInstructionsHint;

  /// No description provided for @dbSenderName.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên người gửi *'**
  String get dbSenderName;

  /// No description provided for @dbSenderPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại người gửi *'**
  String get dbSenderPhone;

  /// No description provided for @dbSenderEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email người gửi *'**
  String get dbSenderEmail;

  /// No description provided for @dbReceiverName.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên người nhận *'**
  String get dbReceiverName;

  /// No description provided for @dbReceiverPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại người nhận *'**
  String get dbReceiverPhone;

  /// No description provided for @dbReceiverEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email người nhận *'**
  String get dbReceiverEmail;

  /// No description provided for @dbEmailInfo.
  ///
  /// In vi, this message translates to:
  /// **'Khi drone được phóng, người gửi và người nhận đều nhận email báo đơn. Khi hàng vào tủ, mã mở ô được gửi tới email người nhận.'**
  String get dbEmailInfo;

  /// No description provided for @dbReceiverLockerField.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nhận *'**
  String get dbReceiverLockerField;

  /// No description provided for @dbLoadingLockers.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải tủ nhận...'**
  String get dbLoadingLockers;

  /// No description provided for @dbNoLockersInSystem.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống chưa có tủ nào'**
  String get dbNoLockersInSystem;

  /// No description provided for @dbReceiverBoxField.
  ///
  /// In vi, this message translates to:
  /// **'Ô drone nhận *'**
  String get dbReceiverBoxField;

  /// No description provided for @dbFreeReceiverBoxes.
  ///
  /// In vi, this message translates to:
  /// **'Ô nhận drone còn trống: {count}'**
  String dbFreeReceiverBoxes(Object count);

  /// No description provided for @dbChecking.
  ///
  /// In vi, this message translates to:
  /// **'đang kiểm tra…'**
  String get dbChecking;

  /// No description provided for @dbLockerCantReceive.
  ///
  /// In vi, this message translates to:
  /// **'Tủ này chưa nhận được drone: {reason}'**
  String dbLockerCantReceive(Object reason);

  /// No description provided for @dbWeightField.
  ///
  /// In vi, this message translates to:
  /// **'Khối lượng * (tối đa {max} một đơn)'**
  String dbWeightField(Object max);

  /// No description provided for @dbWeightHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn mức bằng hoặc lớn hơn khối lượng thật. Kỹ thuật viên cân lại khi nạp hàng: nặng hơn mức đã chọn quá {tolerance} g thì bạn trả thêm phần phí chênh trước khi drone bay; nhẹ hơn không hoàn lại.'**
  String dbWeightHint(Object tolerance);

  /// No description provided for @dbCategoryField.
  ///
  /// In vi, this message translates to:
  /// **'Loại hàng *'**
  String get dbCategoryField;

  /// No description provided for @dbDescriptionField.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả hàng hoá (tuỳ chọn)'**
  String get dbDescriptionField;

  /// No description provided for @dbLength.
  ///
  /// In vi, this message translates to:
  /// **'Dài'**
  String get dbLength;

  /// No description provided for @dbWidth.
  ///
  /// In vi, this message translates to:
  /// **'Rộng'**
  String get dbWidth;

  /// No description provided for @dbSizeHint.
  ///
  /// In vi, this message translates to:
  /// **'Kích thước tuỳ chọn. Khoang drone tối đa {size} cm.'**
  String dbSizeHint(Object size);

  /// No description provided for @dbDeclaredValueField.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị khai báo (tuỳ chọn)'**
  String get dbDeclaredValueField;

  /// No description provided for @dbDeclaredValueHint.
  ///
  /// In vi, this message translates to:
  /// **'Căn cứ bồi thường nếu kiện hư hỏng, thất lạc. Tối đa {amount}.'**
  String dbDeclaredValueHint(Object amount);

  /// No description provided for @dbRouteAndFee.
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình và phí'**
  String get dbRouteAndFee;

  /// No description provided for @dbAutoCancel.
  ///
  /// In vi, this message translates to:
  /// **'Đơn chưa thanh toán sau {minutes} phút sẽ tự huỷ.'**
  String dbAutoCancel(Object minutes);

  /// No description provided for @dbNoProhibitedCheckbox.
  ///
  /// In vi, this message translates to:
  /// **'Tôi cam kết kiện không chứa hàng cấm bay: pin rời, chất lỏng, chất dễ cháy nổ, hàng cấm theo pháp luật. *'**
  String get dbNoProhibitedCheckbox;

  /// No description provided for @dbCreateAndPay.
  ///
  /// In vi, this message translates to:
  /// **'Tạo đơn và thanh toán'**
  String get dbCreateAndPay;

  /// No description provided for @dbCreateFree.
  ///
  /// In vi, this message translates to:
  /// **'Tạo đơn (ưu đãi đã trừ hết phí)'**
  String get dbCreateFree;

  /// No description provided for @dbLockerCodeOnly.
  ///
  /// In vi, this message translates to:
  /// **'Mã riêng của tủ chỉ dùng được khi drone cất cánh tại {locker}.'**
  String dbLockerCodeOnly(Object locker);

  /// No description provided for @dbPickupHint.
  ///
  /// In vi, this message translates to:
  /// **'Dùng vị trí hiện tại, nhập địa chỉ hoặc ghim trên bản đồ'**
  String get dbPickupHint;

  /// No description provided for @dbLatLngTap.
  ///
  /// In vi, this message translates to:
  /// **'Vĩ độ {lat} · kinh độ {lng} · chạm để đổi'**
  String dbLatLngTap(Object lat, Object lng);

  /// No description provided for @dbQuoteHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn điểm lấy hàng và tủ nhận để xem tủ gửi, quãng đường và phí.'**
  String get dbQuoteHint;

  /// No description provided for @dbCalculatingRoute.
  ///
  /// In vi, this message translates to:
  /// **'Đang tính lộ trình…'**
  String get dbCalculatingRoute;

  /// No description provided for @dbSystemStation.
  ///
  /// In vi, this message translates to:
  /// **'Tủ bay do hệ thống chọn: {locker}'**
  String dbSystemStation(Object locker);

  /// No description provided for @dbRouteSummary.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên mang kiện {pickup} tới drone ở tủ bay để nạp trực tiếp · drone bay {route} tới ô nhận tại tủ đích'**
  String dbRouteSummary(Object pickup, Object route);

  /// No description provided for @dbFeeValue.
  ///
  /// In vi, this message translates to:
  /// **'Phí giao drone: {amount}'**
  String dbFeeValue(Object amount);

  /// No description provided for @dbWind.
  ///
  /// In vi, this message translates to:
  /// **'gió {speed} km/h'**
  String dbWind(Object speed);

  /// No description provided for @dbGust.
  ///
  /// In vi, this message translates to:
  /// **'giật {speed} km/h'**
  String dbGust(Object speed);

  /// No description provided for @dbRain.
  ///
  /// In vi, this message translates to:
  /// **'mưa {mm} mm'**
  String dbRain(Object mm);

  /// No description provided for @dbUpdatedAt.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật {time}'**
  String dbUpdatedAt(Object time);

  /// No description provided for @dbSource.
  ///
  /// In vi, this message translates to:
  /// **'nguồn {source}'**
  String dbSource(Object source);

  /// No description provided for @dbWeatherOk.
  ///
  /// In vi, this message translates to:
  /// **'Thời tiết tuyến bay: Đủ điều kiện'**
  String get dbWeatherOk;

  /// No description provided for @dbWeatherUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác nhận được thời tiết'**
  String get dbWeatherUnknown;

  /// No description provided for @dbWeatherSuspended.
  ///
  /// In vi, this message translates to:
  /// **'Thời tiết tuyến bay: Tạm ngưng bay'**
  String get dbWeatherSuspended;

  /// No description provided for @dbWeatherRefresh.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại thời tiết'**
  String get dbWeatherRefresh;

  /// No description provided for @dbWeatherWindow.
  ///
  /// In vi, this message translates to:
  /// **'Dự báo {minutes} phút tới (thời gian giao dự kiến) từ nơi gửi → {locker} → tủ nhận'**
  String dbWeatherWindow(Object minutes, Object locker);

  /// No description provided for @dbWeatherOnlyWhenSafe.
  ///
  /// In vi, this message translates to:
  /// **'{message} Đơn chỉ đặt được khi trời đủ điều kiện bay.'**
  String dbWeatherOnlyWhenSafe(Object message);

  /// No description provided for @dtTitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi giao drone'**
  String get dtTitle;

  /// No description provided for @dtCheckConnection.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng kiểm tra kết nối và thử lại.'**
  String get dtCheckConnection;

  /// No description provided for @dtConfirmDroppedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã bỏ kiện'**
  String get dtConfirmDroppedTitle;

  /// No description provided for @dtConfirmDroppedBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã bỏ kiện vào {where} và đóng cửa ô? Đội bay sẽ tới nạp hàng sau khi bạn xác nhận.'**
  String dtConfirmDroppedBody(Object where);

  /// No description provided for @dtDropped.
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ kiện'**
  String get dtDropped;

  /// No description provided for @dtDroppedDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận. Đội bay sẽ tiếp nhận đơn của bạn.'**
  String get dtDroppedDone;

  /// No description provided for @dtCancelSurchargeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ đơn vì không đồng ý phụ thu'**
  String get dtCancelSurchargeTitle;

  /// No description provided for @dtCancelSurchargeBody.
  ///
  /// In vi, this message translates to:
  /// **'Đơn {code} sẽ bị huỷ. Phần bạn đã trả được ghi yêu cầu hoàn tiền và đội bay sẽ liên hệ để trả lại kiện. Không hoàn tác được.'**
  String dtCancelSurchargeBody(Object code);

  /// No description provided for @dtCancelledReturn.
  ///
  /// In vi, this message translates to:
  /// **'Đã huỷ đơn. Đội bay sẽ trả lại kiện cho bạn.'**
  String get dtCancelledReturn;

  /// No description provided for @dtMapSimulated.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi trên bản đồ (mô phỏng)'**
  String get dtMapSimulated;

  /// No description provided for @dtMap.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi trên bản đồ'**
  String get dtMap;

  /// No description provided for @dtInLockerShare.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đã vào tủ nhận. Vào \"Xem chi tiết đơn\" để chia sẻ mã mở ô cho người nhận.'**
  String get dtInLockerShare;

  /// No description provided for @dtInLockerPickup.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đã vào tủ nhận. Mở mã PIN để lấy hàng tại tủ.'**
  String get dtInLockerPickup;

  /// No description provided for @dtViewDetail.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết đơn'**
  String get dtViewDetail;

  /// No description provided for @dtPickup.
  ///
  /// In vi, this message translates to:
  /// **'Nhận hàng'**
  String get dtPickup;

  /// No description provided for @dtOffline.
  ///
  /// In vi, this message translates to:
  /// **'Mất kết nối · đang thử lại, thông tin bên dưới là lần cập nhật gần nhất'**
  String get dtOffline;

  /// No description provided for @dtLive.
  ///
  /// In vi, this message translates to:
  /// **'Đang cập nhật trực tiếp · trạng thái tự làm mới khi có thay đổi'**
  String get dtLive;

  /// No description provided for @dtLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được trạng thái giao hàng'**
  String get dtLoadFailed;

  /// No description provided for @rmNoCoordinates.
  ///
  /// In vi, this message translates to:
  /// **'Tủ gửi hoặc tủ nhận chưa có toạ độ nên chưa vẽ được bản đồ hành trình.'**
  String get rmNoCoordinates;

  /// No description provided for @rmZoomHint.
  ///
  /// In vi, this message translates to:
  /// **'Chụm/mở hai ngón hoặc bấm +/− để phóng to; bấm ⤢ để xem toàn màn hình.'**
  String get rmZoomHint;

  /// No description provided for @rmTotal.
  ///
  /// In vi, this message translates to:
  /// **'Quãng đường {distance}'**
  String rmTotal(Object distance);

  /// No description provided for @rmRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Còn khoảng {distance}'**
  String rmRemaining(Object distance);

  /// No description provided for @rmLiveCoords.
  ///
  /// In vi, this message translates to:
  /// **'Toạ độ cập nhật mỗi khi drone gửi vị trí về. Bấm vào toạ độ để xem trên bản đồ trong app.'**
  String get rmLiveCoords;

  /// No description provided for @rmEstimatedCamera.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí drone ước theo chặng bay hiện tại. Số đo bay thật (GPS, pin, chế độ bay) xem ở khung camera phía trên.'**
  String get rmEstimatedCamera;

  /// No description provided for @rmEstimatedOpenMap.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí drone ước theo chặng bay hiện tại. Mở \"Theo dõi trên bản đồ\" để xem vị trí {mode}.'**
  String rmEstimatedOpenMap(Object mode);

  /// No description provided for @rmSimulated.
  ///
  /// In vi, this message translates to:
  /// **'mô phỏng'**
  String get rmSimulated;

  /// No description provided for @rmLive.
  ///
  /// In vi, this message translates to:
  /// **'trực tiếp'**
  String get rmLive;

  /// No description provided for @rmEstimated.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí drone ước theo chặng bay hiện tại.'**
  String get rmEstimated;

  /// No description provided for @rmZoomIn.
  ///
  /// In vi, this message translates to:
  /// **'Phóng to'**
  String get rmZoomIn;

  /// No description provided for @rmZoomOut.
  ///
  /// In vi, this message translates to:
  /// **'Thu nhỏ'**
  String get rmZoomOut;

  /// No description provided for @rmFitRoute.
  ///
  /// In vi, this message translates to:
  /// **'Xem cả tuyến'**
  String get rmFitRoute;

  /// No description provided for @rmFullscreen.
  ///
  /// In vi, this message translates to:
  /// **'Toàn màn hình'**
  String get rmFullscreen;

  /// No description provided for @rmRouteMap.
  ///
  /// In vi, this message translates to:
  /// **'Bản đồ hành trình'**
  String get rmRouteMap;

  /// No description provided for @rmDroneSentAt.
  ///
  /// In vi, this message translates to:
  /// **'Drone gửi về lúc {time}{suffix}'**
  String rmDroneSentAt(Object time, Object suffix);

  /// No description provided for @rmSimSuffix.
  ///
  /// In vi, this message translates to:
  /// **' · mô phỏng'**
  String get rmSimSuffix;

  /// No description provided for @rmAtReceiver.
  ///
  /// In vi, this message translates to:
  /// **'Tại tủ nhận'**
  String get rmAtReceiver;

  /// No description provided for @rmSimByStage.
  ///
  /// In vi, this message translates to:
  /// **'Mô phỏng theo chặng bay'**
  String get rmSimByStage;

  /// No description provided for @rmTelemetry.
  ///
  /// In vi, this message translates to:
  /// **'Theo telemetry của drone'**
  String get rmTelemetry;

  /// No description provided for @rmEstimatedByStage.
  ///
  /// In vi, this message translates to:
  /// **'Ước theo chặng bay'**
  String get rmEstimatedByStage;

  /// No description provided for @rmAtSourceNotLaunched.
  ///
  /// In vi, this message translates to:
  /// **'Tại tủ gửi, chưa cất cánh'**
  String get rmAtSourceNotLaunched;

  /// No description provided for @rmReturning.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang bay về trạm'**
  String get rmReturning;

  /// No description provided for @rmReturned.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã về trạm'**
  String get rmReturned;

  /// No description provided for @rmReturnEstimated.
  ///
  /// In vi, this message translates to:
  /// **'Ước theo thời gian bay về (chưa có tín hiệu vị trí)'**
  String get rmReturnEstimated;

  /// No description provided for @rmReturnNote.
  ///
  /// In vi, this message translates to:
  /// **'Đã thả hàng xong, drone đang bay về trạm. Vị trí ước theo thời gian bay nếu drone chưa gửi toạ độ.'**
  String get rmReturnNote;

  /// No description provided for @rmParkedAt.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang đậu ở trạm {name}'**
  String rmParkedAt(Object name);

  /// No description provided for @rmRemainingToStation.
  ///
  /// In vi, this message translates to:
  /// **'Còn khoảng {distance} về trạm'**
  String rmRemainingToStation(Object distance);

  /// No description provided for @lmReturningSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao hàng — drone đang bay về trạm'**
  String get lmReturningSubtitle;

  /// No description provided for @djDroneReturn.
  ///
  /// In vi, this message translates to:
  /// **'Drone bay về trạm'**
  String get djDroneReturn;

  /// No description provided for @plServiceOff.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ vị trí đang tắt. Vui lòng bật GPS.'**
  String get plServiceOff;

  /// No description provided for @plDenied.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập vị trí bị từ chối.'**
  String get plDenied;

  /// No description provided for @plDeniedForever.
  ///
  /// In vi, this message translates to:
  /// **'Quyền vị trí bị từ chối vĩnh viễn. Hãy bật lại trong cài đặt.'**
  String get plDeniedForever;

  /// No description provided for @plNoLocation.
  ///
  /// In vi, this message translates to:
  /// **'Không lấy được vị trí hiện tại.'**
  String get plNoLocation;

  /// No description provided for @plNoLocationHint.
  ///
  /// In vi, this message translates to:
  /// **'Không lấy được vị trí hiện tại. Hãy ra chỗ thoáng hoặc gõ địa chỉ để tìm.'**
  String get plNoLocationHint;

  /// No description provided for @plNoAddressForPoint.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tra được địa chỉ của điểm này. Bấm Thử lại hoặc tự nhập địa chỉ bên dưới.'**
  String get plNoAddressForPoint;

  /// No description provided for @plRetryAddress.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get plRetryAddress;

  /// No description provided for @plMin3Chars.
  ///
  /// In vi, this message translates to:
  /// **'Nhập ít nhất 3 ký tự để tìm địa chỉ.'**
  String get plMin3Chars;

  /// No description provided for @plNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy địa chỉ này. Thử gõ rõ hơn hoặc chạm lên bản đồ để ghim.'**
  String get plNotFound;

  /// No description provided for @plNoPoint.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn vị trí lấy hàng trên bản đồ.'**
  String get plNoPoint;

  /// No description provided for @plEnterAddress.
  ///
  /// In vi, this message translates to:
  /// **'Nhập địa chỉ lấy hàng (số nhà, đường, phường…).'**
  String get plEnterAddress;

  /// No description provided for @plTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn điểm lấy hàng'**
  String get plTitle;

  /// No description provided for @plSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Gõ địa chỉ (số nhà, đường, phường…)'**
  String get plSearchHint;

  /// No description provided for @plClear.
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get plClear;

  /// No description provided for @plTapToSeePin.
  ///
  /// In vi, this message translates to:
  /// **'{lng} · chạm để xem ghim'**
  String plTapToSeePin(Object lng);

  /// No description provided for @plCurrentLocation.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí hiện tại'**
  String get plCurrentLocation;

  /// No description provided for @plAddressField.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ lấy hàng'**
  String get plAddressField;

  /// No description provided for @plTapMapToPin.
  ///
  /// In vi, this message translates to:
  /// **'Chạm lên bản đồ để ghim điểm lấy hàng'**
  String get plTapMapToPin;

  /// No description provided for @plPinInfo.
  ///
  /// In vi, this message translates to:
  /// **'Vĩ độ {lat} · kinh độ {lng} · vị trí ghim dùng để tính vùng phục vụ; kiểm tra ghim có đúng địa chỉ trước khi xác nhận'**
  String plPinInfo(Object lat, Object lng);

  /// No description provided for @plPickupHere.
  ///
  /// In vi, this message translates to:
  /// **'Lấy hàng tại đây'**
  String get plPickupHere;

  /// No description provided for @psLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được mã nhận hàng. Vui lòng thử lại.'**
  String get psLoadFailed;

  /// No description provided for @psReceivingLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nhận hàng'**
  String get psReceivingLocker;

  /// No description provided for @psNotInQueue.
  ///
  /// In vi, this message translates to:
  /// **'Không thấy đơn này trong hàng chờ nhận của bạn. Có thể đơn đã được lấy, hoặc mã nhận hàng được gửi cho số điện thoại khác.'**
  String get psNotInQueue;

  /// No description provided for @psNotReady.
  ///
  /// In vi, this message translates to:
  /// **'Mã nhận hàng chưa sẵn sàng. Mã sẽ có khi kiện đã vào ô tủ nhận.'**
  String get psNotReady;

  /// No description provided for @psPin.
  ///
  /// In vi, this message translates to:
  /// **'Mã PIN mở ô'**
  String get psPin;

  /// No description provided for @psEnterAtKiosk.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã này trên màn hình kiosk tại tủ để mở ô.'**
  String get psEnterAtKiosk;

  /// No description provided for @psReceiveBox.
  ///
  /// In vi, this message translates to:
  /// **'Ô nhận'**
  String get psReceiveBox;

  /// No description provided for @psPickupBefore.
  ///
  /// In vi, this message translates to:
  /// **'Lấy trước'**
  String get psPickupBefore;

  /// No description provided for @ocPaidRefund.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã thanh toán: {amount} sẽ được hoàn bằng chuyển khoản sau khi admin duyệt. Hãy kiểm tra tài khoản ngân hàng nhận tiền trong Hồ sơ.'**
  String ocPaidRefund(Object amount);

  /// No description provided for @ocDroneFee.
  ///
  /// In vi, this message translates to:
  /// **'phí giao drone'**
  String get ocDroneFee;

  /// No description provided for @ocUnpaidNoFee.
  ///
  /// In vi, this message translates to:
  /// **'Đơn chưa thanh toán nên không phát sinh phí.'**
  String get ocUnpaidNoFee;

  /// No description provided for @ocTitle.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ đơn giao drone?'**
  String get ocTitle;

  /// No description provided for @ocBody.
  ///
  /// In vi, this message translates to:
  /// **'Đơn {code} sẽ bị huỷ và ô nhận đã giữ cho đơn được nhả. {refund}'**
  String ocBody(Object code, Object refund);

  /// No description provided for @ocRefundPending.
  ///
  /// In vi, this message translates to:
  /// **'Đã huỷ đơn. Yêu cầu hoàn tiền đã được ghi nhận, admin sẽ chuyển khoản cho bạn.'**
  String get ocRefundPending;

  /// No description provided for @ocRefunded.
  ///
  /// In vi, this message translates to:
  /// **'Đã huỷ đơn. Tiền đã được chuyển khoản hoàn cho bạn.'**
  String get ocRefunded;

  /// No description provided for @ocPaidNoRefund.
  ///
  /// In vi, this message translates to:
  /// **'Đã huỷ đơn. Chưa ghi nhận được yêu cầu hoàn tiền, vui lòng liên hệ hỗ trợ.'**
  String get ocPaidNoRefund;

  /// No description provided for @ocCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã huỷ đơn.'**
  String get ocCancelled;

  /// No description provided for @ocAlreadyAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Đội bay đã tiếp nhận nên đơn không còn huỷ được trong ứng dụng.'**
  String get ocAlreadyAccepted;

  /// No description provided for @ocOwnerOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ người đặt đơn mới huỷ được đơn này.'**
  String get ocOwnerOnly;

  /// No description provided for @lmTitleSimulated.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi drone · mô phỏng'**
  String get lmTitleSimulated;

  /// No description provided for @lmSignalLost.
  ///
  /// In vi, this message translates to:
  /// **'Mất tín hiệu · vị trí lúc {time}'**
  String lmSignalLost(Object time);

  /// No description provided for @lmConnecting.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối tới drone...'**
  String get lmConnecting;

  /// No description provided for @lmNoPosition.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nhận được vị trí drone. Đang thử lại...'**
  String get lmNoPosition;

  /// No description provided for @lmOnTheWay.
  ///
  /// In vi, this message translates to:
  /// **'Đang trên đường tới tủ nhận'**
  String get lmOnTheWay;

  /// No description provided for @lmAlmostThere.
  ///
  /// In vi, this message translates to:
  /// **'Sắp tới nơi'**
  String get lmAlmostThere;

  /// No description provided for @lmEta.
  ///
  /// In vi, this message translates to:
  /// **'Dự kiến đến'**
  String get lmEta;

  /// No description provided for @lmSpeed.
  ///
  /// In vi, this message translates to:
  /// **'Tốc độ'**
  String get lmSpeed;

  /// No description provided for @lmLiveSimulated.
  ///
  /// In vi, this message translates to:
  /// **'mô phỏng · cập nhật trực tiếp'**
  String get lmLiveSimulated;

  /// No description provided for @lmLiveUpdates.
  ///
  /// In vi, this message translates to:
  /// **'cập nhật trực tiếp'**
  String get lmLiveUpdates;

  /// No description provided for @clCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã copy toạ độ {coords}'**
  String clCopied(Object coords);

  /// No description provided for @clDronePosition.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí drone · {note}'**
  String clDronePosition(Object note);

  /// No description provided for @clCopyCoords.
  ///
  /// In vi, this message translates to:
  /// **'Copy toạ độ'**
  String get clCopyCoords;

  /// No description provided for @clPickupPin.
  ///
  /// In vi, this message translates to:
  /// **'Điểm lấy hàng người gửi ghim'**
  String get clPickupPin;

  /// No description provided for @clTechnician.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí kỹ thuật viên lúc đó'**
  String get clTechnician;

  /// No description provided for @clSourceLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tại trạm/tủ gửi'**
  String get clSourceLocker;

  /// No description provided for @clDroneGps.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí drone (GPS)'**
  String get clDroneGps;

  /// No description provided for @clDroneSim.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí drone (mô phỏng)'**
  String get clDroneSim;

  /// No description provided for @clEstimatedRoute.
  ///
  /// In vi, this message translates to:
  /// **'Ước theo chặng (đơn cũ, không có GPS)'**
  String get clEstimatedRoute;

  /// No description provided for @clDestination.
  ///
  /// In vi, this message translates to:
  /// **'Tại tủ nhận'**
  String get clDestination;

  /// No description provided for @clAtEvent.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí lúc ghi mốc'**
  String get clAtEvent;

  /// No description provided for @lpIntro.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tủ nhận hàng (ưu tiên sắp xếp gần bạn nhất). Hệ thống tự chọn tủ bay và KTV đến lấy kiện tại nhà.'**
  String get lpIntro;

  /// No description provided for @lpLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách tủ: {error}'**
  String lpLoadFailed(Object error);

  /// No description provided for @lpNoLockers.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tủ nào trên hệ thống.'**
  String get lpNoLockers;

  /// No description provided for @lpDistance.
  ///
  /// In vi, this message translates to:
  /// **'Cách bạn {distance}'**
  String lpDistance(Object distance);

  /// No description provided for @lpChecking.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra ô drone nhận'**
  String get lpChecking;

  /// No description provided for @lpFreeSlots.
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} ô drone nhận trống'**
  String lpFreeSlots(Object count);

  /// No description provided for @lpUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Tạm không gửi drone: {reason}'**
  String lpUnavailable(Object reason);

  /// No description provided for @asTitle.
  ///
  /// In vi, this message translates to:
  /// **'Drone sắp đến nơi'**
  String get asTitle;

  /// No description provided for @asPrepare.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chuẩn bị ra nhận hàng.'**
  String get asPrepare;

  /// No description provided for @asDroneCode.
  ///
  /// In vi, this message translates to:
  /// **'\nMã drone: {code}'**
  String asDroneCode(Object code);

  /// No description provided for @asEta.
  ///
  /// In vi, this message translates to:
  /// **'Dự kiến: {eta}'**
  String asEta(Object eta);

  /// No description provided for @opPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đã thanh toán. Đội bay sẽ tiếp nhận đơn của bạn.'**
  String get opPaid;

  /// No description provided for @opPending.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ xác nhận thanh toán, trạng thái sẽ tự cập nhật.'**
  String get opPending;

  /// No description provided for @opFailed.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán chưa thành công. Đơn vẫn được giữ, bạn có thể thanh toán lại.'**
  String get opFailed;

  /// No description provided for @opUnpaid.
  ///
  /// In vi, this message translates to:
  /// **'Đơn drone chưa thanh toán. Thanh toán để đội bay tiếp nhận.'**
  String get opUnpaid;

  /// No description provided for @tlMovedAfter.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sau {duration}'**
  String tlMovedAfter(Object duration);

  /// No description provided for @tlInStageFor.
  ///
  /// In vi, this message translates to:
  /// **'Đã ở chặng này {duration}'**
  String tlInStageFor(Object duration);

  /// No description provided for @tlNotYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa diễn ra'**
  String get tlNotYet;

  /// No description provided for @rbChooseBank.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn ngân hàng'**
  String get rbChooseBank;

  /// No description provided for @rbSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu thông tin tài khoản nhận hoàn tiền thành công'**
  String get rbSaved;

  /// No description provided for @rbSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể lưu thông tin. Vui lòng kiểm tra lại'**
  String get rbSaveFailed;

  /// No description provided for @rbOneTimeSetup.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt 1 lần duy nhất'**
  String get rbOneTimeSetup;

  /// No description provided for @rbIntro.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống sẽ chuyển khoản hoàn tiền trực tiếp vào tài khoản này khi đơn hàng gặp sự cố (tủ kẹt, drone hủy, đơn giặt lỗi...). Bạn không cần phải nhập lại nhiều lần.'**
  String get rbIntro;

  /// No description provided for @rbBeneficiaryBank.
  ///
  /// In vi, this message translates to:
  /// **'Ngân hàng thụ hưởng'**
  String get rbBeneficiaryBank;

  /// No description provided for @rbChooseBankShort.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngân hàng'**
  String get rbChooseBankShort;

  /// No description provided for @rbAccountNumber.
  ///
  /// In vi, this message translates to:
  /// **'Số tài khoản ngân hàng'**
  String get rbAccountNumber;

  /// No description provided for @rbAccountNumberHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số tài khoản của bạn'**
  String get rbAccountNumberHint;

  /// No description provided for @rbEnterAccountNumber.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập số tài khoản'**
  String get rbEnterAccountNumber;

  /// No description provided for @rbInvalidAccountNumber.
  ///
  /// In vi, this message translates to:
  /// **'Số tài khoản không hợp lệ'**
  String get rbInvalidAccountNumber;

  /// No description provided for @rbHolderName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên chủ tài khoản'**
  String get rbHolderName;

  /// No description provided for @rbHolderHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: NGUYEN VAN A'**
  String get rbHolderHint;

  /// No description provided for @rbEnterHolder.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên chủ tài khoản'**
  String get rbEnterHolder;

  /// No description provided for @rbUpdate.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật tài khoản'**
  String get rbUpdate;

  /// No description provided for @rbSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu tài khoản hoàn tiền'**
  String get rbSave;

  /// No description provided for @rbSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo tên hoặc mã ngân hàng...'**
  String get rbSearchHint;

  /// No description provided for @rfCantPickImage.
  ///
  /// In vi, this message translates to:
  /// **'Không thể chọn ảnh: {error}'**
  String rfCantPickImage(Object error);

  /// No description provided for @rfChooseOrder.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn đơn hàng cần hoàn tiền'**
  String get rfChooseOrder;

  /// No description provided for @rfInvalidOrder.
  ///
  /// In vi, this message translates to:
  /// **'Mã đơn hàng không hợp lệ'**
  String get rfInvalidOrder;

  /// No description provided for @rfEnterReason.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do yêu cầu hoàn tiền'**
  String get rfEnterReason;

  /// No description provided for @rfEnterBank.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng điền đầy đủ thông tin tài khoản ngân hàng nhận tiền'**
  String get rfEnterBank;

  /// No description provided for @rfSending.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi yêu cầu hoàn tiền...'**
  String get rfSending;

  /// No description provided for @rfSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi yêu cầu hoàn tiền thành công!'**
  String get rfSent;

  /// No description provided for @rfError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi: {message}'**
  String rfError(Object message);

  /// No description provided for @rfSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý và tạo yêu cầu hoàn tiền cho đơn hàng'**
  String get rfSubtitle;

  /// No description provided for @rfMyRequests.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu của tôi'**
  String get rfMyRequests;

  /// No description provided for @rfNewRequest.
  ///
  /// In vi, this message translates to:
  /// **'Tạo yêu cầu mới'**
  String get rfNewRequest;

  /// No description provided for @rfEmptyRecent.
  ///
  /// In vi, this message translates to:
  /// **'Không có yêu cầu hoàn tiền nào trong 7 ngày gần đây.'**
  String get rfEmptyRecent;

  /// No description provided for @rfEmptyPending.
  ///
  /// In vi, this message translates to:
  /// **'Không có yêu cầu hoàn tiền nào đang chờ xử lý.'**
  String get rfEmptyPending;

  /// No description provided for @rfEmptyCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có yêu cầu hoàn tiền nào đã được chuyển khoản thành công.'**
  String get rfEmptyCompleted;

  /// No description provided for @rfEmptyRejected.
  ///
  /// In vi, this message translates to:
  /// **'Không có yêu cầu hoàn tiền nào bị từ chối.'**
  String get rfEmptyRejected;

  /// No description provided for @rfEmptyCanceled.
  ///
  /// In vi, this message translates to:
  /// **'Không có yêu cầu hoàn tiền nào đã hủy.'**
  String get rfEmptyCanceled;

  /// No description provided for @rfEmptyHint.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể tạo yêu cầu hoàn tiền mới từ tab bên cạnh.'**
  String get rfEmptyHint;

  /// No description provided for @rfNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có yêu cầu hoàn tiền nào'**
  String get rfNone;

  /// No description provided for @rfNoneHint.
  ///
  /// In vi, this message translates to:
  /// **'Khi gặp sự cố tủ không mở, drone huỷ chuyến hoặc sự cố giặt ủi, bạn có thể tạo yêu cầu hoàn tiền tại đây.'**
  String get rfNoneHint;

  /// No description provided for @rfCreateNow.
  ///
  /// In vi, this message translates to:
  /// **'Tạo yêu cầu hoàn tiền ngay'**
  String get rfCreateNow;

  /// No description provided for @rfNoneShort.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có yêu cầu hoàn tiền'**
  String get rfNoneShort;

  /// No description provided for @rfNoMatch.
  ///
  /// In vi, this message translates to:
  /// **'Không có yêu cầu phù hợp'**
  String get rfNoMatch;

  /// No description provided for @rfTicketHash.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu hoàn tiền #{id}'**
  String rfTicketHash(Object id);

  /// No description provided for @rfSentAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian gửi'**
  String get rfSentAt;

  /// No description provided for @rfHasTransferSlip.
  ///
  /// In vi, this message translates to:
  /// **'Có UNC'**
  String get rfHasTransferSlip;

  /// No description provided for @rfHasPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Có ảnh'**
  String get rfHasPhoto;

  /// No description provided for @rfViewDetail.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết'**
  String get rfViewDetail;

  /// No description provided for @rfDetailSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết yêu cầu & thông tin chuyển khoản'**
  String get rfDetailSubtitle;

  /// No description provided for @rfTransferDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất chuyển khoản thành công'**
  String get rfTransferDone;

  /// No description provided for @rfRejectedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu hoàn tiền đã bị từ chối'**
  String get rfRejectedTitle;

  /// No description provided for @rfAwaitingAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ Admin đối soát và chuyển khoản'**
  String get rfAwaitingAdmin;

  /// No description provided for @rfInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin hoàn tiền'**
  String get rfInfo;

  /// No description provided for @rfOrderCodeCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép mã đơn hàng'**
  String get rfOrderCodeCopied;

  /// No description provided for @rfAccountHolder.
  ///
  /// In vi, this message translates to:
  /// **'Chủ tài khoản'**
  String get rfAccountHolder;

  /// No description provided for @rfReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do hoàn tiền'**
  String get rfReason;

  /// No description provided for @rfRateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mức hoàn (theo đơn)'**
  String get rfRateLabel;

  /// No description provided for @rfRateValue.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn {pct} ({amount} / {base})'**
  String rfRateValue(Object pct, Object amount, Object base);

  /// No description provided for @rfRateOnly.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn {pct}'**
  String rfRateOnly(Object pct);

  /// No description provided for @rfOriginalPaid.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền đơn đã thanh toán'**
  String get rfOriginalPaid;

  /// No description provided for @rfDeclaredValue.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị khai báo kiện hàng'**
  String get rfDeclaredValue;

  /// No description provided for @rfOrderTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng giá trị đơn hàng'**
  String get rfOrderTotal;

  /// No description provided for @nlViewRefunds.
  ///
  /// In vi, this message translates to:
  /// **'Xem yêu cầu hoàn tiền'**
  String get nlViewRefunds;

  /// No description provided for @rfTransferId.
  ///
  /// In vi, this message translates to:
  /// **'Mã GD chuyển tiền'**
  String get rfTransferId;

  /// No description provided for @rfTransferIdCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép mã giao dịch'**
  String get rfTransferIdCopied;

  /// No description provided for @rfRejectReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do từ chối'**
  String get rfRejectReason;

  /// No description provided for @rfEvidence.
  ///
  /// In vi, this message translates to:
  /// **'Chứng từ & Hình ảnh minh chứng'**
  String get rfEvidence;

  /// No description provided for @rfYourPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh minh chứng bạn đã gửi:'**
  String get rfYourPhotos;

  /// No description provided for @rfAdminSlip.
  ///
  /// In vi, this message translates to:
  /// **'Biên lai chuyển khoản từ Admin (UNC):'**
  String get rfAdminSlip;

  /// No description provided for @rfChooseOrderTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn đơn hàng cần hoàn tiền'**
  String get rfChooseOrderTitle;

  /// No description provided for @rfTapToChooseOrder.
  ///
  /// In vi, this message translates to:
  /// **'Bấm vào đây để chọn đơn hàng'**
  String get rfTapToChooseOrder;

  /// No description provided for @rfChoosePaidOrder.
  ///
  /// In vi, this message translates to:
  /// **'Chọn đơn đã thanh toán bạn cần yêu cầu hoàn tiền'**
  String get rfChoosePaidOrder;

  /// No description provided for @rfOrderValue.
  ///
  /// In vi, this message translates to:
  /// **'Đơn: {code}'**
  String rfOrderValue(Object code);

  /// No description provided for @rfAmountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền: '**
  String get rfAmountLabel;

  /// No description provided for @rfChange.
  ///
  /// In vi, this message translates to:
  /// **'Đổi'**
  String get rfChange;

  /// No description provided for @rfChoose.
  ///
  /// In vi, this message translates to:
  /// **'Chọn'**
  String get rfChoose;

  /// No description provided for @rfSavedDefault.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu mặc định'**
  String get rfSavedDefault;

  /// No description provided for @rfChooseReceivingBank.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngân hàng nhận tiền'**
  String get rfChooseReceivingBank;

  /// No description provided for @rfAccountNumberField.
  ///
  /// In vi, this message translates to:
  /// **'Số tài khoản nhận tiền'**
  String get rfAccountNumberField;

  /// No description provided for @rfAccountNumberHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số tài khoản'**
  String get rfAccountNumberHint;

  /// No description provided for @rfHolderField.
  ///
  /// In vi, this message translates to:
  /// **'Tên chủ tài khoản (viết hoa không dấu)'**
  String get rfHolderField;

  /// No description provided for @rfSaveAsDefault.
  ///
  /// In vi, this message translates to:
  /// **'Lưu làm tài khoản nhận hoàn tiền mặc định'**
  String get rfSaveAsDefault;

  /// No description provided for @rfReasonTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lý do yêu cầu hoàn tiền'**
  String get rfReasonTitle;

  /// No description provided for @rfQuickStuck.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi ô tủ kiosk (kẹt cửa / không mở được ô)'**
  String get rfQuickStuck;

  /// No description provided for @rfQuickDroneCancel.
  ///
  /// In vi, this message translates to:
  /// **'Drone huỷ chuyến bay'**
  String get rfQuickDroneCancel;

  /// No description provided for @rfQuickDoubleCharge.
  ///
  /// In vi, this message translates to:
  /// **'Trừ tiền trùng cổng thanh toán'**
  String get rfQuickDoubleCharge;

  /// No description provided for @rfQuickLaundry.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố dịch vụ giặt ủi'**
  String get rfQuickLaundry;

  /// No description provided for @rfReasonHint.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả chi tiết lý do và sự cố bạn gặp phải...'**
  String get rfReasonHint;

  /// No description provided for @rfEvidenceOptional.
  ///
  /// In vi, this message translates to:
  /// **'Hình ảnh minh chứng (tuỳ chọn)'**
  String get rfEvidenceOptional;

  /// No description provided for @rfTakePhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh'**
  String get rfTakePhoto;

  /// No description provided for @rfPickGallery.
  ///
  /// In vi, this message translates to:
  /// **'Chọn thư viện'**
  String get rfPickGallery;

  /// No description provided for @rfChangePhoto.
  ///
  /// In vi, this message translates to:
  /// **'Đổi ảnh khác'**
  String get rfChangePhoto;

  /// No description provided for @rfExpectedAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền hoàn dự kiến:'**
  String get rfExpectedAmount;

  /// No description provided for @rfSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi yêu cầu hoàn tiền'**
  String get rfSubmit;

  /// No description provided for @rfEvidenceDetail.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết hình ảnh minh chứng'**
  String get rfEvidenceDetail;

  /// No description provided for @rfRules.
  ///
  /// In vi, this message translates to:
  /// **'Quy tắc hoàn tiền'**
  String get rfRules;

  /// No description provided for @rfRulesIntro.
  ///
  /// In vi, this message translates to:
  /// **'Lock.R hỗ trợ hoàn tiền cho các trường hợp:'**
  String get rfRulesIntro;

  /// No description provided for @rfRule1.
  ///
  /// In vi, this message translates to:
  /// **'• Sự cố kỹ thuật ô tủ không mở được hoặc kẹt cửa > 30 phút.'**
  String get rfRule1;

  /// No description provided for @rfRule2.
  ///
  /// In vi, this message translates to:
  /// **'• Sự cố drone giao trễ vượt thời gian cam kết hoặc huỷ chuyến bay.'**
  String get rfRule2;

  /// No description provided for @rfRule3.
  ///
  /// In vi, this message translates to:
  /// **'• Lỗi cổng thanh toán trừ tiền 2 lần (double billing).'**
  String get rfRule3;

  /// No description provided for @rfRule4.
  ///
  /// In vi, this message translates to:
  /// **'• Hàng hoá/đồ giặt có sự cố từ đối tác giặt ủi.'**
  String get rfRule4;

  /// No description provided for @rfProcessingTime.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian xử lý:'**
  String get rfProcessingTime;

  /// No description provided for @rfProcessingBody.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị viên sẽ đối soát và thực hiện chuyển khoản trong vòng 24 giờ làm việc. Bạn sẽ nhận được thông báo kèm biên lai chuyển khoản (UNC) ngay trên ứng dụng.'**
  String get rfProcessingBody;

  /// No description provided for @rfNoOrders.
  ///
  /// In vi, this message translates to:
  /// **'Không có đơn hàng nào'**
  String get rfNoOrders;

  /// No description provided for @rfSelected.
  ///
  /// In vi, this message translates to:
  /// **'✓ Đang chọn'**
  String get rfSelected;

  /// No description provided for @rfChooseBeneficiary.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngân hàng thụ hưởng'**
  String get rfChooseBeneficiary;

  /// No description provided for @rfSearchBank.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm ngân hàng (mã, tên)...'**
  String get rfSearchBank;

  /// No description provided for @bankUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Không xác định được ngân hàng nhận tiền. Vui lòng quét mã QR bằng app ngân hàng.'**
  String get bankUnknown;

  /// No description provided for @bankCantOpen.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được {app}. Có thể máy chưa cài app — hãy quét mã QR bằng app ngân hàng của bạn.'**
  String bankCantOpen(Object app);

  /// No description provided for @bankTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán bằng app ngân hàng'**
  String get bankTitle;

  /// No description provided for @bankIntro.
  ///
  /// In vi, this message translates to:
  /// **'Chọn app ngân hàng của bạn. App ghi \"Tự điền…\" mở ra đã có sẵn số tài khoản, số tiền và nội dung — bạn chỉ cần xác nhận.'**
  String get bankIntro;

  /// No description provided for @bankSearch.
  ///
  /// In vi, this message translates to:
  /// **'Tìm ngân hàng'**
  String get bankSearch;

  /// No description provided for @bankLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách app ngân hàng.\nBạn có thể quét mã QR bằng app ngân hàng.'**
  String get bankLoadFailed;

  /// No description provided for @bankOpenApp.
  ///
  /// In vi, this message translates to:
  /// **'Mở {app}'**
  String bankOpenApp(String app);

  /// No description provided for @bankStepsSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu mã QR vào Thư viện ảnh và sao chép nội dung chuyển khoản.'**
  String get bankStepsSaved;

  /// No description provided for @bankStepsNotSaved.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được mã QR vào máy. Nội dung chuyển khoản đã được sao chép.'**
  String get bankStepsNotSaved;

  /// No description provided for @bankStepScanQr.
  ///
  /// In vi, this message translates to:
  /// **'Trong app ngân hàng, chọn \"Quét QR\".'**
  String get bankStepScanQr;

  /// No description provided for @bankStepPickImage.
  ///
  /// In vi, this message translates to:
  /// **'Bấm biểu tượng ảnh / Thư viện, chọn mã QR Lock.R vừa lưu — số tài khoản, số tiền, nội dung tự điền.'**
  String get bankStepPickImage;

  /// No description provided for @bankStepConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra số tiền {amount} rồi xác nhận chuyển.'**
  String bankStepConfirm(String amount);

  /// No description provided for @bankStepManual.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển {amount} tới tài khoản {account}.'**
  String bankStepManual(String amount, String account);

  /// No description provided for @bankStepPaste.
  ///
  /// In vi, this message translates to:
  /// **'Dán đúng nội dung chuyển khoản: {content}'**
  String bankStepPaste(String content);

  /// No description provided for @bankStepsBack.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển xong, quay lại Lock.R — đơn tự cập nhật.'**
  String get bankStepsBack;

  /// No description provided for @bankNoMatch.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy ngân hàng phù hợp'**
  String get bankNoMatch;

  /// No description provided for @simBusy.
  ///
  /// In vi, this message translates to:
  /// **'Đang giả lập…'**
  String get simBusy;

  /// No description provided for @simButton.
  ///
  /// In vi, this message translates to:
  /// **'Giả lập thanh toán (test)'**
  String get simButton;

  /// No description provided for @simFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không giả lập được'**
  String get simFailed;

  /// No description provided for @simTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giả lập đã chuyển khoản'**
  String get simTitle;

  /// No description provided for @simBody.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ dùng để test — không có tiền thật. Nhập ít hơn số cần trả để thử trường hợp chuyển thiếu.'**
  String get simBody;

  /// No description provided for @simReceived.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền đã nhận'**
  String get simReceived;

  /// No description provided for @simAction.
  ///
  /// In vi, this message translates to:
  /// **'Giả lập'**
  String get simAction;

  /// No description provided for @txSepay.
  ///
  /// In vi, this message translates to:
  /// **'Cổng SePay QR'**
  String get txSepay;

  /// No description provided for @txVnpay.
  ///
  /// In vi, this message translates to:
  /// **'Cổng VNPay'**
  String get txVnpay;

  /// No description provided for @txMomo.
  ///
  /// In vi, this message translates to:
  /// **'Ví MoMo'**
  String get txMomo;

  /// No description provided for @txWithdraw.
  ///
  /// In vi, this message translates to:
  /// **'Rút tiền'**
  String get txWithdraw;

  /// No description provided for @txTitleTopup.
  ///
  /// In vi, this message translates to:
  /// **'Nạp tiền vào ví'**
  String get txTitleTopup;

  /// No description provided for @txTitleWithdrawRefund.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tiền rút'**
  String get txTitleWithdrawRefund;

  /// No description provided for @txTitleWithdraw.
  ///
  /// In vi, this message translates to:
  /// **'Rút tiền về tài khoản ngân hàng'**
  String get txTitleWithdraw;

  /// No description provided for @txTitleRefund.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tiền vào ví'**
  String get txTitleRefund;

  /// No description provided for @txTitleAdjustPlus.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh số dư (cộng)'**
  String get txTitleAdjustPlus;

  /// No description provided for @txTitleAdjustMinus.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh số dư (trừ)'**
  String get txTitleAdjustMinus;

  /// No description provided for @txTitleOrderWallet.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán đơn bằng ví'**
  String get txTitleOrderWallet;

  /// No description provided for @txTitleOrderVia.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán đơn qua {method}'**
  String txTitleOrderVia(Object method);

  /// No description provided for @txTitleIn.
  ///
  /// In vi, this message translates to:
  /// **'Tiền vào ví'**
  String get txTitleIn;

  /// No description provided for @txTitleOut.
  ///
  /// In vi, this message translates to:
  /// **'Tiền ra khỏi ví'**
  String get txTitleOut;

  /// No description provided for @txSvcLaundry.
  ///
  /// In vi, this message translates to:
  /// **'Giặt sấy'**
  String get txSvcLaundry;

  /// No description provided for @txSvcOrder.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán đơn'**
  String get txSvcOrder;

  /// No description provided for @txSvcTopup.
  ///
  /// In vi, this message translates to:
  /// **'Nạp tiền ví'**
  String get txSvcTopup;

  /// No description provided for @txSvcAdjust.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh số dư'**
  String get txSvcAdjust;

  /// No description provided for @txLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được lịch sử giao dịch.'**
  String get txLoadFailed;

  /// No description provided for @txHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử giao dịch'**
  String get txHistory;

  /// No description provided for @txSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Các khoản thanh toán & chi tiêu của bạn'**
  String get txSubtitle;

  /// No description provided for @txStats.
  ///
  /// In vi, this message translates to:
  /// **'Thống kê chi tiêu'**
  String get txStats;

  /// No description provided for @txThisMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng này'**
  String get txThisMonth;

  /// No description provided for @txThisYear.
  ///
  /// In vi, this message translates to:
  /// **'Năm nay'**
  String get txThisYear;

  /// No description provided for @txTotalSpent.
  ///
  /// In vi, this message translates to:
  /// **'Tổng chi tiêu'**
  String get txTotalSpent;

  /// No description provided for @txTotalIn.
  ///
  /// In vi, this message translates to:
  /// **'Tổng tiền vào'**
  String get txTotalIn;

  /// No description provided for @txNet.
  ///
  /// In vi, this message translates to:
  /// **'Biến động ròng:'**
  String get txNet;

  /// No description provided for @txByMethod.
  ///
  /// In vi, this message translates to:
  /// **'Tổng tiền theo hình thức'**
  String get txByMethod;

  /// No description provided for @txByService.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết theo từng dịch vụ'**
  String get txByService;

  /// No description provided for @txMethod.
  ///
  /// In vi, this message translates to:
  /// **'Hình thức'**
  String get txMethod;

  /// No description provided for @txSvcSmartRental.
  ///
  /// In vi, this message translates to:
  /// **'Thuê tủ thông minh'**
  String get txSvcSmartRental;

  /// No description provided for @txSvcSend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đồ / Giao nhận'**
  String get txSvcSend;

  /// No description provided for @txSvcLaundryLocker.
  ///
  /// In vi, this message translates to:
  /// **'Giặt sấy tủ'**
  String get txSvcLaundryLocker;

  /// No description provided for @txSvcWithdrawBank.
  ///
  /// In vi, this message translates to:
  /// **'Rút tiền về STK'**
  String get txSvcWithdrawBank;

  /// No description provided for @txSvcOtherOrder.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán đơn khác'**
  String get txSvcOtherOrder;

  /// No description provided for @txCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} giao dịch'**
  String txCount(int count);

  /// No description provided for @txAllMethods.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả hình thức'**
  String get txAllMethods;

  /// No description provided for @txSepayShort.
  ///
  /// In vi, this message translates to:
  /// **'Cổng SePay'**
  String get txSepayShort;

  /// No description provided for @txFilterByMethod.
  ///
  /// In vi, this message translates to:
  /// **'Lọc theo hình thức giao dịch'**
  String get txFilterByMethod;

  /// No description provided for @txAllCount.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả ({count} GD):'**
  String txAllCount(Object count);

  /// No description provided for @txFilterCount.
  ///
  /// In vi, this message translates to:
  /// **'{label} ({count} GD):'**
  String txFilterCount(Object label, Object count);

  /// No description provided for @txLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải lịch sử giao dịch...'**
  String get txLoading;

  /// No description provided for @txNone.
  ///
  /// In vi, this message translates to:
  /// **'Không có giao dịch nào'**
  String get txNone;

  /// No description provided for @txNoMatch.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy giao dịch theo bộ lọc đã chọn'**
  String get txNoMatch;

  /// No description provided for @txWithdrawRequest.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu rút tiền'**
  String get txWithdrawRequest;

  /// No description provided for @txMethodLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hình thức GD'**
  String get txMethodLabel;

  /// No description provided for @txType.
  ///
  /// In vi, this message translates to:
  /// **'Loại'**
  String get txType;

  /// No description provided for @txDirection.
  ///
  /// In vi, this message translates to:
  /// **'Chiều tiền'**
  String get txDirection;

  /// No description provided for @txCredit.
  ///
  /// In vi, this message translates to:
  /// **'Cộng vào ví'**
  String get txCredit;

  /// No description provided for @txDebit.
  ///
  /// In vi, this message translates to:
  /// **'Trừ từ ví'**
  String get txDebit;

  /// No description provided for @txDirect.
  ///
  /// In vi, this message translates to:
  /// **'Trả trực tiếp qua cổng'**
  String get txDirect;

  /// No description provided for @txId.
  ///
  /// In vi, this message translates to:
  /// **'Mã GD'**
  String get txId;

  /// No description provided for @txBalanceAfter.
  ///
  /// In vi, this message translates to:
  /// **'Số dư ví sau GD'**
  String get txBalanceAfter;

  /// No description provided for @commonUser.
  ///
  /// In vi, this message translates to:
  /// **'Người dùng'**
  String get commonUser;

  /// No description provided for @commonDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get commonDelete;

  /// No description provided for @commonUpdateNow.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật ngay'**
  String get commonUpdateNow;

  /// No description provided for @reminderFieldEmail.
  ///
  /// In vi, this message translates to:
  /// **'email'**
  String get reminderFieldEmail;

  /// No description provided for @reminderFieldPhone.
  ///
  /// In vi, this message translates to:
  /// **'số điện thoại'**
  String get reminderFieldPhone;

  /// No description provided for @reminderMissing.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản của bạn chưa có {fields}.'**
  String reminderMissing(Object fields);

  /// No description provided for @reminderTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bổ sung thông tin tài khoản'**
  String get reminderTitle;

  /// No description provided for @reminderBody.
  ///
  /// In vi, this message translates to:
  /// **'{missing} Thêm vào để nhận mã mở tủ, thông báo đơn hàng và khôi phục tài khoản khi cần.'**
  String reminderBody(Object missing);

  /// No description provided for @reminderLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau (nhắc lại sau {days} ngày)'**
  String reminderLater(Object days);

  /// No description provided for @loyEarn.
  ///
  /// In vi, this message translates to:
  /// **'Tích điểm đơn hàng{order}'**
  String loyEarn(Object order);

  /// No description provided for @loyRedeem.
  ///
  /// In vi, this message translates to:
  /// **'Dùng điểm thanh toán đơn{order}'**
  String loyRedeem(Object order);

  /// No description provided for @loyRedeemRefund.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn điểm đơn huỷ{order}'**
  String loyRedeemRefund(Object order);

  /// No description provided for @loyEarnReversal.
  ///
  /// In vi, this message translates to:
  /// **'Thu hồi điểm đơn được hoàn tiền{order}'**
  String loyEarnReversal(Object order);

  /// No description provided for @loyVoucherExchange.
  ///
  /// In vi, this message translates to:
  /// **'Đổi điểm lấy voucher'**
  String get loyVoucherExchange;

  /// No description provided for @loyVoucherRefund.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn điểm đổi voucher'**
  String get loyVoucherRefund;

  /// No description provided for @loyExchange.
  ///
  /// In vi, this message translates to:
  /// **'Đổi điểm'**
  String get loyExchange;

  /// No description provided for @loyAdjustment.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh điểm'**
  String get loyAdjustment;

  /// No description provided for @loyChange.
  ///
  /// In vi, this message translates to:
  /// **'Biến động điểm'**
  String get loyChange;

  /// No description provided for @pwEnterCurrent.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mật khẩu hiện tại'**
  String get pwEnterCurrent;

  /// No description provided for @pwEnterNew.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mật khẩu mới'**
  String get pwEnterNew;

  /// No description provided for @pwMinLength.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới phải có ít nhất {min} ký tự'**
  String pwMinLength(Object min);

  /// No description provided for @pwSameAsCurrent.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới không được trùng mật khẩu hiện tại'**
  String get pwSameAsCurrent;

  /// No description provided for @pwConfirmMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu xác nhận chưa khớp'**
  String get pwConfirmMismatch;

  /// No description provided for @pwCurrentWrong.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại không đúng'**
  String get pwCurrentWrong;

  /// No description provided for @pwChangeFailed.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu thất bại. Vui lòng thử lại.'**
  String get pwChangeFailed;

  /// No description provided for @nameMin.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên phải có ít nhất {min} ký tự'**
  String nameMin(Object min);

  /// No description provided for @nameMax.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên không được quá {max} ký tự'**
  String nameMax(Object max);

  /// No description provided for @nameLettersOnly.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên chỉ gồm chữ cái và khoảng trắng'**
  String get nameLettersOnly;

  /// No description provided for @nameRealName.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên thật của bạn'**
  String get nameRealName;

  /// No description provided for @profErrPhoneUsed.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại này đã được dùng cho tài khoản khác'**
  String get profErrPhoneUsed;

  /// No description provided for @profErrEmailUsed.
  ///
  /// In vi, this message translates to:
  /// **'Email này đã được dùng cho tài khoản khác'**
  String get profErrEmailUsed;

  /// No description provided for @profErrLoginUpdate.
  ///
  /// In vi, this message translates to:
  /// **'Không cập nhật được tài khoản đăng nhập, vui lòng thử lại'**
  String get profErrLoginUpdate;

  /// No description provided for @profErrUpdateFailed.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật hồ sơ thất bại. Vui lòng thử lại.'**
  String get profErrUpdateFailed;

  /// No description provided for @avTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh không được vượt quá 5MB (kích thước hiện tại: {size}MB)'**
  String avTooLarge(Object size);

  /// No description provided for @avTooSmall.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh phải có kích thước tối thiểu {min}x{min}px (kích thước hiện tại: {width}x{height}px)'**
  String avTooSmall(Object min, Object width, Object height);

  /// No description provided for @avTooBig.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh không được vượt quá {max}x{max}px (kích thước hiện tại: {width}x{height}px)'**
  String avTooBig(Object max, Object width, Object height);

  /// No description provided for @avUnknownFormat.
  ///
  /// In vi, this message translates to:
  /// **'Không thể xác định định dạng file'**
  String get avUnknownFormat;

  /// No description provided for @avFormats.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ hỗ trợ định dạng JPG, PNG, WebP'**
  String get avFormats;

  /// No description provided for @avNotFound.
  ///
  /// In vi, this message translates to:
  /// **'File không tồn tại'**
  String get avNotFound;

  /// No description provided for @avCantCheck.
  ///
  /// In vi, this message translates to:
  /// **'Không thể kiểm tra file: {error}'**
  String avCantCheck(Object error);

  /// No description provided for @pwStrengthEnter.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu'**
  String get pwStrengthEnter;

  /// No description provided for @pwStrengthWeak.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu yếu'**
  String get pwStrengthWeak;

  /// No description provided for @pwStrengthMedium.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu trung bình'**
  String get pwStrengthMedium;

  /// No description provided for @pwStrengthStrong.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mạnh'**
  String get pwStrengthStrong;

  /// No description provided for @pwStrengthVeryStrong.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu rất mạnh'**
  String get pwStrengthVeryStrong;

  /// No description provided for @pwMin8.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu phải có ít nhất 8 ký tự'**
  String get pwMin8;

  /// No description provided for @pwNeedUpper.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu phải có ít nhất 1 chữ cái viết hoa'**
  String get pwNeedUpper;

  /// No description provided for @pwNeedLower.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu phải có ít nhất 1 chữ cái viết thường'**
  String get pwNeedLower;

  /// No description provided for @pwNeedNumber.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu phải có ít nhất 1 số'**
  String get pwNeedNumber;

  /// No description provided for @pwNeedSpecial.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu phải có ít nhất 1 ký tự đặc biệt'**
  String get pwNeedSpecial;

  /// No description provided for @pwConfirmNew.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng xác nhận mật khẩu mới'**
  String get pwConfirmNew;

  /// No description provided for @pwConfirmNotMatch.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu xác nhận không khớp'**
  String get pwConfirmNotMatch;

  /// No description provided for @pwReq8.
  ///
  /// In vi, this message translates to:
  /// **'Ít nhất 8 ký tự'**
  String get pwReq8;

  /// No description provided for @pwReqUpper.
  ///
  /// In vi, this message translates to:
  /// **'Ít nhất 1 chữ viết hoa'**
  String get pwReqUpper;

  /// No description provided for @pwReqLower.
  ///
  /// In vi, this message translates to:
  /// **'Ít nhất 1 chữ viết thường'**
  String get pwReqLower;

  /// No description provided for @pwReqNumber.
  ///
  /// In vi, this message translates to:
  /// **'Ít nhất 1 số'**
  String get pwReqNumber;

  /// No description provided for @pwReqSpecial.
  ///
  /// In vi, this message translates to:
  /// **'Ít nhất 1 ký tự đặc biệt'**
  String get pwReqSpecial;

  /// No description provided for @loyInvalidData.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu điểm thưởng không hợp lệ'**
  String get loyInvalidData;

  /// No description provided for @pwChangeNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ đổi mật khẩu từ ứng dụng. Vui lòng thử lại sau.'**
  String get pwChangeNotSupported;

  /// No description provided for @avWaitSync.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng đợi quá trình đồng bộ hoàn tất'**
  String get avWaitSync;

  /// No description provided for @avChooseAvatar.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh đại diện'**
  String get avChooseAvatar;

  /// No description provided for @avEditAvatar.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa ảnh đại diện'**
  String get avEditAvatar;

  /// No description provided for @avCamera.
  ///
  /// In vi, this message translates to:
  /// **'camera'**
  String get avCamera;

  /// No description provided for @avGallery.
  ///
  /// In vi, this message translates to:
  /// **'thư viện ảnh'**
  String get avGallery;

  /// No description provided for @avCantAccess.
  ///
  /// In vi, this message translates to:
  /// **'Không thể truy cập {source}. Vui lòng cấp quyền trong cài đặt.'**
  String avCantAccess(Object source);

  /// No description provided for @avSelected.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh đã được chọn. Nhấn \"Lưu ảnh đại diện\" để cập nhật.'**
  String get avSelected;

  /// No description provided for @avNothingToUpload.
  ///
  /// In vi, this message translates to:
  /// **'Không có ảnh nào để tải lên'**
  String get avNothingToUpload;

  /// No description provided for @avNoAccount.
  ///
  /// In vi, this message translates to:
  /// **'Không xác định được tài khoản để cập nhật ảnh đại diện'**
  String get avNoAccount;

  /// No description provided for @avInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh không hợp lệ'**
  String get avInvalid;

  /// No description provided for @avUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật ảnh đại diện thành công!'**
  String get avUpdated;

  /// No description provided for @avCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy thay đổi ảnh đại diện'**
  String get avCancelled;

  /// No description provided for @avChooseSource.
  ///
  /// In vi, this message translates to:
  /// **'Chọn nguồn ảnh'**
  String get avChooseSource;

  /// No description provided for @avLibrary.
  ///
  /// In vi, this message translates to:
  /// **'Thư viện'**
  String get avLibrary;

  /// No description provided for @avUploading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải lên'**
  String get avUploading;

  /// No description provided for @avProgress.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành {percent}'**
  String avProgress(Object percent);

  /// No description provided for @avPleaseWait.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng đợi trong giây lát'**
  String get avPleaseWait;

  /// No description provided for @epUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật thành công!'**
  String get epUpdated;

  /// No description provided for @epSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được hồ sơ'**
  String get epSaveFailed;

  /// No description provided for @epTakePhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh'**
  String get epTakePhoto;

  /// No description provided for @epFromGallery.
  ///
  /// In vi, this message translates to:
  /// **'Chọn từ thư viện'**
  String get epFromGallery;

  /// No description provided for @epRemoveAvatar.
  ///
  /// In vi, this message translates to:
  /// **'Xoá ảnh đại diện'**
  String get epRemoveAvatar;

  /// No description provided for @epNoAccountPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Không xác định được tài khoản để cập nhật ảnh'**
  String get epNoAccountPhoto;

  /// No description provided for @epUpdatingAvatar.
  ///
  /// In vi, this message translates to:
  /// **'Đang cập nhật ảnh đại diện...'**
  String get epUpdatingAvatar;

  /// No description provided for @epAvatarUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật ảnh đại diện thành công'**
  String get epAvatarUpdated;

  /// No description provided for @epRemoveQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Xoá ảnh đại diện?'**
  String get epRemoveQuestion;

  /// No description provided for @epRemoveBody.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh đại diện hiện tại sẽ bị gỡ khỏi tài khoản.'**
  String get epRemoveBody;

  /// No description provided for @epRemoving.
  ///
  /// In vi, this message translates to:
  /// **'Đang xoá ảnh đại diện...'**
  String get epRemoving;

  /// No description provided for @epRemoved.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá ảnh đại diện'**
  String get epRemoved;

  /// No description provided for @epTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa hồ sơ'**
  String get epTitle;

  /// No description provided for @epSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật thông tin tài khoản'**
  String get epSubtitle;

  /// No description provided for @epNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập họ và tên'**
  String get epNameHint;

  /// No description provided for @epPhoneHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số điện thoại'**
  String get epPhoneHint;

  /// No description provided for @epInvalidPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại không hợp lệ'**
  String get epInvalidPhone;

  /// No description provided for @epEmailHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email'**
  String get epEmailHint;

  /// No description provided for @epLoginInfoNote.
  ///
  /// In vi, this message translates to:
  /// **'Đổi số điện thoại hoặc email cũng đổi thông tin dùng để đăng nhập.'**
  String get epLoginInfoNote;

  /// No description provided for @frSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký khuôn mặt thành công'**
  String get frSuccess;

  /// No description provided for @frFailed.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký thất bại'**
  String get frFailed;

  /// No description provided for @frNoCamera.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy camera trên thiết bị.'**
  String get frNoCamera;

  /// No description provided for @frCantOpenCamera.
  ///
  /// In vi, this message translates to:
  /// **'Không thể mở camera. Vui lòng kiểm tra quyền truy cập.'**
  String get frCantOpenCamera;

  /// No description provided for @frNoUser.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy thông tin người dùng'**
  String get frNoUser;

  /// No description provided for @frCaptureError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi trong quá trình chụp ảnh và đăng ký: {error}'**
  String frCaptureError(Object error);

  /// No description provided for @frSample.
  ///
  /// In vi, this message translates to:
  /// **'Lấy mẫu khuôn mặt'**
  String get frSample;

  /// No description provided for @frHoldPhone.
  ///
  /// In vi, this message translates to:
  /// **'Giữ điện thoại thẳng trước mặt và nhấn nút bên dưới để bắt đầu đăng ký.'**
  String get frHoldPhone;

  /// No description provided for @frCapturing.
  ///
  /// In vi, this message translates to:
  /// **'Đang chụp ảnh: {count}/{total}'**
  String frCapturing(Object count, Object total);

  /// No description provided for @frProcessing.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý đăng ký...'**
  String get frProcessing;

  /// No description provided for @frStartScan.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu quét'**
  String get frStartScan;

  /// No description provided for @fvSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực FaceID thành công'**
  String get fvSuccess;

  /// No description provided for @fvMatched.
  ///
  /// In vi, this message translates to:
  /// **'Nhận diện thành công ID: {id}'**
  String fvMatched(Object id);

  /// No description provided for @fvFailedRetry.
  ///
  /// In vi, this message translates to:
  /// **'Không thể xác thực FaceID. Vui lòng thử lại.'**
  String get fvFailedRetry;

  /// No description provided for @fvCameraError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể mở camera hoặc chụp ảnh xác thực.'**
  String get fvCameraError;

  /// No description provided for @fvFailed.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực thất bại'**
  String get fvFailed;

  /// No description provided for @fvUsePassword.
  ///
  /// In vi, this message translates to:
  /// **'Dùng mật khẩu'**
  String get fvUsePassword;

  /// No description provided for @fvVerifying.
  ///
  /// In vi, this message translates to:
  /// **'Đang xác thực...'**
  String get fvVerifying;

  /// No description provided for @fvLookStraight.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhìn thẳng vào camera và giữ yên điện thoại để hệ thống nhận diện khuôn mặt của bạn.'**
  String get fvLookStraight;

  /// No description provided for @fvNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng khuôn mặt hiện chưa được hỗ trợ.'**
  String get fvNotSupported;

  /// No description provided for @locChecking.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra...'**
  String get locChecking;

  /// No description provided for @locServiceOff.
  ///
  /// In vi, this message translates to:
  /// **'Định vị trên máy đang tắt'**
  String get locServiceOff;

  /// No description provided for @locGranted.
  ///
  /// In vi, this message translates to:
  /// **'Đã cấp quyền vị trí'**
  String get locGranted;

  /// No description provided for @locNotGranted.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cấp quyền vị trí'**
  String get locNotGranted;

  /// No description provided for @locDenied.
  ///
  /// In vi, this message translates to:
  /// **'Đã từ chối quyền vị trí'**
  String get locDenied;

  /// No description provided for @locCantOpenSettings.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được cài đặt. Vào Cài đặt của máy → Ứng dụng → Lock.R → Quyền để bật Vị trí.'**
  String get locCantOpenSettings;

  /// No description provided for @locCantOpenLocationSettings.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được cài đặt định vị của máy.'**
  String get locCantOpenLocationSettings;

  /// No description provided for @locSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập vị trí của ứng dụng'**
  String get locSubtitle;

  /// No description provided for @locAlways.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng được dùng vị trí mọi lúc.'**
  String get locAlways;

  /// No description provided for @locWhileInUse.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng được dùng vị trí khi đang mở.'**
  String get locWhileInUse;

  /// No description provided for @locTurnOnGps.
  ///
  /// In vi, this message translates to:
  /// **'Bật Định vị (GPS) trong cài đặt của máy để ứng dụng lấy được vị trí.'**
  String get locTurnOnGps;

  /// No description provided for @locGrantToFind.
  ///
  /// In vi, this message translates to:
  /// **'Cấp quyền để tìm tủ gần bạn và chỉ đường tới tủ.'**
  String get locGrantToFind;

  /// No description provided for @locBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã chặn quyền vị trí. Mở cài đặt ứng dụng để bật lại.'**
  String get locBlocked;

  /// No description provided for @locRecheck.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra lại'**
  String get locRecheck;

  /// No description provided for @locGrant.
  ///
  /// In vi, this message translates to:
  /// **'Cấp quyền vị trí'**
  String get locGrant;

  /// No description provided for @locOpenAppSettings.
  ///
  /// In vi, this message translates to:
  /// **'Mở cài đặt ứng dụng'**
  String get locOpenAppSettings;

  /// No description provided for @locTurnOn.
  ///
  /// In vi, this message translates to:
  /// **'Bật định vị'**
  String get locTurnOn;

  /// No description provided for @locChangeInSettings.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi trong cài đặt hệ thống'**
  String get locChangeInSettings;

  /// No description provided for @locUsesFor.
  ///
  /// In vi, this message translates to:
  /// **'Lock.R dùng vị trí để'**
  String get locUsesFor;

  /// No description provided for @locUseFind.
  ///
  /// In vi, this message translates to:
  /// **'Tìm cửa hàng / tủ gần bạn'**
  String get locUseFind;

  /// No description provided for @locUseDirections.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đường tới tủ'**
  String get locUseDirections;

  /// No description provided for @locUsePhotos.
  ///
  /// In vi, this message translates to:
  /// **'Gắn toạ độ vào ảnh khi báo sự cố'**
  String get locUsePhotos;

  /// No description provided for @loyHistoryNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ xem lịch sử điểm.'**
  String get loyHistoryNotSupported;

  /// No description provided for @loyNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ điểm thưởng. Vui lòng thử lại sau.'**
  String get loyNotSupported;

  /// No description provided for @loySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tích điểm khi đơn hàng hoàn tất'**
  String get loySubtitle;

  /// No description provided for @loyLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải điểm thưởng...'**
  String get loyLoading;

  /// No description provided for @loyHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử điểm'**
  String get loyHistory;

  /// No description provided for @loyEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có biến động điểm. Điểm được cộng tự động khi đơn hàng của bạn hoàn tất.'**
  String get loyEmpty;

  /// No description provided for @loyCurrent.
  ///
  /// In vi, this message translates to:
  /// **'Điểm hiện có'**
  String get loyCurrent;

  /// No description provided for @loyTier.
  ///
  /// In vi, this message translates to:
  /// **'Hạng {tier}'**
  String loyTier(Object tier);

  /// No description provided for @loyTopTier.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang ở hạng cao nhất.'**
  String get loyTopTier;

  /// No description provided for @loyToNext.
  ///
  /// In vi, this message translates to:
  /// **'Còn {points} điểm để lên hạng {tier}.'**
  String loyToNext(Object points, Object tier);

  /// No description provided for @loyLifetime.
  ///
  /// In vi, this message translates to:
  /// **'Tổng điểm đã tích: {points} điểm (dùng để xếp hạng, tiêu điểm không tụt hạng)'**
  String loyLifetime(Object points);

  /// No description provided for @polLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải nội dung'**
  String get polLoadFailed;

  /// No description provided for @pdTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cá nhân'**
  String get pdTitle;

  /// No description provided for @pdSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết tài khoản của bạn'**
  String get pdSubtitle;

  /// No description provided for @pdNoData.
  ///
  /// In vi, this message translates to:
  /// **'Không có dữ liệu'**
  String get pdNoData;

  /// No description provided for @pdStatusActive.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái tài khoản: Đang hoạt động'**
  String get pdStatusActive;

  /// No description provided for @pdStatusInactive.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái tài khoản: Chưa kích hoạt'**
  String get pdStatusInactive;

  /// No description provided for @pdStatusLocked.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái tài khoản: Đang bị khóa'**
  String get pdStatusLocked;

  /// No description provided for @pdDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản của bạn hiện đang bị vô hiệu hóa kỹ thuật. Vui lòng liên hệ hỗ trợ.'**
  String get pdDisabled;

  /// No description provided for @pdYourEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email của bạn'**
  String get pdYourEmail;

  /// No description provided for @pdNotUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cập nhật'**
  String get pdNotUpdated;

  /// No description provided for @pdPasswordNotSet.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu (chưa đặt — chạm để đặt)'**
  String get pdPasswordNotSet;

  /// No description provided for @pdNotSet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đặt'**
  String get pdNotSet;

  /// No description provided for @secNoBiometric.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị chưa đăng ký vân tay/khuôn mặt trong cài đặt hệ thống.'**
  String get secNoBiometric;

  /// No description provided for @secEnableReason.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực để bật khóa ứng dụng'**
  String get secEnableReason;

  /// No description provided for @secAuthFailed.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực không thành công'**
  String get secAuthFailed;

  /// No description provided for @secLockOn.
  ///
  /// In vi, this message translates to:
  /// **'Đã bật khóa ứng dụng bằng sinh trắc học'**
  String get secLockOn;

  /// No description provided for @secLockOff.
  ///
  /// In vi, this message translates to:
  /// **'Đã tắt khóa ứng dụng bằng sinh trắc học'**
  String get secLockOff;

  /// No description provided for @secPasswordSet.
  ///
  /// In vi, this message translates to:
  /// **'Đã đặt mật khẩu'**
  String get secPasswordSet;

  /// No description provided for @secPasswordChanged.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu thành công'**
  String get secPasswordChanged;

  /// No description provided for @secSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảo vệ tài khoản và thiết bị của bạn'**
  String get secSubtitle;

  /// No description provided for @secBiometricLock.
  ///
  /// In vi, this message translates to:
  /// **'Khóa ứng dụng bằng sinh trắc học'**
  String get secBiometricLock;

  /// No description provided for @secBiometricOn.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu vân tay/khuôn mặt mỗi khi mở app.'**
  String get secBiometricOn;

  /// No description provided for @secBiometricUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị chưa đăng ký sinh trắc học.'**
  String get secBiometricUnavailable;

  /// No description provided for @secLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được thông tin tài khoản: {error}'**
  String secLoadFailed(Object error);

  /// No description provided for @secChangePassword.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu'**
  String get secChangePassword;

  /// No description provided for @secSetPassword.
  ///
  /// In vi, this message translates to:
  /// **'Đặt mật khẩu'**
  String get secSetPassword;

  /// No description provided for @secChangeHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu hiện tại và mật khẩu mới. Các thiết bị khác sẽ phải đăng nhập lại.'**
  String get secChangeHint;

  /// No description provided for @secSetHint.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản của bạn đăng nhập bằng Google hoặc mã OTP nên chưa có mật khẩu. Đặt mật khẩu để có thể đăng nhập bằng email/số điện thoại và mật khẩu.'**
  String get secSetHint;

  /// No description provided for @secCurrentPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại'**
  String get secCurrentPassword;

  /// No description provided for @secMinChars.
  ///
  /// In vi, this message translates to:
  /// **'Ít nhất {min} ký tự'**
  String secMinChars(Object min);

  /// No description provided for @secConfirmNew.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận mật khẩu mới'**
  String get secConfirmNew;

  /// No description provided for @profSaveFailedNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu được. Kiểm tra mạng rồi thử lại.'**
  String get profSaveFailedNetwork;

  /// No description provided for @phSyncing.
  ///
  /// In vi, this message translates to:
  /// **'Đang đồng bộ...'**
  String get phSyncing;

  /// No description provided for @phSaveAvatar.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ảnh đại diện'**
  String get phSaveAvatar;

  /// No description provided for @tcTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản dịch vụ'**
  String get tcTitle;

  /// No description provided for @tcBody.
  ///
  /// In vi, this message translates to:
  /// **'Trước khi dùng Lock.R, vui lòng đọc và đồng ý với Điều khoản dịch vụ và Chính sách bảo mật. Điều khoản quy định việc thuê tủ, gửi và nhận hàng, giao hàng bằng drone, phí, hoàn tiền và bồi thường khi có sự cố.'**
  String get tcBody;

  /// No description provided for @tcReadTerms.
  ///
  /// In vi, this message translates to:
  /// **'Đọc Điều khoản dịch vụ'**
  String get tcReadTerms;

  /// No description provided for @tcReadPrivacy.
  ///
  /// In vi, this message translates to:
  /// **'Đọc Chính sách bảo mật'**
  String get tcReadPrivacy;

  /// No description provided for @tcAgreeCheckbox.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đã đọc và đồng ý với Điều khoản dịch vụ và Chính sách bảo mật của Lock.R.'**
  String get tcAgreeCheckbox;

  /// No description provided for @tcAgreeContinue.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý và tiếp tục'**
  String get tcAgreeContinue;

  /// No description provided for @legalTermsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Quy định khi thuê tủ, gửi hàng và giao bằng drone'**
  String get legalTermsSubtitle;

  /// No description provided for @legalPrivacySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu nào được thu thập và được bảo vệ ra sao'**
  String get legalPrivacySubtitle;

  /// No description provided for @legalContents.
  ///
  /// In vi, this message translates to:
  /// **'Mục lục'**
  String get legalContents;

  /// No description provided for @legalStatusAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã đồng ý'**
  String get legalStatusAccepted;

  /// No description provided for @legalStatusPending.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa đồng ý'**
  String get legalStatusPending;

  /// No description provided for @legalConsentAcceptedAt.
  ///
  /// In vi, this message translates to:
  /// **'Lúc {time}. Áp dụng cho cả Điều khoản dịch vụ và Chính sách bảo mật.'**
  String legalConsentAcceptedAt(Object time);

  /// No description provided for @legalConsentAcceptedBoth.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng cho cả Điều khoản dịch vụ và Chính sách bảo mật.'**
  String get legalConsentAcceptedBoth;

  /// No description provided for @legalConsentPendingBody.
  ///
  /// In vi, this message translates to:
  /// **'Đọc Điều khoản dịch vụ và Chính sách bảo mật, rồi đánh dấu đồng ý ở cuối trang.'**
  String get legalConsentPendingBody;

  /// No description provided for @legalBadgeAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Đã đồng ý'**
  String get legalBadgeAccepted;

  /// No description provided for @legalBadgePending.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đồng ý'**
  String get legalBadgePending;

  /// No description provided for @legalAgreeButton.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý'**
  String get legalAgreeButton;

  /// No description provided for @legalAcceptedToast.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận bạn đồng ý Điều khoản dịch vụ và Chính sách bảo mật'**
  String get legalAcceptedToast;

  /// No description provided for @authAgreeAnd.
  ///
  /// In vi, this message translates to:
  /// **' và '**
  String get authAgreeAnd;

  /// No description provided for @qlNotConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa xác nhận đăng nhập kiosk. Vui lòng quét lại mã trên kiosk.'**
  String get qlNotConfirmed;

  /// No description provided for @qlExpired.
  ///
  /// In vi, this message translates to:
  /// **'Mã đăng nhập đã hết hạn. Hãy tạo mã mới trên kiosk rồi quét lại.'**
  String get qlExpired;

  /// No description provided for @qlUsed.
  ///
  /// In vi, this message translates to:
  /// **'Mã đăng nhập này đã được dùng. Hãy tạo mã mới trên kiosk.'**
  String get qlUsed;

  /// No description provided for @qlInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Mã đăng nhập kiosk không hợp lệ hoặc đã hết hiệu lực.'**
  String get qlInvalid;

  /// No description provided for @qlInactive.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản của bạn đang bị khoá hoặc chưa kích hoạt nên không đăng nhập kiosk được.'**
  String get qlInactive;

  /// No description provided for @qlSessionExpired.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập trên app đã hết. Vui lòng đăng nhập lại rồi quét mã.'**
  String get qlSessionExpired;

  /// No description provided for @qlTooFast.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác quá nhanh. Vui lòng thử lại sau ít phút.'**
  String get qlTooFast;

  /// No description provided for @qlNoConnection.
  ///
  /// In vi, this message translates to:
  /// **'Không kết nối được máy chủ. Kiểm tra mạng rồi thử lại.'**
  String get qlNoConnection;

  /// No description provided for @qlNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ đăng nhập kiosk bằng mã QR. Vui lòng đăng nhập bằng số điện thoại trên kiosk.'**
  String get qlNotSupported;

  /// No description provided for @dnTitleEnRoute.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang giao hàng'**
  String get dnTitleEnRoute;

  /// No description provided for @dnTitleApproaching.
  ///
  /// In vi, this message translates to:
  /// **'Drone sắp đến'**
  String get dnTitleApproaching;

  /// No description provided for @dnTitleArrived.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã đến nơi'**
  String get dnTitleArrived;

  /// No description provided for @dnTitleDelivered.
  ///
  /// In vi, this message translates to:
  /// **'Giao hàng thành công'**
  String get dnTitleDelivered;

  /// No description provided for @dnTitleDelayed.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng bị chậm'**
  String get dnTitleDelayed;

  /// No description provided for @dnTitleFailed.
  ///
  /// In vi, this message translates to:
  /// **'Giao hàng không thành công'**
  String get dnTitleFailed;

  /// No description provided for @dnTitleUpdate.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật đơn hàng'**
  String get dnTitleUpdate;

  /// No description provided for @dnBodyEnRoute.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang trên đường giao hàng của bạn'**
  String get dnBodyEnRoute;

  /// No description provided for @dnBodyApproaching.
  ///
  /// In vi, this message translates to:
  /// **'Drone sắp đến nơi, vui lòng chuẩn bị ra nhận'**
  String get dnBodyApproaching;

  /// No description provided for @dnBodyArrived.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã đến nơi, vui lòng ra nhận hàng'**
  String get dnBodyArrived;

  /// No description provided for @dnBodyDelivered.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao hàng thành công. Cảm ơn bạn!'**
  String get dnBodyDelivered;

  /// No description provided for @dnBodyDelayedEta.
  ///
  /// In vi, this message translates to:
  /// **'Đơn của bạn đang bị chậm, dự kiến tới {eta}'**
  String dnBodyDelayedEta(Object eta);

  /// No description provided for @dnBodyDelayed.
  ///
  /// In vi, this message translates to:
  /// **'Đơn của bạn đang bị chậm so với dự kiến'**
  String get dnBodyDelayed;

  /// No description provided for @dnBodyFailed.
  ///
  /// In vi, this message translates to:
  /// **'Giao không thành công, drone đang quay về'**
  String get dnBodyFailed;

  /// No description provided for @dnBodyUpdate.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng của bạn có cập nhật mới'**
  String get dnBodyUpdate;

  /// No description provided for @nlSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật mới nhất từ Lock.R'**
  String get nlSubtitle;

  /// No description provided for @nlLoginRequired.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần đăng nhập để xem thông báo'**
  String get nlLoginRequired;

  /// No description provided for @nlReadAll.
  ///
  /// In vi, this message translates to:
  /// **'Đọc tất cả'**
  String get nlReadAll;

  /// No description provided for @nlLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải thông báo...'**
  String get nlLoading;

  /// No description provided for @nlAllSeen.
  ///
  /// In vi, this message translates to:
  /// **'Đã xem hết thông báo'**
  String get nlAllSeen;

  /// No description provided for @nlEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo nào'**
  String get nlEmpty;

  /// No description provided for @nlEmptyHint.
  ///
  /// In vi, this message translates to:
  /// **'Khi có thông báo mới, chúng sẽ xuất hiện ở đây'**
  String get nlEmptyHint;

  /// No description provided for @nlLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được thông báo'**
  String get nlLoadFailed;

  /// No description provided for @nlDeleteAllQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Xoá tất cả thông báo?'**
  String get nlDeleteAllQuestion;

  /// No description provided for @nlDeleteAllBody.
  ///
  /// In vi, this message translates to:
  /// **'Toàn bộ thông báo của tài khoản sẽ bị xoá và không khôi phục được.'**
  String get nlDeleteAllBody;

  /// No description provided for @nlDeleteAll.
  ///
  /// In vi, this message translates to:
  /// **'Xoá tất cả'**
  String get nlDeleteAll;

  /// No description provided for @nlDeletedAll.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá tất cả thông báo'**
  String get nlDeletedAll;

  /// No description provided for @nlJustNow.
  ///
  /// In vi, this message translates to:
  /// **'Vừa xong'**
  String get nlJustNow;

  /// No description provided for @nlMinutesAgo.
  ///
  /// In vi, this message translates to:
  /// **'{minutes} phút trước'**
  String nlMinutesAgo(int minutes);

  /// No description provided for @nlHoursAgo.
  ///
  /// In vi, this message translates to:
  /// **'{hours} giờ trước'**
  String nlHoursAgo(int hours);

  /// No description provided for @nlDaysAgo.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày trước'**
  String nlDaysAgo(int days);

  /// No description provided for @npLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được thông báo. Vui lòng thử lại.'**
  String get npLoadFailed;

  /// No description provided for @npLoadMoreFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải thêm được thông báo. Vui lòng thử lại.'**
  String get npLoadMoreFailed;

  /// No description provided for @npDeleteNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy thông báo hoặc máy chủ chưa hỗ trợ xoá.'**
  String get npDeleteNotFound;

  /// No description provided for @npDeleteFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không xoá được thông báo. Vui lòng thử lại.'**
  String get npDeleteFailed;

  /// No description provided for @npDeleteNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ xoá thông báo. Vui lòng thử lại sau.'**
  String get npDeleteNotSupported;

  /// No description provided for @crNoLockers.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy tủ nào để báo sự cố.'**
  String get crNoLockers;

  /// No description provided for @crNetworkError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi kết nối mạng'**
  String get crNetworkError;

  /// No description provided for @crSessionExpired.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại.'**
  String get crSessionExpired;

  /// No description provided for @crEnterTitle.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tiêu đề'**
  String get crEnterTitle;

  /// No description provided for @crEnterDescription.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mô tả chi tiết'**
  String get crEnterDescription;

  /// No description provided for @crChooseLocker.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn tủ gặp sự cố'**
  String get crChooseLocker;

  /// No description provided for @crAttachPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng đính kèm ít nhất 1 ảnh sự cố'**
  String get crAttachPhoto;

  /// No description provided for @crSending.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi báo cáo...'**
  String get crSending;

  /// No description provided for @crSent.
  ///
  /// In vi, this message translates to:
  /// **'Gửi báo cáo thành công'**
  String get crSent;

  /// No description provided for @crSendFailed.
  ///
  /// In vi, this message translates to:
  /// **'Gửi báo cáo thất bại: {error}'**
  String crSendFailed(Object error);

  /// No description provided for @crFirstPhotosOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ lấy {count} ảnh đầu (tối đa {max})'**
  String crFirstPhotosOnly(Object count, Object max);

  /// No description provided for @crTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo sự cố'**
  String get crTitle;

  /// No description provided for @crTitleField.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề'**
  String get crTitleField;

  /// No description provided for @crTitleHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tiêu đề sự cố'**
  String get crTitleHint;

  /// No description provided for @crDescriptionField.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả chi tiết'**
  String get crDescriptionField;

  /// No description provided for @crDescriptionHint.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả rõ vấn đề bạn gặp phải'**
  String get crDescriptionHint;

  /// No description provided for @crCancelOrList.
  ///
  /// In vi, this message translates to:
  /// **'Hủy / Danh sách'**
  String get crCancelOrList;

  /// No description provided for @crBack.
  ///
  /// In vi, this message translates to:
  /// **'Trở về'**
  String get crBack;

  /// No description provided for @crSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi báo cáo'**
  String get crSubmit;

  /// No description provided for @crFaultyLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ đồ bị lỗi'**
  String get crFaultyLocker;

  /// No description provided for @crTapToChoose.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để chọn tủ gặp sự cố'**
  String get crTapToChoose;

  /// No description provided for @crChooseBox.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ô gặp sự cố '**
  String get crChooseBox;

  /// No description provided for @crOptional.
  ///
  /// In vi, this message translates to:
  /// **'(Tuỳ chọn)'**
  String get crOptional;

  /// No description provided for @crLayout.
  ///
  /// In vi, this message translates to:
  /// **'Sơ đồ'**
  String get crLayout;

  /// No description provided for @crCards.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ'**
  String get crCards;

  /// No description provided for @crDeselect.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ chọn'**
  String get crDeselect;

  /// No description provided for @crNoBoxes.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy danh sách ô hoặc sự cố xảy ra chung toàn trạm.'**
  String get crNoBoxes;

  /// No description provided for @crSelectedBox.
  ///
  /// In vi, this message translates to:
  /// **'Đang chọn: Ô #{number} • {type} • {status}'**
  String crSelectedBox(Object number, Object type, Object status);

  /// No description provided for @crDoorOpenWarning.
  ///
  /// In vi, this message translates to:
  /// **'⚠️ Cửa ô này hiện đang MỞ trên hệ thống.'**
  String get crDoorOpenWarning;

  /// No description provided for @crSelectedKiosk.
  ///
  /// In vi, this message translates to:
  /// **'Đang chọn: Màn hình cảm ứng 7\" Kiosk (Sự cố toàn trạm)'**
  String get crSelectedKiosk;

  /// No description provided for @crKioskHint.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo lỗi màn hình đơ/tắt, lỗi cảm ứng hoặc sự cố không thuộc ô cụ thể.'**
  String get crKioskHint;

  /// No description provided for @crKioskTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố màn hình cảm ứng Kiosk 7 inch'**
  String get crKioskTitle;

  /// No description provided for @crKioskScreen.
  ///
  /// In vi, this message translates to:
  /// **'Màn hình Kiosk'**
  String get crKioskScreen;

  /// No description provided for @crTapToReport.
  ///
  /// In vi, this message translates to:
  /// **'Chạm báo lỗi'**
  String get crTapToReport;

  /// No description provided for @crSuitcaseBayUpper.
  ///
  /// In vi, this message translates to:
  /// **'KHOANG VALI LỚN'**
  String get crSuitcaseBayUpper;

  /// No description provided for @crOpen.
  ///
  /// In vi, this message translates to:
  /// **'Mở'**
  String get crOpen;

  /// No description provided for @crPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hiện trường sự cố'**
  String get crPhotos;

  /// No description provided for @crPhotoCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} ảnh'**
  String crPhotoCount(Object count);

  /// No description provided for @crPhotosHint.
  ///
  /// In vi, this message translates to:
  /// **'Có thể thêm nhiều ảnh cùng lúc từ thư viện hoặc dùng camera chụp từng ảnh (tối đa {max} ảnh)'**
  String crPhotosHint(Object max);

  /// No description provided for @crPickMany.
  ///
  /// In vi, this message translates to:
  /// **'Chọn nhiều ảnh'**
  String get crPickMany;

  /// No description provided for @cdiLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được thông tin sự cố của đơn'**
  String get cdiLoadFailed;

  /// No description provided for @cdiInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố rơi kiện đang được xử lý'**
  String get cdiInProgress;

  /// No description provided for @cdiResolved.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố rơi kiện đã xử lý xong'**
  String get cdiResolved;

  /// No description provided for @cdiStallInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố drone dừng bất thường đang được xử lý'**
  String get cdiStallInProgress;

  /// No description provided for @cdiStallResolved.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố drone dừng bất thường đã xử lý xong'**
  String get cdiStallResolved;

  /// No description provided for @cdiCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã sự cố'**
  String get cdiCode;

  /// No description provided for @cdiRecovery.
  ///
  /// In vi, this message translates to:
  /// **'Thu hồi kiện'**
  String get cdiRecovery;

  /// No description provided for @cdiParcelState.
  ///
  /// In vi, this message translates to:
  /// **'Tình trạng kiện'**
  String get cdiParcelState;

  /// No description provided for @cdiFieldNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú hiện trường'**
  String get cdiFieldNote;

  /// No description provided for @cdiRecoveryPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh kiện khi thu hồi'**
  String get cdiRecoveryPhotos;

  /// No description provided for @cdiLastUpdate.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật gần nhất'**
  String get cdiLastUpdate;

  /// No description provided for @cdiProposal.
  ///
  /// In vi, this message translates to:
  /// **'Phương án xử lý'**
  String get cdiProposal;

  /// No description provided for @cdiProposalVersion.
  ///
  /// In vi, this message translates to:
  /// **' (lần {version})'**
  String cdiProposalVersion(Object version);

  /// No description provided for @cdiContent.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung: {note}'**
  String cdiContent(Object note);

  /// No description provided for @cdiPolicy.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng chính sách sự cố tại thời điểm bạn đặt đơn'**
  String get cdiPolicy;

  /// No description provided for @cdiNoBank.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản ngân hàng nhận bồi thường'**
  String get cdiNoBank;

  /// No description provided for @cdiNoBankBody.
  ///
  /// In vi, this message translates to:
  /// **'Phương án giải quyết có khoản hoàn tiền/bồi thường. Bạn cần liên kết tài khoản ngân hàng để hệ thống thực hiện chuyển khoản.'**
  String get cdiNoBankBody;

  /// No description provided for @cdiUpdateBank.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật tài khoản ngân hàng'**
  String get cdiUpdateBank;

  /// No description provided for @cdiSenderDecides.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi đơn sẽ đồng ý hoặc yêu cầu xem xét phương án này.'**
  String get cdiSenderDecides;

  /// No description provided for @cdiRequestReview.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu xem xét'**
  String get cdiRequestReview;

  /// No description provided for @cdiAccept.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý'**
  String get cdiAccept;

  /// No description provided for @cdiAcceptQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý phương án?'**
  String get cdiAcceptQuestion;

  /// No description provided for @cdiReviewQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu Lock.R xem xét lại?'**
  String get cdiReviewQuestion;

  /// No description provided for @cdiNoteOptional.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú (không bắt buộc)'**
  String get cdiNoteOptional;

  /// No description provided for @cdiReviewReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do cần xem xét *'**
  String get cdiReviewReason;

  /// No description provided for @cdiEnterReason.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do cần xem xét.'**
  String get cdiEnterReason;

  /// No description provided for @cdiAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận phương án bạn chọn.'**
  String get cdiAccepted;

  /// No description provided for @cdiReviewSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi yêu cầu xem xét lại.'**
  String get cdiReviewSent;

  /// No description provided for @cdiCompensation.
  ///
  /// In vi, this message translates to:
  /// **'Bồi thường {amount}'**
  String cdiCompensation(Object amount);

  /// No description provided for @cdiFreeRedelivery.
  ///
  /// In vi, this message translates to:
  /// **'giao lại miễn phí'**
  String get cdiFreeRedelivery;

  /// No description provided for @cdiRefundShipping.
  ///
  /// In vi, this message translates to:
  /// **'hoàn phí giao'**
  String get cdiRefundShipping;

  /// No description provided for @crSelectLocker.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn tủ gặp sự cố.'**
  String get crSelectLocker;

  /// No description provided for @aiErrLength.
  ///
  /// In vi, this message translates to:
  /// **'Câu hỏi cần từ 1 đến {max} ký tự.'**
  String aiErrLength(Object max);

  /// No description provided for @aiErrBadResponse.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi từ máy chủ không hợp lệ.'**
  String get aiErrBadResponse;

  /// No description provided for @aiErrGeneric.
  ///
  /// In vi, this message translates to:
  /// **'Đã xảy ra lỗi, vui lòng thử lại.'**
  String get aiErrGeneric;

  /// No description provided for @aiErrNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy cuộc hội thoại này, có thể nó đã bị xoá.'**
  String get aiErrNotFound;

  /// No description provided for @aiErrLength2000.
  ///
  /// In vi, this message translates to:
  /// **'Câu hỏi cần từ 1 đến 2000 ký tự.'**
  String get aiErrLength2000;

  /// No description provided for @aiErrServer.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ gặp lỗi, vui lòng thử lại sau.'**
  String get aiErrServer;

  /// No description provided for @aiErrConnectTimeout.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối tới máy chủ quá lâu, vui lòng thử lại.'**
  String get aiErrConnectTimeout;

  /// No description provided for @aiErrReplyTimeout.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý phản hồi quá lâu, vui lòng thử lại.'**
  String get aiErrReplyTimeout;

  /// No description provided for @aiErrNoConnection.
  ///
  /// In vi, this message translates to:
  /// **'Không thể kết nối máy chủ. Kiểm tra kết nối mạng.'**
  String get aiErrNoConnection;

  /// No description provided for @aiErrCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã huỷ yêu cầu.'**
  String get aiErrCancelled;

  /// No description provided for @aiErrSession.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập hết hạn. Vui lòng đăng nhập lại.'**
  String get aiErrSession;

  /// No description provided for @aiErrForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền dùng trợ lý hỏi đáp.'**
  String get aiErrForbidden;

  /// No description provided for @aiErrRateLimit.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã hỏi quá nhiều câu, vui lòng thử lại sau.'**
  String get aiErrRateLimit;

  /// No description provided for @aiErrBusy.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý đang bận hoặc gặp sự cố, vui lòng thử lại sau.'**
  String get aiErrBusy;

  /// No description provided for @aiDocument.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu'**
  String get aiDocument;

  /// No description provided for @aiConversation.
  ///
  /// In vi, this message translates to:
  /// **'Cuộc hội thoại'**
  String get aiConversation;

  /// No description provided for @aiEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'LOCK.R • TRỢ LÝ'**
  String get aiEyebrow;

  /// No description provided for @aiTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý hỏi đáp'**
  String get aiTitle;

  /// No description provided for @aiSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Trả lời từ tài liệu chính thức, có trích nguồn'**
  String get aiSubtitle;

  /// No description provided for @aiHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử hỏi đáp'**
  String get aiHistory;

  /// No description provided for @aiNewConversation.
  ///
  /// In vi, this message translates to:
  /// **'Cuộc hội thoại mới'**
  String get aiNewConversation;

  /// No description provided for @aiDisabledTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý đang tạm tắt'**
  String get aiDisabledTitle;

  /// No description provided for @aiDisabledBody.
  ///
  /// In vi, this message translates to:
  /// **'Tính năng hỏi đáp đang được tạm tắt. Bạn vui lòng quay lại sau.'**
  String get aiDisabledBody;

  /// No description provided for @aiNotReadyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý chưa sẵn sàng'**
  String get aiNotReadyTitle;

  /// No description provided for @aiNotReadyBody.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý hỏi đáp chưa được cấu hình xong. Bạn vui lòng quay lại sau hoặc liên hệ bộ phận hỗ trợ Lock.R.'**
  String get aiNotReadyBody;

  /// No description provided for @aiWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ trợ lý trả lời…'**
  String get aiWaiting;

  /// No description provided for @aiInputHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập câu hỏi của bạn…'**
  String get aiInputHint;

  /// No description provided for @aiSend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi câu hỏi'**
  String get aiSend;

  /// No description provided for @aiDeleteQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Xoá cuộc hội thoại?'**
  String get aiDeleteQuestion;

  /// No description provided for @aiDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Cuộc hội thoại “{title}” sẽ bị xoá vĩnh viễn và không khôi phục được.'**
  String aiDeleteBody(Object title);

  /// No description provided for @aiDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá cuộc hội thoại'**
  String get aiDeleted;

  /// No description provided for @aiHistorySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Các cuộc hội thoại của bạn với trợ lý'**
  String get aiHistorySubtitle;

  /// No description provided for @aiNoConversations.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có cuộc hội thoại nào'**
  String get aiNoConversations;

  /// No description provided for @aiNoConversationsBody.
  ///
  /// In vi, this message translates to:
  /// **'Các câu bạn hỏi trợ lý sẽ được lưu ở đây để xem lại.'**
  String get aiNoConversationsBody;

  /// No description provided for @aiAsk.
  ///
  /// In vi, this message translates to:
  /// **'Đặt câu hỏi'**
  String get aiAsk;

  /// No description provided for @aiMessageCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} tin nhắn'**
  String aiMessageCount(int count);

  /// No description provided for @aiTodayAt.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay, {time}'**
  String aiTodayAt(Object time);

  /// No description provided for @aiYesterdayAt.
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua, {time}'**
  String aiYesterdayAt(Object time);

  /// No description provided for @aiQTechInspection.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra định kỳ không đạt thì xử lý thế nào?'**
  String get aiQTechInspection;

  /// No description provided for @aiQTechDoor.
  ///
  /// In vi, this message translates to:
  /// **'Ô tủ báo lỗi cửa thì cần kiểm tra những gì?'**
  String get aiQTechDoor;

  /// No description provided for @aiQTechTicket.
  ///
  /// In vi, this message translates to:
  /// **'Quy trình xử lý phiếu sự cố ra sao?'**
  String get aiQTechTicket;

  /// No description provided for @aiQTechIot.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị IoT của tủ mất kết nối thì làm gì?'**
  String get aiQTechIot;

  /// No description provided for @aiQDroneLaunch.
  ///
  /// In vi, this message translates to:
  /// **'Quy trình tiếp nhận và phóng đơn drone ra sao?'**
  String get aiQDroneLaunch;

  /// No description provided for @aiQDroneCancel.
  ///
  /// In vi, this message translates to:
  /// **'Khi nào được huỷ nhiệm vụ trước khi bay?'**
  String get aiQDroneCancel;

  /// No description provided for @aiQDronePad.
  ///
  /// In vi, this message translates to:
  /// **'Bãi đáp drone báo lỗi thì làm gì?'**
  String get aiQDronePad;

  /// No description provided for @aiQSend.
  ///
  /// In vi, this message translates to:
  /// **'Làm sao để gửi hàng qua tủ?'**
  String get aiQSend;

  /// No description provided for @aiQPay.
  ///
  /// In vi, this message translates to:
  /// **'Tôi thanh toán bằng những cách nào?'**
  String get aiQPay;

  /// No description provided for @aiQRentEnd.
  ///
  /// In vi, this message translates to:
  /// **'Hết giờ thuê ô thì làm sao?'**
  String get aiQRentEnd;

  /// No description provided for @aiQCantOpen.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được ô tủ thì phải làm gì?'**
  String get aiQCantOpen;

  /// No description provided for @aiDocsStaff.
  ///
  /// In vi, this message translates to:
  /// **'quy trình vận hành, hướng dẫn kỹ thuật, chính sách'**
  String get aiDocsStaff;

  /// No description provided for @aiDocsCustomer.
  ///
  /// In vi, this message translates to:
  /// **'hướng dẫn sử dụng, chính sách, câu hỏi thường gặp'**
  String get aiDocsCustomer;

  /// No description provided for @aiHello.
  ///
  /// In vi, this message translates to:
  /// **'Xin chào! Mình là trợ lý Lock.R'**
  String get aiHello;

  /// No description provided for @aiIntro.
  ///
  /// In vi, this message translates to:
  /// **'Mình trả lời dựa trên tài liệu chính thức của Lock.R ({docs}) và luôn ghi rõ nguồn trích dẫn. Nếu tài liệu chưa đề cập, mình sẽ nói rõ để bạn liên hệ bộ phận hỗ trợ.'**
  String aiIntro(Object docs);

  /// No description provided for @aiOfficialDocs.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu chính thức'**
  String get aiOfficialDocs;

  /// No description provided for @aiWithSources.
  ///
  /// In vi, this message translates to:
  /// **'Có trích nguồn'**
  String get aiWithSources;

  /// No description provided for @aiYouCanAsk.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể hỏi'**
  String get aiYouCanAsk;

  /// No description provided for @aiNotSent.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi được'**
  String get aiNotSent;

  /// No description provided for @aiNotInDocs.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có trong tài liệu'**
  String get aiNotInDocs;

  /// No description provided for @aiTyping.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý đang trả lời'**
  String get aiTyping;

  /// No description provided for @aiSources.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn ({count})'**
  String aiSources(Object count);

  /// No description provided for @aiCitationsUpper.
  ///
  /// In vi, this message translates to:
  /// **'TRÍCH DẪN NGUỒN'**
  String get aiCitationsUpper;

  /// No description provided for @aiNoExcerpt.
  ///
  /// In vi, this message translates to:
  /// **'Không có đoạn trích.'**
  String get aiNoExcerpt;

  /// No description provided for @aiVerbatim.
  ///
  /// In vi, this message translates to:
  /// **'Trích nguyên văn từ tài liệu chính thức của Lock.R.'**
  String get aiVerbatim;

  /// No description provided for @tagAccepted.
  ///
  /// In vi, this message translates to:
  /// **'[NGHIỆM THU THÀNH CÔNG]'**
  String get tagAccepted;

  /// No description provided for @tagFieldNote.
  ///
  /// In vi, this message translates to:
  /// **'[GHI CHÚ HIỆN TRƯỜNG]'**
  String get tagFieldNote;

  /// No description provided for @tagSlaExtended.
  ///
  /// In vi, this message translates to:
  /// **'[GIA HẠN SLA]'**
  String get tagSlaExtended;

  /// No description provided for @tagRepairProgress.
  ///
  /// In vi, this message translates to:
  /// **'[TIẾN ĐỘ SỬA CHỮA]'**
  String get tagRepairProgress;

  /// No description provided for @tagAdditionalInfo.
  ///
  /// In vi, this message translates to:
  /// **'[BỔ SUNG THÔNG TIN]'**
  String get tagAdditionalInfo;

  /// No description provided for @tagSceneConfirm.
  ///
  /// In vi, this message translates to:
  /// **'[XÁC NHẬN HIỆN TRƯỜNG]'**
  String get tagSceneConfirm;

  /// No description provided for @urdInspectionPhotos.
  ///
  /// In vi, this message translates to:
  /// **'KTV đã chụp ảnh kiểm tra hiện trường.'**
  String get urdInspectionPhotos;

  /// No description provided for @urdProgressPhotos.
  ///
  /// In vi, this message translates to:
  /// **'KTV cập nhật ảnh tiến độ xử lý.'**
  String get urdProgressPhotos;

  /// No description provided for @urdSlaExtended.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu được gia hạn thêm {hours} giờ.'**
  String urdSlaExtended(Object hours);

  /// No description provided for @urdNewDeadline.
  ///
  /// In vi, this message translates to:
  /// **'- Hạn hoàn tất mới: {time}'**
  String urdNewDeadline(Object time);

  /// No description provided for @urdReason.
  ///
  /// In vi, this message translates to:
  /// **'- Lý do: {reason}'**
  String urdReason(Object reason);

  /// No description provided for @urdTechResolved.
  ///
  /// In vi, this message translates to:
  /// **'KTV đã hoàn tất phiếu.'**
  String get urdTechResolved;

  /// No description provided for @urdTechSentAcceptance.
  ///
  /// In vi, this message translates to:
  /// **'KTV đã gửi ảnh nghiệm thu.'**
  String get urdTechSentAcceptance;

  /// No description provided for @urdKioskNoLocation.
  ///
  /// In vi, this message translates to:
  /// **'Trạm Kiosk chưa có dữ liệu vị trí bản đồ.'**
  String get urdKioskNoLocation;

  /// No description provided for @urdPhotosAdded.
  ///
  /// In vi, this message translates to:
  /// **'Đã bổ sung ảnh thành công!'**
  String get urdPhotosAdded;

  /// No description provided for @urdKioskStation.
  ///
  /// In vi, this message translates to:
  /// **'Trạm Kiosk'**
  String get urdKioskStation;

  /// No description provided for @urdRecordTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ chi tiết phiếu sự cố kỹ thuật'**
  String get urdRecordTitle;

  /// No description provided for @urdCreatedAt.
  ///
  /// In vi, this message translates to:
  /// **'Tạo lúc: {time}'**
  String urdCreatedAt(Object time);

  /// No description provided for @urdTechInCharge.
  ///
  /// In vi, this message translates to:
  /// **'KTV phụ trách: {name}'**
  String urdTechInCharge(Object name);

  /// No description provided for @urdDispatching.
  ///
  /// In vi, this message translates to:
  /// **'Đang điều phối KTV'**
  String get urdDispatching;

  /// No description provided for @urdResolvedAt.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất lúc: {time}'**
  String urdResolvedAt(Object time);

  /// No description provided for @urdDeadline.
  ///
  /// In vi, this message translates to:
  /// **'Hạn xử lý: {time}'**
  String urdDeadline(Object time);

  /// No description provided for @urdBoxIncident.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố Ô tủ #{box}'**
  String urdBoxIncident(Object box);

  /// No description provided for @urdKioskIncident.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố Trạm Kiosk'**
  String get urdKioskIncident;

  /// No description provided for @urdOrder.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng: {code}'**
  String urdOrder(Object code);

  /// No description provided for @urdDirectionsKiosk.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đường tới Kiosk'**
  String get urdDirectionsKiosk;

  /// No description provided for @urdCopyPhone.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép SĐT'**
  String get urdCopyPhone;

  /// No description provided for @urdPhoneCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép số điện thoại'**
  String get urdPhoneCopied;

  /// No description provided for @urdReportContent.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung phản ánh sự cố:'**
  String get urdReportContent;

  /// No description provided for @urdMorePhotos.
  ///
  /// In vi, this message translates to:
  /// **'Bổ sung ảnh'**
  String get urdMorePhotos;

  /// No description provided for @urdYourPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hiện trường sự cố bạn đã gửi'**
  String get urdYourPhotos;

  /// No description provided for @urdProgressTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiến trình xử lý sự cố:'**
  String get urdProgressTitle;

  /// No description provided for @urdTeamResponse.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi từ đội ngũ kỹ thuật:'**
  String get urdTeamResponse;

  /// No description provided for @urdTechId.
  ///
  /// In vi, this message translates to:
  /// **'KTV #{id}'**
  String urdTechId(Object id);

  /// No description provided for @urdDispatchingAccept.
  ///
  /// In vi, this message translates to:
  /// **'Đang điều phối KTV tiếp nhận'**
  String get urdDispatchingAccept;

  /// No description provided for @urdTechAcceptedAt.
  ///
  /// In vi, this message translates to:
  /// **'{tech} · Tiếp nhận: {time}'**
  String urdTechAcceptedAt(Object tech, Object time);

  /// No description provided for @urdTechAccepted.
  ///
  /// In vi, this message translates to:
  /// **'{tech} đã tiếp nhận điều phối'**
  String urdTechAccepted(Object tech);

  /// No description provided for @urdTechInspected.
  ///
  /// In vi, this message translates to:
  /// **'KTV đã kiểm tra & xử lý hiện trường'**
  String get urdTechInspected;

  /// No description provided for @urdHandledAt.
  ///
  /// In vi, this message translates to:
  /// **'Đã xử lý lúc {time}{desc}'**
  String urdHandledAt(Object time, Object desc);

  /// No description provided for @urdCheckedHandled.
  ///
  /// In vi, this message translates to:
  /// **'Đã kiểm tra & xử lý'**
  String get urdCheckedHandled;

  /// No description provided for @urdFixedAt.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất xử lý lúc {time}'**
  String urdFixedAt(Object time);

  /// No description provided for @urdFixed.
  ///
  /// In vi, this message translates to:
  /// **'Đã khắc phục hoàn tất'**
  String get urdFixed;

  /// No description provided for @urdTechInspecting.
  ///
  /// In vi, this message translates to:
  /// **'KTV đang kiểm tra hiện trường & xử lý'**
  String get urdTechInspecting;

  /// No description provided for @urdWaitingTech.
  ///
  /// In vi, this message translates to:
  /// **'Chờ KTV tới trạm Kiosk kiểm tra'**
  String get urdWaitingTech;

  /// No description provided for @urdClosedAt.
  ///
  /// In vi, this message translates to:
  /// **'Đóng lúc {time}{feedback}'**
  String urdClosedAt(Object time, Object feedback);

  /// No description provided for @urdFeedback.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi: {text}'**
  String urdFeedback(Object text);

  /// No description provided for @urdCheckedNormal.
  ///
  /// In vi, this message translates to:
  /// **'KTV đã kiểm tra, ô hoạt động bình thường'**
  String get urdCheckedNormal;

  /// No description provided for @urdAcceptedAt.
  ///
  /// In vi, this message translates to:
  /// **'Nghiệm thu lúc: {time}{note}'**
  String urdAcceptedAt(Object time, Object note);

  /// No description provided for @urdAcceptedDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã nghiệm thu hoàn tất{note}'**
  String urdAcceptedDone(Object note);

  /// No description provided for @urdExpectedBy.
  ///
  /// In vi, this message translates to:
  /// **'Dự kiến hoàn tất trước: {time}'**
  String urdExpectedBy(Object time);

  /// No description provided for @urdAwaitingAcceptance.
  ///
  /// In vi, this message translates to:
  /// **'Chờ nghiệm thu & đóng phiếu'**
  String get urdAwaitingAcceptance;

  /// No description provided for @urdSentAt.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi: {time}'**
  String urdSentAt(Object time);

  /// No description provided for @urdRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống đã ghi nhận sự cố'**
  String get urdRecorded;

  /// No description provided for @urdStepTechAccepts.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên tiếp nhận'**
  String get urdStepTechAccepts;

  /// No description provided for @urdStepInspect.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra & Xử lý tại Kiosk'**
  String get urdStepInspect;

  /// No description provided for @urdStepRejected.
  ///
  /// In vi, this message translates to:
  /// **'KTV không xác nhận sự cố'**
  String get urdStepRejected;

  /// No description provided for @urdStepAccept.
  ///
  /// In vi, this message translates to:
  /// **'Nghiệm thu & Đóng phiếu'**
  String get urdStepAccept;

  /// No description provided for @urdTechProgress.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ xử lý của KTV:'**
  String get urdTechProgress;

  /// No description provided for @urdAcceptingTech.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên nghiệm thu'**
  String get urdAcceptingTech;

  /// No description provided for @urdNoTechNotes.
  ///
  /// In vi, this message translates to:
  /// **'KTV chưa ghi chú bước xử lý nào. Các thao tác của KTV sẽ hiển thị ở đây.'**
  String get urdNoTechNotes;

  /// No description provided for @urdSlaApproval.
  ///
  /// In vi, this message translates to:
  /// **'Phê duyệt gia hạn SLA'**
  String get urdSlaApproval;

  /// No description provided for @urdRepairPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh trong quá trình sửa ({count} ảnh):'**
  String urdRepairPhotos(Object count);

  /// No description provided for @urdKioskTech.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên kiosk'**
  String get urdKioskTech;

  /// No description provided for @urdCustomerView.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ xem khách hàng · KTV cập nhật nhật ký & minh chứng qua Mobile App'**
  String get urdCustomerView;

  /// No description provided for @urdSteps.
  ///
  /// In vi, this message translates to:
  /// **'{count} bước xử lý'**
  String urdSteps(int count);

  /// No description provided for @urdThanksRating.
  ///
  /// In vi, this message translates to:
  /// **'Cảm ơn bạn đã gửi đánh giá!'**
  String get urdThanksRating;

  /// No description provided for @urdRatingError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi gửi đánh giá: {error}'**
  String urdRatingError(Object error);

  /// No description provided for @urdYourRating.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá của bạn về KTV'**
  String get urdYourRating;

  /// No description provided for @urdRateTech.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá chất lượng phục vụ của KTV'**
  String get urdRateTech;

  /// No description provided for @urdComment.
  ///
  /// In vi, this message translates to:
  /// **'Nhận xét: \"{text}\"'**
  String urdComment(Object text);

  /// No description provided for @urdRatePrompt.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu sự cố đã được xử lý xong. Hãy đánh giá sự hài lòng của bạn:'**
  String get urdRatePrompt;

  /// No description provided for @urdRateHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhận xét thêm về thái độ hoặc tốc độ xử lý của KTV (tuỳ chọn)...'**
  String get urdRateHint;

  /// No description provided for @urdSendRating.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đánh giá'**
  String get urdSendRating;

  /// No description provided for @urdChoosePhoto.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn ít nhất 1 ảnh.'**
  String get urdChoosePhoto;

  /// No description provided for @urdAddPhotosTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bổ sung ảnh sự cố'**
  String get urdAddPhotosTitle;

  /// No description provided for @urdAddPhotosHint.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa {max} ảnh mỗi lần. Ảnh giúp đội bảo trì chuẩn bị đúng linh kiện trước khi tới.'**
  String urdAddPhotosHint(Object max);

  /// No description provided for @urdSendPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Gửi ảnh'**
  String get urdSendPhotos;

  /// No description provided for @mrUnknownTime.
  ///
  /// In vi, this message translates to:
  /// **'Không rõ thời gian'**
  String get mrUnknownTime;

  /// No description provided for @mrAwaiting.
  ///
  /// In vi, this message translates to:
  /// **'Chờ tiếp nhận'**
  String get mrAwaiting;

  /// No description provided for @mrNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có báo cáo nào'**
  String get mrNone;

  /// No description provided for @mrNoneHint.
  ///
  /// In vi, this message translates to:
  /// **'Báo lỗi từ chi tiết đơn hoặc tab \"Báo sự cố mới\" sẽ hiện ở đây.'**
  String get mrNoneHint;

  /// No description provided for @mrReportNow.
  ///
  /// In vi, this message translates to:
  /// **'Báo sự cố ngay'**
  String get mrReportNow;

  /// No description provided for @mrNoMatch.
  ///
  /// In vi, this message translates to:
  /// **'Không có báo cáo phù hợp'**
  String get mrNoMatch;

  /// No description provided for @mrNoMatchFilter.
  ///
  /// In vi, this message translates to:
  /// **'Không có phiếu sự cố nào thuộc bộ lọc \"{filter}\".'**
  String mrNoMatchFilter(Object filter);

  /// No description provided for @mrViewAll.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả báo cáo'**
  String get mrViewAll;

  /// No description provided for @mrEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'LOCK.R • BÁO CÁO'**
  String get mrEyebrow;

  /// No description provided for @mrSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi tiến độ xử lý và gửi báo cáo sự cố ô tủ'**
  String get mrSubtitle;

  /// No description provided for @mrNewReport.
  ///
  /// In vi, this message translates to:
  /// **'Báo sự cố mới'**
  String get mrNewReport;

  /// No description provided for @mrTicketHash.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu sự cố #{id}'**
  String mrTicketHash(Object id);

  /// No description provided for @mrLockerPoint.
  ///
  /// In vi, this message translates to:
  /// **'Điểm tủ'**
  String get mrLockerPoint;

  /// No description provided for @mrBox.
  ///
  /// In vi, this message translates to:
  /// **'Ô tủ'**
  String get mrBox;

  /// No description provided for @fbDamaged.
  ///
  /// In vi, this message translates to:
  /// **'Hàng bị hư hỏng'**
  String get fbDamaged;

  /// No description provided for @fbMissing.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu / mất hàng'**
  String get fbMissing;

  /// No description provided for @fbLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ / ô gặp sự cố'**
  String get fbLocker;

  /// No description provided for @fbPayment.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán / phí'**
  String get fbPayment;

  /// No description provided for @fbService.
  ///
  /// In vi, this message translates to:
  /// **'Chất lượng dịch vụ'**
  String get fbService;

  /// No description provided for @fbStPending.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ xử lý'**
  String get fbStPending;

  /// No description provided for @fbStProcessing.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý'**
  String get fbStProcessing;

  /// No description provided for @fbStResolved.
  ///
  /// In vi, this message translates to:
  /// **'Đã xử lý'**
  String get fbStResolved;

  /// No description provided for @fbStRejected.
  ///
  /// In vi, this message translates to:
  /// **'Đã từ chối'**
  String get fbStRejected;

  /// No description provided for @fbStRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận'**
  String get fbStRecorded;

  /// No description provided for @fbRateOrder.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá đơn hàng'**
  String get fbRateOrder;

  /// No description provided for @fbRateHint.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ trải nghiệm của bạn (không bắt buộc)'**
  String get fbRateHint;

  /// No description provided for @fbRateNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ đánh giá đơn.'**
  String get fbRateNotSupported;

  /// No description provided for @fbThanks.
  ///
  /// In vi, this message translates to:
  /// **'Cảm ơn bạn đã đánh giá đơn hàng.'**
  String get fbThanks;

  /// No description provided for @fbComplain.
  ///
  /// In vi, this message translates to:
  /// **'Gửi khiếu nại'**
  String get fbComplain;

  /// No description provided for @fbIssue.
  ///
  /// In vi, this message translates to:
  /// **'Vấn đề'**
  String get fbIssue;

  /// No description provided for @fbIssueHint.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả chi tiết vấn đề bạn gặp phải'**
  String get fbIssueHint;

  /// No description provided for @fbDescribe.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng mô tả vấn đề.'**
  String get fbDescribe;

  /// No description provided for @fbComplainNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ khiếu nại đơn.'**
  String get fbComplainNotSupported;

  /// No description provided for @fbComplaintSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi khiếu nại — bộ phận hỗ trợ sẽ phản hồi qua thông báo.'**
  String get fbComplaintSent;

  /// No description provided for @fbRateAndComplain.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá & khiếu nại'**
  String get fbRateAndComplain;

  /// No description provided for @fbComplaint.
  ///
  /// In vi, this message translates to:
  /// **'Khiếu nại'**
  String get fbComplaint;

  /// No description provided for @fbEditRating.
  ///
  /// In vi, this message translates to:
  /// **'Sửa đánh giá'**
  String get fbEditRating;

  /// No description provided for @fbSentAt.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lúc {time}'**
  String fbSentAt(Object time);

  /// No description provided for @fbAdminReply.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi từ Lock.R'**
  String get fbAdminReply;

  /// No description provided for @fbRepliedAt.
  ///
  /// In vi, this message translates to:
  /// **'Trả lời lúc {time}'**
  String fbRepliedAt(Object time);

  /// No description provided for @fbNotSupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ đánh giá / khiếu nại đơn. Vui lòng thử lại sau.'**
  String get fbNotSupported;

  /// No description provided for @btBoxOccupied.
  ///
  /// In vi, this message translates to:
  /// **'Ô {box} đang có hàng'**
  String btBoxOccupied(Object box);

  /// No description provided for @btBoxOccupiedBody.
  ///
  /// In vi, this message translates to:
  /// **'Ô này đang giữ hàng của một đơn. Chỉ mở khi bạn được giao kiểm tra tủ và đóng lại ngay sau khi thử.'**
  String get btBoxOccupiedBody;

  /// No description provided for @btOpenAnyway.
  ///
  /// In vi, this message translates to:
  /// **'Vẫn mở'**
  String get btOpenAnyway;

  /// No description provided for @btFetchingCode.
  ///
  /// In vi, this message translates to:
  /// **'Đang lấy mã mở ô từ máy chủ…'**
  String get btFetchingCode;

  /// No description provided for @btScanning.
  ///
  /// In vi, this message translates to:
  /// **'Đang tìm tủ qua Bluetooth…'**
  String get btScanning;

  /// No description provided for @btConnecting.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối với tủ…'**
  String get btConnecting;

  /// No description provided for @btSending.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi lệnh mở ô…'**
  String get btSending;

  /// No description provided for @btWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Chờ tủ mở khoá…'**
  String get btWaiting;

  /// No description provided for @btSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đứng cạnh tủ, chọn ô rồi bấm mở'**
  String get btSubtitle;

  /// No description provided for @btChooseBox.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một ô để mở'**
  String get btChooseBox;

  /// No description provided for @btOpenBox.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô {box} qua Bluetooth'**
  String btOpenBox(Object box);

  /// No description provided for @btLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách tủ'**
  String get btLoadFailed;

  /// No description provided for @btNotAllowed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa được cho thử'**
  String get btNotAllowed;

  /// No description provided for @btNotAllowedBody.
  ///
  /// In vi, this message translates to:
  /// **'Admin chưa cho tài khoản này thử mở ô qua Bluetooth ở tủ nào.'**
  String get btNotAllowedBody;

  /// No description provided for @btHint.
  ///
  /// In vi, this message translates to:
  /// **'Bật Bluetooth và đứng trong khoảng 2 m trước tủ. Mỗi lần mở đều được ghi vào nhật ký của tủ.'**
  String get btHint;

  /// No description provided for @btChooseBoxLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ô'**
  String get btChooseBoxLabel;

  /// No description provided for @btOpened.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở ô {box}'**
  String btOpened(Object box);

  /// No description provided for @btNotOpened.
  ///
  /// In vi, this message translates to:
  /// **'Chưa mở được'**
  String get btNotOpened;

  /// No description provided for @btCloseAfter.
  ///
  /// In vi, this message translates to:
  /// **'Nhớ đóng cửa ô sau khi thử.'**
  String get btCloseAfter;

  /// No description provided for @btErrorCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã lỗi: {code}'**
  String btErrorCode(Object code);

  /// No description provided for @btNoBoxes.
  ///
  /// In vi, this message translates to:
  /// **'Tủ chưa có ô nào.'**
  String get btNoBoxes;

  /// No description provided for @btBox.
  ///
  /// In vi, this message translates to:
  /// **'Ô {number}'**
  String btBox(Object number);

  /// No description provided for @apiErrValidation.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu gửi lên không hợp lệ, vui lòng kiểm tra lại.'**
  String get apiErrValidation;

  /// No description provided for @apiErrInternal.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ gặp lỗi hoặc chưa hỗ trợ thao tác này. Vui lòng thử lại sau.'**
  String get apiErrInternal;

  /// No description provided for @apiErrNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy dữ liệu (có thể đã bị xoá hoặc thay đổi).'**
  String get apiErrNotFound;

  /// No description provided for @apiErrLockerServiceUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ tủ đang tạm gián đoạn, vui lòng thử lại sau.'**
  String get apiErrLockerServiceUnavailable;

  /// No description provided for @dbHeight.
  ///
  /// In vi, this message translates to:
  /// **'Cao'**
  String get dbHeight;

  /// No description provided for @commonView.
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get commonView;

  /// No description provided for @ordFilterDrone.
  ///
  /// In vi, this message translates to:
  /// **'Giao drone'**
  String get ordFilterDrone;

  /// No description provided for @recvDroneDelivery.
  ///
  /// In vi, this message translates to:
  /// **'Giao Drone'**
  String get recvDroneDelivery;

  /// No description provided for @holderNameHint.
  ///
  /// In vi, this message translates to:
  /// **'NGUYEN VAN A'**
  String get holderNameHint;

  /// No description provided for @techHomeScheduleNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy lịch kiểm tra #{id} (có thể đã bị xoá hoặc không thuộc tủ bạn xem được).'**
  String techHomeScheduleNotFound(Object id);

  /// No description provided for @techHomeLoadPartialFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được đầy đủ dữ liệu: {details}'**
  String techHomeLoadPartialFailed(Object details);

  /// No description provided for @techHomeLogoutShiftTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất ca trực'**
  String get techHomeLogoutShiftTitle;

  /// No description provided for @techHomeLogoutShiftConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc chắn muốn kết thúc ca trực và đăng xuất khỏi tài khoản KTV tủ không?'**
  String get techHomeLogoutShiftConfirm;

  /// No description provided for @techHomeLockerTechnician.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên tủ'**
  String get techHomeLockerTechnician;

  /// No description provided for @techHomePhoneNotSet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cập nhật SĐT'**
  String get techHomePhoneNotSet;

  /// No description provided for @techHomeLockerTechnicianRole.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên tủ (ô tủ & phần cứng)'**
  String get techHomeLockerTechnicianRole;

  /// No description provided for @techHomeStatReceived.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu đã nhận'**
  String get techHomeStatReceived;

  /// No description provided for @techHomeStatInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang làm'**
  String get techHomeStatInProgress;

  /// No description provided for @techHomeQualityRatingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá chất lượng: '**
  String get techHomeQualityRatingLabel;

  /// No description provided for @techHomeNoRatingYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đánh giá'**
  String get techHomeNoRatingYet;

  /// No description provided for @techHomeSlaPolicyLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quy chế SLA: '**
  String get techHomeSlaPolicyLabel;

  /// No description provided for @techHomeTechPhoneLabel.
  ///
  /// In vi, this message translates to:
  /// **'SĐT kỹ thuật: '**
  String get techHomeTechPhoneLabel;

  /// No description provided for @techHomeViewEditProfile.
  ///
  /// In vi, this message translates to:
  /// **'Xem & Chỉnh sửa hồ sơ'**
  String get techHomeViewEditProfile;

  /// No description provided for @techHomeSlaRestrictedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hạn chế nhận việc mới'**
  String get techHomeSlaRestrictedTitle;

  /// No description provided for @techHomeSlaRestrictedBody.
  ///
  /// In vi, this message translates to:
  /// **'Quy chế SLA: khi số phiếu quá hạn vượt ngưỡng do quản trị cấu hình, KTV tạm thời không nhận được việc mới. Vui lòng chuyển sang tab \"Việc của tôi\" và hoàn tất các công việc tồn đọng.'**
  String get techHomeSlaRestrictedBody;

  /// No description provided for @techHomeViewMyWork.
  ///
  /// In vi, this message translates to:
  /// **'Xem việc của tôi'**
  String get techHomeViewMyWork;

  /// No description provided for @techHomeOpenTicket.
  ///
  /// In vi, this message translates to:
  /// **'Mở phiếu'**
  String get techHomeOpenTicket;

  /// No description provided for @techHomeBoxBackOnline.
  ///
  /// In vi, this message translates to:
  /// **'Ô đã hoạt động lại'**
  String get techHomeBoxBackOnline;

  /// No description provided for @techHomeTicketLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được phiếu RPT-{id}'**
  String techHomeTicketLoadFailed(Object id);

  /// No description provided for @techHomeTicketAlreadyClosed.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu RPT-{id} đã được đóng.'**
  String techHomeTicketAlreadyClosed(Object id);

  /// No description provided for @techHomeTicketHandledByOther.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu RPT-{id} đang do {assignee} xử lý — chỉ người được giao mới hoàn tất được.'**
  String techHomeTicketHandledByOther(Object id, Object assignee);

  /// No description provided for @techHomeTicketUnassignedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu RPT-{id} chưa có người nhận'**
  String techHomeTicketUnassignedTitle(Object id);

  /// No description provided for @techHomeTicketUnassignedBody.
  ///
  /// In vi, this message translates to:
  /// **'Ô/bãi đáp này đang có phiếu sự cố mở. Nhận phiếu rồi nghiệm thu (chụp ảnh sau khi sửa) để đưa về hoạt động.'**
  String get techHomeTicketUnassignedBody;

  /// No description provided for @techHomeClaimAndAccept.
  ///
  /// In vi, this message translates to:
  /// **'Nhận & nghiệm thu'**
  String get techHomeClaimAndAccept;

  /// No description provided for @techHomeLockerNoLocation.
  ///
  /// In vi, this message translates to:
  /// **'Tủ này chưa có vị trí để chỉ đường.'**
  String get techHomeLockerNoLocation;

  /// No description provided for @techHomeGreetingMorning.
  ///
  /// In vi, this message translates to:
  /// **'☀️ Chào buổi sáng'**
  String get techHomeGreetingMorning;

  /// No description provided for @techHomeGreetingNoon.
  ///
  /// In vi, this message translates to:
  /// **'🌤️ Chào buổi trưa'**
  String get techHomeGreetingNoon;

  /// No description provided for @techHomeGreetingAfternoon.
  ///
  /// In vi, this message translates to:
  /// **'🌅 Chào buổi chiều'**
  String get techHomeGreetingAfternoon;

  /// No description provided for @techHomeGreetingEvening.
  ///
  /// In vi, this message translates to:
  /// **'🌙 Chào buổi tối'**
  String get techHomeGreetingEvening;

  /// No description provided for @techHomeSlaSuspended.
  ///
  /// In vi, this message translates to:
  /// **'SLA: Đình chỉ ({count} phiếu trễ hạn)'**
  String techHomeSlaSuspended(Object count);

  /// No description provided for @techHomeSlaRestricted.
  ///
  /// In vi, this message translates to:
  /// **'SLA: Hạn chế nhận việc ({count} phiếu trễ hạn)'**
  String techHomeSlaRestricted(Object count);

  /// No description provided for @techHomeSlaWarning.
  ///
  /// In vi, this message translates to:
  /// **'SLA: Cảnh báo ({count} phiếu trễ hạn)'**
  String techHomeSlaWarning(Object count);

  /// No description provided for @techHomeSlaNormalWithCount.
  ///
  /// In vi, this message translates to:
  /// **'SLA: Bình thường ({count} phiếu đang xử lý)'**
  String techHomeSlaNormalWithCount(Object count);

  /// No description provided for @techHomeSlaNormal.
  ///
  /// In vi, this message translates to:
  /// **'SLA: Bình thường'**
  String get techHomeSlaNormal;

  /// No description provided for @techHomeSlaUnknownWithOverdue.
  ///
  /// In vi, this message translates to:
  /// **'SLA: {count} phiếu trễ hạn · chưa tải được mức chế tài'**
  String techHomeSlaUnknownWithOverdue(Object count);

  /// No description provided for @techHomeSlaUnknown.
  ///
  /// In vi, this message translates to:
  /// **'SLA: chưa tải được trạng thái'**
  String get techHomeSlaUnknown;

  /// No description provided for @techHomeProfileAndEdit.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ & Chỉnh sửa'**
  String get techHomeProfileAndEdit;

  /// No description provided for @techHomeHudRoutine.
  ///
  /// In vi, this message translates to:
  /// **'Định kỳ'**
  String get techHomeHudRoutine;

  /// No description provided for @techHomeHudStations.
  ///
  /// In vi, this message translates to:
  /// **'Trạm tủ'**
  String get techHomeHudStations;

  /// No description provided for @techHomeTabInspect.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra tủ'**
  String get techHomeTabInspect;

  /// No description provided for @techHomeTabIncidents.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố ({count})'**
  String techHomeTabIncidents(Object count);

  /// No description provided for @techHomeTabMyWork.
  ///
  /// In vi, this message translates to:
  /// **'Việc của tôi ({count})'**
  String techHomeTabMyWork(Object count);

  /// No description provided for @techHomeTabRoutine.
  ///
  /// In vi, this message translates to:
  /// **'Định kỳ ({count})'**
  String techHomeTabRoutine(Object count);

  /// No description provided for @techHomeTabIotDevices.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị IoT ({count})'**
  String techHomeTabIotDevices(Object count);

  /// No description provided for @techHomeTabParcelRecovery.
  ///
  /// In vi, this message translates to:
  /// **'Thu hồi kiện ({count})'**
  String techHomeTabParcelRecovery(Object count);

  /// No description provided for @techHomeRecoveryBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} nhiệm vụ thu hồi kiện rơi'**
  String techHomeRecoveryBannerTitle(int count);

  /// No description provided for @techHomeRecoveryBannerHint.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để mở tab \"Thu hồi kiện\".'**
  String get techHomeRecoveryBannerHint;

  /// No description provided for @techHomePickLockerToInspect.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tủ để kiểm tra'**
  String get techHomePickLockerToInspect;

  /// No description provided for @techHomeLockersLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được danh sách tủ'**
  String get techHomeLockersLoadFailed;

  /// No description provided for @techHomeNoLockers.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tủ nào'**
  String get techHomeNoLockers;

  /// No description provided for @techHomeLayoutLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được sơ đồ tủ: {error}'**
  String techHomeLayoutLoadFailed(Object error);

  /// No description provided for @techHomeKioskPhysicalLayout.
  ///
  /// In vi, this message translates to:
  /// **'Sơ đồ vật lý trạm Kiosk'**
  String get techHomeKioskPhysicalLayout;

  /// No description provided for @techHomeTapBoxHint.
  ///
  /// In vi, this message translates to:
  /// **'Chạm vào một ô để báo hỏng, mở khẩn cấp hoặc mở lại ô sau khi sửa.'**
  String get techHomeTapBoxHint;

  /// No description provided for @techHomeWorkingWell.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động tốt'**
  String get techHomeWorkingWell;

  /// No description provided for @techHomeDroneLandingPad.
  ///
  /// In vi, this message translates to:
  /// **'Bãi đáp drone'**
  String get techHomeDroneLandingPad;

  /// No description provided for @techHomeTicketOpenPill.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu RPT-{id} đang mở'**
  String techHomeTicketOpenPill(Object id);

  /// No description provided for @techHomeLandingPadHint.
  ///
  /// In vi, this message translates to:
  /// **'Báo Hỏng/Bảo trì ⇒ mở phiếu bãi đáp giao cho bạn. Về \"Hoạt động tốt\" khi còn phiếu ⇒ nghiệm thu phiếu (ảnh sau khi sửa).'**
  String get techHomeLandingPadHint;

  /// No description provided for @techHomeLandingPadBackOnline.
  ///
  /// In vi, this message translates to:
  /// **'Bãi đáp đã hoạt động lại'**
  String get techHomeLandingPadBackOnline;

  /// No description provided for @techHomeLandingPadStatus.
  ///
  /// In vi, this message translates to:
  /// **'Bãi đáp: {status}'**
  String techHomeLandingPadStatus(Object status);

  /// No description provided for @techHomeLandingPadStatusTicketOpened.
  ///
  /// In vi, this message translates to:
  /// **'Bãi đáp: {status} — đã mở phiếu sự cố giao cho bạn'**
  String techHomeLandingPadStatusTicketOpened(Object status);

  /// No description provided for @techHomeReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do'**
  String get techHomeReasonLabel;

  /// No description provided for @techHomeLandingPadFaultHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Marker bong tróc, mặt đáp nứt...'**
  String get techHomeLandingPadFaultHint;

  /// No description provided for @techHomeLandingPadMaintenanceHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Vệ sinh, sơn lại marker...'**
  String get techHomeLandingPadMaintenanceHint;

  /// No description provided for @techHomeReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do.'**
  String get techHomeReasonRequired;

  /// No description provided for @techHomeNoBoxesConfigured.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ô tủ nào được cấu hình.'**
  String get techHomeNoBoxesConfigured;

  /// No description provided for @techHomeXlColumn.
  ///
  /// In vi, this message translates to:
  /// **'Cột vali XL'**
  String get techHomeXlColumn;

  /// No description provided for @techHomeRowLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hàng {row}'**
  String techHomeRowLabel(Object row);

  /// No description provided for @techHomeBoxHardwareTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tình trạng phần cứng ô'**
  String get techHomeBoxHardwareTitle;

  /// No description provided for @techHomeNeedsAttentionCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} cần chú ý'**
  String techHomeNeedsAttentionCount(Object count);

  /// No description provided for @techHomeNoDoorSensorData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu cảm biến cửa cho tủ này (cabinet chưa báo hoặc dịch vụ IoT chưa bật).'**
  String get techHomeNoDoorSensorData;

  /// No description provided for @techHomeDoorOpenNotOccupied.
  ///
  /// In vi, this message translates to:
  /// **'{count} ô cần kiểm tra cửa: cửa MỞ khi ô không có đồ, hoặc mở quá thời gian cho phép (cửa kẹt/quên đóng).'**
  String techHomeDoorOpenNotOccupied(int count);

  /// No description provided for @techHomeNoDoorSignal.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tín hiệu cửa'**
  String get techHomeNoDoorSignal;

  /// No description provided for @techHomeDoorOpenCaps.
  ///
  /// In vi, this message translates to:
  /// **'Cửa đang MỞ'**
  String get techHomeDoorOpenCaps;

  /// No description provided for @techHomeReportedAt.
  ///
  /// In vi, this message translates to:
  /// **'Báo lúc {time}'**
  String techHomeReportedAt(Object time);

  /// No description provided for @techHomeControllerOnline.
  ///
  /// In vi, this message translates to:
  /// **'Bộ điều khiển: trực tuyến'**
  String get techHomeControllerOnline;

  /// No description provided for @techHomeControllerOffline.
  ///
  /// In vi, this message translates to:
  /// **'Bộ điều khiển: mất kết nối'**
  String get techHomeControllerOffline;

  /// No description provided for @techHomeReservedCount.
  ///
  /// In vi, this message translates to:
  /// **'Đã giữ chỗ: {count}'**
  String techHomeReservedCount(Object count);

  /// No description provided for @techHomeOccupiedCount.
  ///
  /// In vi, this message translates to:
  /// **'Có đồ: {count}'**
  String techHomeOccupiedCount(Object count);

  /// No description provided for @techHomeYourLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ bạn phụ trách'**
  String get techHomeYourLocker;

  /// No description provided for @techHomeYourLockersSection.
  ///
  /// In vi, this message translates to:
  /// **'Tủ bạn phụ trách ({count})'**
  String techHomeYourLockersSection(Object count);

  /// No description provided for @techHomeAssignedTechBadge.
  ///
  /// In vi, this message translates to:
  /// **'KTV phụ trách: {name}'**
  String techHomeAssignedTechBadge(Object name);

  /// No description provided for @techHomeVisualCheckHint.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra trực quan từng ô rồi chỉ báo hỏng khi xác nhận lỗi vật lý tại tủ.'**
  String get techHomeVisualCheckHint;

  /// No description provided for @techHomeReportWholeLocker.
  ///
  /// In vi, this message translates to:
  /// **'Báo sự cố cả tủ'**
  String get techHomeReportWholeLocker;

  /// No description provided for @techHomeOtherTechLockerHint.
  ///
  /// In vi, this message translates to:
  /// **'Tủ này do KTV khác phụ trách — bạn chỉ báo lỗi từng ô nếu phát hiện sự cố tại chỗ.'**
  String get techHomeOtherTechLockerHint;

  /// No description provided for @techHomeViewInstallationRecord.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ lắp đặt ({status})'**
  String techHomeViewInstallationRecord(Object status);

  /// No description provided for @techHomeMaintainWholeLocker.
  ///
  /// In vi, this message translates to:
  /// **'Bảo trì tủ'**
  String get techHomeMaintainWholeLocker;

  /// No description provided for @techHomeMaintainLockerDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảo trì Kiosk {code}'**
  String techHomeMaintainLockerDefaultTitle(Object code);

  /// No description provided for @techHomeLockerMaintenanceTitleHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Bảo dưỡng nguồn, kiểm tra cửa tủ, vệ sinh đầu đọc...'**
  String get techHomeLockerMaintenanceTitleHint;

  /// No description provided for @techHomeLockerIncidentTitleHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Màn hình kiosk không lên, mất nguồn...'**
  String get techHomeLockerIncidentTitleHint;

  /// No description provided for @techHomeScenePhotosOptional.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hiện trường (tuỳ chọn, tối đa {max})'**
  String techHomeScenePhotosOptional(Object max);

  /// No description provided for @techHomeBlockWholeLocker.
  ///
  /// In vi, this message translates to:
  /// **'Chặn cả tủ (ngưng nhận đơn)'**
  String get techHomeBlockWholeLocker;

  /// No description provided for @techHomeBlockWholeLockerHint.
  ///
  /// In vi, this message translates to:
  /// **'Tủ chuyển sang bảo trì cho tới khi phiếu được hoàn tất.'**
  String get techHomeBlockWholeLockerHint;

  /// No description provided for @techHomeTitleAndDescRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tiêu đề và mô tả.'**
  String get techHomeTitleAndDescRequired;

  /// No description provided for @techHomeLockerTicketCreated.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo phiếu RPT-{id} cho {locker}.'**
  String techHomeLockerTicketCreated(Object id, Object locker);

  /// No description provided for @techHomeLockerTicketCreatedBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo phiếu RPT-{id} cho {locker} — tủ tạm ngưng nhận đơn.'**
  String techHomeLockerTicketCreatedBlocked(Object id, Object locker);

  /// No description provided for @techHomeScheduleCreated.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo phiếu bảo trì #{id} cho {locker}.'**
  String techHomeScheduleCreated(Object id, Object locker);

  /// No description provided for @techHomeScheduleCreatedBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo phiếu bảo trì #{id} cho {locker} — tủ tạm ngưng nhận đơn tới khi kiểm tra đạt.'**
  String techHomeScheduleCreatedBlocked(Object id, Object locker);

  /// No description provided for @techHomeScheduleOneTime.
  ///
  /// In vi, this message translates to:
  /// **'Bảo trì 1 lần'**
  String get techHomeScheduleOneTime;

  /// No description provided for @techHomeLockerIncidentSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi báo sự cố cho {locker}.'**
  String techHomeLockerIncidentSent(Object locker);

  /// No description provided for @techHomeTotalBoxes.
  ///
  /// In vi, this message translates to:
  /// **'Tổng ô'**
  String get techHomeTotalBoxes;

  /// No description provided for @techHomeFaultyBoxes.
  ///
  /// In vi, this message translates to:
  /// **'Ô lỗi'**
  String get techHomeFaultyBoxes;

  /// No description provided for @techHomeXlTallBay.
  ///
  /// In vi, this message translates to:
  /// **'Khoang đứng XL'**
  String get techHomeXlTallBay;

  /// No description provided for @techHomeFixedAcceptTicket.
  ///
  /// In vi, this message translates to:
  /// **'Đã sửa xong — nghiệm thu phiếu RPT-{id}'**
  String techHomeFixedAcceptTicket(Object id);

  /// No description provided for @techHomeFixedReopenBox.
  ///
  /// In vi, this message translates to:
  /// **'Đã sửa xong — mở lại ô'**
  String get techHomeFixedReopenBox;

  /// No description provided for @techHomeConfirmBoxFaulty.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận ô hỏng (khoá ô)'**
  String get techHomeConfirmBoxFaulty;

  /// No description provided for @techHomeViewTicketToCheck.
  ///
  /// In vi, this message translates to:
  /// **'Xem phiếu RPT-{id} để kiểm tra'**
  String techHomeViewTicketToCheck(Object id);

  /// No description provided for @techHomeFinishCleaning.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất vệ sinh'**
  String get techHomeFinishCleaning;

  /// No description provided for @techHomeRestoreBox.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục ô'**
  String get techHomeRestoreBox;

  /// No description provided for @techHomeReportBoxFault.
  ///
  /// In vi, this message translates to:
  /// **'Báo hỏng ô'**
  String get techHomeReportBoxFault;

  /// No description provided for @techHomeTakeBoxOutOfService.
  ///
  /// In vi, this message translates to:
  /// **'Ngưng dùng ô'**
  String get techHomeTakeBoxOutOfService;

  /// No description provided for @techHomeMarkCleaning.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu đang vệ sinh'**
  String get techHomeMarkCleaning;

  /// No description provided for @techHomeBoxCleaning.
  ///
  /// In vi, this message translates to:
  /// **'Ô đang vệ sinh'**
  String get techHomeBoxCleaning;

  /// No description provided for @techHomeEmergencyOpen.
  ///
  /// In vi, this message translates to:
  /// **'Mở tủ khẩn cấp'**
  String get techHomeEmergencyOpen;

  /// No description provided for @techHomeBoxNumberWithType.
  ///
  /// In vi, this message translates to:
  /// **'Ô #{number} · {type}'**
  String techHomeBoxNumberWithType(Object number, Object type);

  /// No description provided for @techHomeStatusLine.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái: {status}'**
  String techHomeStatusLine(Object status);

  /// No description provided for @techHomeDefaultFaultReason.
  ///
  /// In vi, this message translates to:
  /// **'Hỏng khóa'**
  String get techHomeDefaultFaultReason;

  /// No description provided for @techHomeReportBoxFaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo hỏng ô #{number}'**
  String techHomeReportBoxFaultTitle(Object number);

  /// No description provided for @techHomeFaultReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do hỏng'**
  String get techHomeFaultReasonLabel;

  /// No description provided for @techHomeFaultReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do hỏng.'**
  String get techHomeFaultReasonRequired;

  /// No description provided for @techHomeReportFaultAction.
  ///
  /// In vi, this message translates to:
  /// **'Báo hỏng'**
  String get techHomeReportFaultAction;

  /// No description provided for @techHomeBoxFaultReported.
  ///
  /// In vi, this message translates to:
  /// **'Đã báo hỏng ô'**
  String get techHomeBoxFaultReported;

  /// No description provided for @techHomeBoxFaultReportedWithPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Đã báo hỏng ô kèm {count} ảnh'**
  String techHomeBoxFaultReportedWithPhotos(int count);

  /// No description provided for @techHomeOutOfServiceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngưng dùng ô #{number}'**
  String techHomeOutOfServiceTitle(Object number);

  /// No description provided for @techHomeOutOfServiceHint.
  ///
  /// In vi, this message translates to:
  /// **'Ô sẽ bị loại khỏi phân phối cho khách tới khi được khôi phục.'**
  String get techHomeOutOfServiceHint;

  /// No description provided for @techHomeReasonOptionalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do (tùy chọn)'**
  String get techHomeReasonOptionalLabel;

  /// No description provided for @techHomeBoxOutOfServiceDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã ngưng dùng ô'**
  String get techHomeBoxOutOfServiceDone;

  /// No description provided for @techHomeHardwareAlertsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo phần cứng (cửa mở bất thường)'**
  String get techHomeHardwareAlertsTitle;

  /// No description provided for @techHomeDoorOpenEmpty.
  ///
  /// In vi, this message translates to:
  /// **'{count} ô có cửa MỞ bất thường — không có đồ, hoặc mở quá thời gian cho phép (cửa kẹt/quên đóng).'**
  String techHomeDoorOpenEmpty(int count);

  /// No description provided for @techHomeAnomalyBoxTitle.
  ///
  /// In vi, this message translates to:
  /// **'{locker} · Ô #{number} ({type})'**
  String techHomeAnomalyBoxTitle(Object locker, Object number, Object type);

  /// No description provided for @techHomeDoorOpenReportedAt.
  ///
  /// In vi, this message translates to:
  /// **'Cửa MỞ · báo lúc {time}'**
  String techHomeDoorOpenReportedAt(Object time);

  /// No description provided for @techHomeDoorOpenShort.
  ///
  /// In vi, this message translates to:
  /// **'Cửa MỞ'**
  String get techHomeDoorOpenShort;

  /// No description provided for @techHomeDoorLeftOpenSince.
  ///
  /// In vi, this message translates to:
  /// **'Cửa MỞ quá lâu · mở từ {time}'**
  String techHomeDoorLeftOpenSince(Object time);

  /// No description provided for @techHomeAllWithCount.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả ({count})'**
  String techHomeAllWithCount(Object count);

  /// No description provided for @techHomeMyLockersWithCount.
  ///
  /// In vi, this message translates to:
  /// **'Tủ tôi phụ trách ({count})'**
  String techHomeMyLockersWithCount(Object count);

  /// No description provided for @techHomeFilterAllStatuses.
  ///
  /// In vi, this message translates to:
  /// **'Mọi trạng thái'**
  String get techHomeFilterAllStatuses;

  /// No description provided for @techHomeFilterUnclaimed.
  ///
  /// In vi, this message translates to:
  /// **'Chờ nhận'**
  String get techHomeFilterUnclaimed;

  /// No description provided for @techHomeFilterInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý'**
  String get techHomeFilterInProgress;

  /// No description provided for @techHomeNoAssignedLockers.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa được giao phụ trách tủ nào — phiếu mới được báo tới mọi KTV tủ.'**
  String get techHomeNoAssignedLockers;

  /// No description provided for @techHomeAssignedLockersBanner.
  ///
  /// In vi, this message translates to:
  /// **'Bạn phụ trách {count} tủ: {names}. Phiếu mới ở các tủ này được chuyển thẳng cho bạn.'**
  String techHomeAssignedLockersBanner(int count, Object names);

  /// No description provided for @techHomePhysicalFaultsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ô đang lỗi vật lý tại trạm'**
  String get techHomePhysicalFaultsTitle;

  /// No description provided for @techHomeLockerBoxTitle.
  ///
  /// In vi, this message translates to:
  /// **'{locker} · Ô #{number}'**
  String techHomeLockerBoxTitle(Object locker, Object number);

  /// No description provided for @techHomeUnknownReason.
  ///
  /// In vi, this message translates to:
  /// **'Không rõ lý do'**
  String get techHomeUnknownReason;

  /// No description provided for @techHomeFixedWithTicket.
  ///
  /// In vi, this message translates to:
  /// **'Đã sửa · phiếu RPT-{id}'**
  String techHomeFixedWithTicket(Object id);

  /// No description provided for @techHomeFixed.
  ///
  /// In vi, this message translates to:
  /// **'Đã sửa'**
  String get techHomeFixed;

  /// No description provided for @techHomeRoutedTicketsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu chờ bạn nhận ({count})'**
  String techHomeRoutedTicketsTitle(Object count);

  /// No description provided for @techHomeNoRoutedTickets.
  ///
  /// In vi, this message translates to:
  /// **'Không có phiếu nào chờ bạn'**
  String get techHomeNoRoutedTickets;

  /// No description provided for @techHomeNoRoutedTicketsHint.
  ///
  /// In vi, this message translates to:
  /// **'Các tủ bạn phụ trách chưa có sự cố mới.'**
  String get techHomeNoRoutedTicketsHint;

  /// No description provided for @techHomeSystemWideTickets.
  ///
  /// In vi, this message translates to:
  /// **'TOÀN HỆ THỐNG: {count} PHIẾU SỰ CỐ KIOSK'**
  String techHomeSystemWideTickets(int count);

  /// No description provided for @techHomeCountUnclaimed.
  ///
  /// In vi, this message translates to:
  /// **'{count} chờ nhận'**
  String techHomeCountUnclaimed(Object count);

  /// No description provided for @techHomeCountInProgress.
  ///
  /// In vi, this message translates to:
  /// **'{count} đang xử lý'**
  String techHomeCountInProgress(Object count);

  /// No description provided for @techHomeCountDone.
  ///
  /// In vi, this message translates to:
  /// **'{count} hoàn tất'**
  String techHomeCountDone(Object count);

  /// No description provided for @techHomeIncidentsAwaitingTech.
  ///
  /// In vi, this message translates to:
  /// **'{count} sự cố đang chờ KTV tiếp nhận xử lý'**
  String techHomeIncidentsAwaitingTech(int count);

  /// No description provided for @techHomeIncidentsAwaitingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố chờ tiếp nhận'**
  String get techHomeIncidentsAwaitingTitle;

  /// No description provided for @techHomeBeingHandledTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang được xử lý'**
  String get techHomeBeingHandledTitle;

  /// No description provided for @techHomeRecentlyDoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất gần đây'**
  String get techHomeRecentlyDoneTitle;

  /// No description provided for @techHomeNoIncidents.
  ///
  /// In vi, this message translates to:
  /// **'Không có sự cố nào'**
  String get techHomeNoIncidents;

  /// No description provided for @techHomeNoIncidentsHint.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có phiếu sự cố hay ô lỗi nào trên hệ thống.'**
  String get techHomeNoIncidentsHint;

  /// No description provided for @techHomeShiftOverview.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan ca trực'**
  String get techHomeShiftOverview;

  /// No description provided for @techHomeMetricReceived.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu\nđã nhận'**
  String get techHomeMetricReceived;

  /// No description provided for @techHomeMetricInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang\nxử lý'**
  String get techHomeMetricInProgress;

  /// No description provided for @techHomeMetricDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã\nhoàn tất'**
  String get techHomeMetricDone;

  /// No description provided for @techHomeMetricSlaOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Trễ hạn\nSLA'**
  String get techHomeMetricSlaOverdue;

  /// No description provided for @techHomeYourRating.
  ///
  /// In vi, this message translates to:
  /// **'Điểm đánh giá của bạn: {rating}'**
  String techHomeYourRating(Object rating);

  /// No description provided for @techHomeNoCustomerRatings.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đánh giá nào từ khách cho các phiếu bạn xử lý.'**
  String get techHomeNoCustomerRatings;

  /// No description provided for @techHomeStandardProcedure.
  ///
  /// In vi, this message translates to:
  /// **'Quy trình chuẩn: kiểm tra vị trí tủ, nhận phiếu, tới đúng ô, chụp ảnh nghiệm thu rồi hoàn tất để clear fault.'**
  String get techHomeStandardProcedure;

  /// No description provided for @techHomeSlaCardRestricted.
  ///
  /// In vi, this message translates to:
  /// **'Đang bị hạn chế nhận việc mới'**
  String get techHomeSlaCardRestricted;

  /// No description provided for @techHomeSlaCardWarning.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo vi phạm thời gian SLA'**
  String get techHomeSlaCardWarning;

  /// No description provided for @techHomeSlaCardSuspended.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản trong diện đình chỉ'**
  String get techHomeSlaCardSuspended;

  /// No description provided for @techHomeSlaCardNormal.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ kỹ thuật viên tốt'**
  String get techHomeSlaCardNormal;

  /// No description provided for @techHomeSlaCardUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được trạng thái SLA'**
  String get techHomeSlaCardUnknown;

  /// No description provided for @techHomeSlaPullToReload.
  ///
  /// In vi, this message translates to:
  /// **'Kéo xuống để tải lại trạng thái chế tài từ máy chủ.'**
  String get techHomeSlaPullToReload;

  /// No description provided for @techHomeCompletedCount.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn thành: {count}'**
  String techHomeCompletedCount(Object count);

  /// No description provided for @techHomeInProgressCount.
  ///
  /// In vi, this message translates to:
  /// **'Đang làm: {count}'**
  String techHomeInProgressCount(Object count);

  /// No description provided for @techHomeSlaOverdueCount.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn SLA: {count}'**
  String techHomeSlaOverdueCount(Object count);

  /// No description provided for @techHomeNoWorkYet.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa nhận việc nào'**
  String get techHomeNoWorkYet;

  /// No description provided for @techHomeNoWorkYetHint.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sang tab \"Sự cố\" để duyệt và nhận việc mới.'**
  String get techHomeNoWorkYetHint;

  /// No description provided for @techHomeActiveIncidentsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố đang xử lý ({count})'**
  String techHomeActiveIncidentsTitle(Object count);

  /// No description provided for @techHomeCompletedHistoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử đã hoàn thành ({count})'**
  String techHomeCompletedHistoryTitle(Object count);

  /// No description provided for @techHomeScheduleIntro.
  ///
  /// In vi, this message translates to:
  /// **'Lịch kiểm tra định kỳ Kiosk do quản trị tạo và giao KTV phụ trách. Khi đến hạn, bấm \"Kiểm tra\" và đánh giá từng hạng mục: tất cả đạt ⇒ dời sang chu kỳ kế tiếp; có mục không đạt ⇒ hệ thống mở phiếu giao cho bạn, hạn chỉ dời khi phiếu được hoàn tất.'**
  String get techHomeScheduleIntro;

  /// No description provided for @techHomeMineWithCount.
  ///
  /// In vi, this message translates to:
  /// **'Của tôi ({count})'**
  String techHomeMineWithCount(Object count);

  /// No description provided for @techHomeAnyDueWithCount.
  ///
  /// In vi, this message translates to:
  /// **'Mọi hạn ({count})'**
  String techHomeAnyDueWithCount(Object count);

  /// No description provided for @techHomeDueWithCount.
  ///
  /// In vi, this message translates to:
  /// **'Đến hạn ({count})'**
  String techHomeDueWithCount(Object count);

  /// No description provided for @techHomeUpcomingWithCount.
  ///
  /// In vi, this message translates to:
  /// **'Sắp tới ({count})'**
  String techHomeUpcomingWithCount(Object count);

  /// No description provided for @techHomeNoDueSchedules.
  ///
  /// In vi, this message translates to:
  /// **'Không có lịch kiểm tra Kiosk nào đến hạn'**
  String get techHomeNoDueSchedules;

  /// No description provided for @techHomeNoUpcomingSchedules.
  ///
  /// In vi, this message translates to:
  /// **'Không có lịch kiểm tra Kiosk nào sắp tới'**
  String get techHomeNoUpcomingSchedules;

  /// No description provided for @techHomeNoAssignedSchedules.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa được giao lịch kiểm tra nào'**
  String get techHomeNoAssignedSchedules;

  /// No description provided for @techHomeNoSchedulesAtAll.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có kế hoạch kiểm tra định kỳ Kiosk nào'**
  String get techHomeNoSchedulesAtAll;

  /// No description provided for @techHomeNoAssignedSchedulesHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn \"Tất cả\" để xem lịch của các KTV khác.'**
  String get techHomeNoAssignedSchedulesHint;

  /// No description provided for @techHomeNoSchedulesHint.
  ///
  /// In vi, this message translates to:
  /// **'Mọi thiết bị Kiosk đều đang trong chu kỳ bảo trì bình thường.'**
  String get techHomeNoSchedulesHint;

  /// No description provided for @techHomeOverdueByDays.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn {days} ngày'**
  String techHomeOverdueByDays(int days);

  /// No description provided for @techHomeDueToday.
  ///
  /// In vi, this message translates to:
  /// **'Đến hạn hôm nay'**
  String get techHomeDueToday;

  /// No description provided for @techHomeDueInDays.
  ///
  /// In vi, this message translates to:
  /// **'Còn {days} ngày nữa đến hạn'**
  String techHomeDueInDays(int days);

  /// No description provided for @techHomeLastFailedCompleteTicket.
  ///
  /// In vi, this message translates to:
  /// **'Lần trước không đạt — hoàn tất phiếu RPT-{id} trước khi kiểm tra lại.'**
  String techHomeLastFailedCompleteTicket(Object id);

  /// No description provided for @techHomeScheduleOwnedByOther.
  ///
  /// In vi, this message translates to:
  /// **'Lịch do KTV khác phụ trách.'**
  String get techHomeScheduleOwnedByOther;

  /// No description provided for @techHomeRoutineScheduleDefault.
  ///
  /// In vi, this message translates to:
  /// **'Lịch kiểm tra định kỳ'**
  String get techHomeRoutineScheduleDefault;

  /// No description provided for @techHomeDueBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đến hạn'**
  String get techHomeDueBadge;

  /// No description provided for @techHomeDueAt.
  ///
  /// In vi, this message translates to:
  /// **'Hạn: {date}'**
  String techHomeDueAt(Object date);

  /// No description provided for @techHomeCycleEveryDays.
  ///
  /// In vi, this message translates to:
  /// **'Chu kỳ: Mỗi {days} ngày'**
  String techHomeCycleEveryDays(Object days);

  /// No description provided for @techHomeAssignedBadge.
  ///
  /// In vi, this message translates to:
  /// **'Phụ trách'**
  String get techHomeAssignedBadge;

  /// No description provided for @techHomeLastFailedBanner.
  ///
  /// In vi, this message translates to:
  /// **'Lần trước KHÔNG ĐẠT · Chờ hoàn tất phiếu RPT-{id} trước khi kiểm tra lại'**
  String techHomeLastFailedBanner(Object id);

  /// No description provided for @techHomeHandleTicket.
  ///
  /// In vi, this message translates to:
  /// **'Xử lý phiếu RPT-{id}'**
  String techHomeHandleTicket(Object id);

  /// No description provided for @techHomeInspectAction.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra'**
  String get techHomeInspectAction;

  /// No description provided for @techHomeInspectionFailedTicket.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra KHÔNG ĐẠT — đã mở phiếu RPT-{id} giao cho bạn. Hạn kế tiếp chỉ dời khi phiếu được hoàn tất.'**
  String techHomeInspectionFailedTicket(Object id);

  /// No description provided for @techHomeKioskLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ Kiosk'**
  String get techHomeKioskLocker;

  /// No description provided for @techHomeInspectionFailedRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận KHÔNG ĐẠT cho \"{title}\".'**
  String techHomeInspectionFailedRecorded(Object title);

  /// No description provided for @techHomeInspectionPassedRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận ĐẠT cho \"{title}\".'**
  String techHomeInspectionPassedRecorded(Object title);

  /// No description provided for @techHomeInspectionPassedNextDue.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận ĐẠT cho \"{title}\" — hạn kế tiếp {date}.'**
  String techHomeInspectionPassedNextDue(Object title, Object date);

  /// No description provided for @techHomeViewWork.
  ///
  /// In vi, this message translates to:
  /// **'Xem việc'**
  String get techHomeViewWork;

  /// No description provided for @techHomeSlaExtendAssigneeOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ KTV đang được giao phiếu mới gia hạn được SLA.'**
  String get techHomeSlaExtendAssigneeOnly;

  /// No description provided for @techHomeSlaExtendLimitReached.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu RPT-{id} đã gia hạn {used}/{max} lần — liên hệ admin nếu cần thêm thời gian.'**
  String techHomeSlaExtendLimitReached(Object id, Object used, Object max);

  /// No description provided for @techHomeSlaExtended.
  ///
  /// In vi, this message translates to:
  /// **'Đã gia hạn SLA phiếu RPT-{id}'**
  String techHomeSlaExtended(Object id);

  /// No description provided for @techHomeSlaExtendedNewDue.
  ///
  /// In vi, this message translates to:
  /// **'Đã gia hạn SLA phiếu RPT-{id} — hạn mới {due}'**
  String techHomeSlaExtendedNewDue(Object id, Object due);

  /// No description provided for @techHomeReleaseTicketTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trả lại phiếu RPT-{id}'**
  String techHomeReleaseTicketTitle(Object id);

  /// No description provided for @techHomeReleaseTicketHint.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu về lại hàng chờ để KTV khác nhận; lý do được ghi vào nhật ký phiếu.'**
  String get techHomeReleaseTicketHint;

  /// No description provided for @techHomeReleaseReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do trả phiếu (bắt buộc)'**
  String get techHomeReleaseReasonLabel;

  /// No description provided for @techHomeReleaseReasonHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Cần linh kiện không có sẵn, đổi ca trực...'**
  String get techHomeReleaseReasonHint;

  /// No description provided for @techHomeReleaseReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do trả phiếu.'**
  String get techHomeReleaseReasonRequired;

  /// No description provided for @techHomeReleaseTicketAction.
  ///
  /// In vi, this message translates to:
  /// **'Trả lại phiếu'**
  String get techHomeReleaseTicketAction;

  /// No description provided for @techHomeTicketReleased.
  ///
  /// In vi, this message translates to:
  /// **'Đã trả phiếu RPT-{id} về hàng chờ.'**
  String techHomeTicketReleased(Object id);

  /// No description provided for @techHomeRejectIncidentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không xác nhận sự cố RPT-{id}'**
  String techHomeRejectIncidentTitle(Object id);

  /// No description provided for @techHomeRejectIncidentHint.
  ///
  /// In vi, this message translates to:
  /// **'Dùng khi đã kiểm tra tại tủ và ô hoạt động bình thường. Phiếu được đóng, ô trở lại hoạt động và phản hồi dưới đây được gửi cho người báo.'**
  String get techHomeRejectIncidentHint;

  /// No description provided for @techHomeReporterFeedbackLabel.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi cho người báo (bắt buộc)'**
  String get techHomeReporterFeedbackLabel;

  /// No description provided for @techHomeReporterFeedbackHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Đã thử đóng/mở ô 3 lần, cửa và khoá hoạt động bình thường.'**
  String get techHomeReporterFeedbackHint;

  /// No description provided for @techHomeReporterFeedbackRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng ghi phản hồi cho người báo.'**
  String get techHomeReporterFeedbackRequired;

  /// No description provided for @techHomeRejectPhotosLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hiện trường'**
  String get techHomeRejectPhotosLabel;

  /// No description provided for @techHomeCloseAndReply.
  ///
  /// In vi, this message translates to:
  /// **'Đóng phiếu & phản hồi'**
  String get techHomeCloseAndReply;

  /// No description provided for @techHomeTicketRejectedDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng phiếu RPT-{id} và gửi phản hồi cho người báo.'**
  String techHomeTicketRejectedDone(Object id);

  /// No description provided for @techHomeDevicesLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách thiết bị: {error}'**
  String techHomeDevicesLoadFailed(Object error);

  /// No description provided for @techHomeIotDevices.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị IoT'**
  String get techHomeIotDevices;

  /// No description provided for @techHomeNoDevices.
  ///
  /// In vi, this message translates to:
  /// **'Không có thiết bị nào'**
  String get techHomeNoDevices;

  /// No description provided for @techHomeNoDevicesHint.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bộ điều khiển nào gắn với tủ bạn phụ trách.'**
  String get techHomeNoDevicesHint;

  /// No description provided for @techHomeDeviceNumber.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị #{id}'**
  String techHomeDeviceNumber(Object id);

  /// No description provided for @techHomeLastSignal.
  ///
  /// In vi, this message translates to:
  /// **'Tín hiệu cuối: {time}'**
  String techHomeLastSignal(Object time);

  /// No description provided for @techHomeNoSignalYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nhận tín hiệu nào'**
  String get techHomeNoSignalYet;

  /// No description provided for @techHomeDevicesHint.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái do máy chủ tính theo tín hiệu gần nhất của thiết bị. Chạm vào thiết bị để xem nhật ký hoặc khởi động lại bộ điều khiển.'**
  String get techHomeDevicesHint;

  /// No description provided for @techHomeLandingPadPill.
  ///
  /// In vi, this message translates to:
  /// **'Bãi đáp'**
  String get techHomeLandingPadPill;

  /// No description provided for @techHomeLockerLevelPill.
  ///
  /// In vi, this message translates to:
  /// **'Cấp tủ'**
  String get techHomeLockerLevelPill;

  /// No description provided for @techHomeBlocksLockerPill.
  ///
  /// In vi, this message translates to:
  /// **'Ngưng cả tủ'**
  String get techHomeBlocksLockerPill;

  /// No description provided for @techHomeFromRoutineInspection.
  ///
  /// In vi, this message translates to:
  /// **'Từ kiểm tra định kỳ · SCH-{id}'**
  String techHomeFromRoutineInspection(Object id);

  /// No description provided for @techHomeNewBadge.
  ///
  /// In vi, this message translates to:
  /// **'MỚI'**
  String get techHomeNewBadge;

  /// No description provided for @techHomeLockerBoxShort.
  ///
  /// In vi, this message translates to:
  /// **'{locker} · Ô {box}'**
  String techHomeLockerBoxShort(Object locker, Object box);

  /// No description provided for @techHomeClaimSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận việc thành công'**
  String get techHomeClaimSuccess;

  /// No description provided for @techHomeClaimAction.
  ///
  /// In vi, this message translates to:
  /// **'Nhận việc'**
  String get techHomeClaimAction;

  /// No description provided for @techHomeNoExtensionsLeft.
  ///
  /// In vi, this message translates to:
  /// **'Hết lượt gia hạn'**
  String get techHomeNoExtensionsLeft;

  /// No description provided for @techHomeAddPhotosShort.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh (+)'**
  String get techHomeAddPhotosShort;

  /// No description provided for @techHomeAcceptanceAction.
  ///
  /// In vi, this message translates to:
  /// **'Nghiệm thu'**
  String get techHomeAcceptanceAction;

  /// No description provided for @techHomeTicketJustUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu RPT-{id} vừa được cập nhật.'**
  String techHomeTicketJustUpdated(Object id);

  /// No description provided for @techHomeSlaExtendedHours.
  ///
  /// In vi, this message translates to:
  /// **'Đã gia hạn SLA (+{hours} h)'**
  String techHomeSlaExtendedHours(Object hours);

  /// No description provided for @techHomeOverdueAfterExtension.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn (sau gia hạn +{hours} h)'**
  String techHomeOverdueAfterExtension(Object hours);

  /// No description provided for @techHomeSlaOverdueBadge.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn SLA'**
  String get techHomeSlaOverdueBadge;

  /// No description provided for @techHomeAssigneeYou.
  ///
  /// In vi, this message translates to:
  /// **'{name} (bạn)'**
  String techHomeAssigneeYou(Object name);

  /// No description provided for @techHomeSlaDueAt.
  ///
  /// In vi, this message translates to:
  /// **'Hạn SLA: {time}'**
  String techHomeSlaDueAt(Object time);

  /// No description provided for @techHomeExtensionReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do gia hạn: {reason}'**
  String techHomeExtensionReason(Object reason);

  /// No description provided for @techHomeCustomerComplaint.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung khách phản ánh:'**
  String get techHomeCustomerComplaint;

  /// No description provided for @techHomeCustomerScenePhotos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hiện trường do khách gửi'**
  String get techHomeCustomerScenePhotos;

  /// No description provided for @techHomeClaimNow.
  ///
  /// In vi, this message translates to:
  /// **'Nhận việc ngay'**
  String get techHomeClaimNow;

  /// No description provided for @techHomeInspectAndLockBox.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra ô & Khóa sự cố tại Kiosk'**
  String get techHomeInspectAndLockBox;

  /// No description provided for @techHomeAcceptAndComplete.
  ///
  /// In vi, this message translates to:
  /// **'Nghiệm thu & Hoàn tất xử lý'**
  String get techHomeAcceptAndComplete;

  /// No description provided for @techHomeNotAsDescribed.
  ///
  /// In vi, this message translates to:
  /// **'Không đúng mô tả — đóng phiếu & phản hồi'**
  String get techHomeNotAsDescribed;

  /// No description provided for @techHomeReleaseToQueue.
  ///
  /// In vi, this message translates to:
  /// **'Trả lại phiếu về hàng chờ'**
  String get techHomeReleaseToQueue;

  /// No description provided for @techHomeTicketHandledByName.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu đang do {assignee} xử lý — chỉ người được giao mới hoàn tất được.'**
  String techHomeTicketHandledByName(Object assignee);

  /// No description provided for @techHomeTicketBeingHandled.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu đang được xử lý.'**
  String get techHomeTicketBeingHandled;

  /// No description provided for @techHomeTicketNoKiosk.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu sự cố không gắn với trạm Kiosk nào.'**
  String get techHomeTicketNoKiosk;

  /// No description provided for @techHomeBoxIncidentResolved.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật trạng thái ô tủ và xử lý sự cố thành công!'**
  String get techHomeBoxIncidentResolved;

  /// No description provided for @techHomeScenePhotosSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu ảnh xác nhận hiện trường'**
  String get techHomeScenePhotosSaved;

  /// No description provided for @techHomeOpenForDays.
  ///
  /// In vi, this message translates to:
  /// **'Mở {count} ngày'**
  String techHomeOpenForDays(Object count);

  /// No description provided for @techHomeOpenForHours.
  ///
  /// In vi, this message translates to:
  /// **'Mở {count} giờ'**
  String techHomeOpenForHours(Object count);

  /// No description provided for @techHomeOpenForMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Mở {count} phút'**
  String techHomeOpenForMinutes(Object count);

  /// No description provided for @techHomeJustOpened.
  ///
  /// In vi, this message translates to:
  /// **'Vừa mở'**
  String get techHomeJustOpened;

  /// No description provided for @techHomeMarkDeviceErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu thiết bị lỗi'**
  String get techHomeMarkDeviceErrorTitle;

  /// No description provided for @techHomeMarkDeviceOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu thiết bị mất kết nối'**
  String get techHomeMarkDeviceOfflineTitle;

  /// No description provided for @techHomeMarkDeviceErrorBody.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị \"{device}\" sẽ được đánh dấu lỗi cho tới khi bộ điều khiển gửi tín hiệu trở lại. Tiếp tục?'**
  String techHomeMarkDeviceErrorBody(Object device);

  /// No description provided for @techHomeMarkDeviceOfflineBody.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị \"{device}\" sẽ được đánh dấu mất kết nối cho tới khi bộ điều khiển gửi tín hiệu trở lại. Tiếp tục?'**
  String techHomeMarkDeviceOfflineBody(Object device);

  /// No description provided for @techHomeMarkAction.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu'**
  String get techHomeMarkAction;

  /// No description provided for @techHomeDeviceMarkedError.
  ///
  /// In vi, this message translates to:
  /// **'Đã đánh dấu thiết bị lỗi.'**
  String get techHomeDeviceMarkedError;

  /// No description provided for @techHomeDeviceMarkedOffline.
  ///
  /// In vi, this message translates to:
  /// **'Đã đánh dấu thiết bị mất kết nối.'**
  String get techHomeDeviceMarkedOffline;

  /// No description provided for @techHomeRestartControllerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khởi động lại bộ điều khiển'**
  String get techHomeRestartControllerTitle;

  /// No description provided for @techHomeRestartControllerBody.
  ///
  /// In vi, this message translates to:
  /// **'Bộ điều khiển \"{device}\" sẽ khởi động lại tiến trình điều khiển tủ (không khởi động lại máy). Trong lúc đó tủ tạm không mở ô được. Tiếp tục?'**
  String techHomeRestartControllerBody(Object device);

  /// No description provided for @techHomeRestartAction.
  ///
  /// In vi, this message translates to:
  /// **'Khởi động lại'**
  String get techHomeRestartAction;

  /// No description provided for @techHomeDeviceIdLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã thiết bị'**
  String get techHomeDeviceIdLabel;

  /// No description provided for @techHomeLastSignalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tín hiệu cuối'**
  String get techHomeLastSignalLabel;

  /// No description provided for @techHomeNoSignalShort.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nhận tín hiệu'**
  String get techHomeNoSignalShort;

  /// No description provided for @techHomeConnectionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối'**
  String get techHomeConnectionLabel;

  /// No description provided for @techHomeDeviceLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được thiết bị: {error}'**
  String techHomeDeviceLoadFailed(Object error);

  /// No description provided for @techHomeDeviceStatusHint.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái do máy chủ tính theo tín hiệu gần nhất; chỉ đánh dấu tay khi biết chắc thiết bị đã mất kết nối hoặc hỏng.'**
  String get techHomeDeviceStatusHint;

  /// No description provided for @techHomeWaitingForLocker.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ tủ phản hồi...'**
  String get techHomeWaitingForLocker;

  /// No description provided for @techHomeMarkOffline.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu mất kết nối'**
  String get techHomeMarkOffline;

  /// No description provided for @techHomeMarkError.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu lỗi'**
  String get techHomeMarkError;

  /// No description provided for @techHomeActivityLog.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký hoạt động'**
  String get techHomeActivityLog;

  /// No description provided for @techHomeLogLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được nhật ký: {error}'**
  String techHomeLogLoadFailed(Object error);

  /// No description provided for @techHomeNoLogsYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có nhật ký.'**
  String get techHomeNoLogsYet;

  /// No description provided for @techHomeQuickChipInspectScene.
  ///
  /// In vi, this message translates to:
  /// **'📸 Kiểm tra hiện trường'**
  String get techHomeQuickChipInspectScene;

  /// No description provided for @techHomeQuickChipReplacePart.
  ///
  /// In vi, this message translates to:
  /// **'🔧 Thay thế linh kiện'**
  String get techHomeQuickChipReplacePart;

  /// No description provided for @techHomeQuickChipCheckPowerBoard.
  ///
  /// In vi, this message translates to:
  /// **'⚡ Kiểm tra bo mạch nguồn'**
  String get techHomeQuickChipCheckPowerBoard;

  /// No description provided for @techHomeQuickChipCleanBox.
  ///
  /// In vi, this message translates to:
  /// **'🧹 Vệ sinh ô tủ sạch sẽ'**
  String get techHomeQuickChipCleanBox;

  /// No description provided for @techHomeQuickChipAdjustLatch.
  ///
  /// In vi, this message translates to:
  /// **'🚪 Cân chỉnh chốt & then'**
  String get techHomeQuickChipAdjustLatch;

  /// No description provided for @techHomeTechLogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký & Lịch sử xử lý của KTV:'**
  String get techHomeTechLogTitle;

  /// No description provided for @techHomeTechLogLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được nhật ký xử lý: {error}'**
  String techHomeTechLogLoadFailed(Object error);

  /// No description provided for @techHomeNoTechLogsHint.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú xử lý nào. Thao tác \"Kiểm tra ô & Khóa sự cố\" hoặc \"Nghiệm thu\" sẽ tự động lưu lại đầy đủ tại đây.'**
  String get techHomeNoTechLogsHint;

  /// No description provided for @techHomeTechNumber.
  ///
  /// In vi, this message translates to:
  /// **'KTV #{id}'**
  String techHomeTechNumber(Object id);

  /// No description provided for @techHomeLogViewerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký · {time}'**
  String techHomeLogViewerTitle(Object time);

  /// No description provided for @techHomeAddLogStep.
  ///
  /// In vi, this message translates to:
  /// **'Thêm bước xử lý / ghi chú nhanh...'**
  String get techHomeAddLogStep;

  /// No description provided for @techHomeLogNoteHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập ghi chú xử lý...'**
  String get techHomeLogNoteHint;

  /// No description provided for @techHomeQuickNoteReplacedLock.
  ///
  /// In vi, this message translates to:
  /// **'Đã thay thế linh kiện khóa điện tử'**
  String get techHomeQuickNoteReplacedLock;

  /// No description provided for @techHomeQuickNoteAdjustedHinge.
  ///
  /// In vi, this message translates to:
  /// **'Đã cân chỉnh then & bản lề cửa ô tủ'**
  String get techHomeQuickNoteAdjustedHinge;

  /// No description provided for @techHomeQuickNoteCheckedBoard.
  ///
  /// In vi, this message translates to:
  /// **'Đã kiểm tra bo mạch điều khiển & nguồn'**
  String get techHomeQuickNoteCheckedBoard;

  /// No description provided for @techHomeQuickNoteCleanedTested.
  ///
  /// In vi, this message translates to:
  /// **'Đã vệ sinh sạch sẽ, test đóng mở 3 lần'**
  String get techHomeQuickNoteCleanedTested;

  /// No description provided for @techHomeBoxNotInLayout.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy ô trong sơ đồ tủ.'**
  String get techHomeBoxNotInLayout;

  /// No description provided for @techHomeBoxHoldsOrderNoTest.
  ///
  /// In vi, this message translates to:
  /// **'Ô đang giữ đồ/đơn của khách — không mở thử.'**
  String get techHomeBoxHoldsOrderNoTest;

  /// No description provided for @techHomeBoxCheckFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không kiểm tra được ô ({error}).'**
  String techHomeBoxCheckFailed(Object error);

  /// No description provided for @techHomeAfterPhotoRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chụp ít nhất 1 ảnh sau khi sửa xong để nghiệm thu.'**
  String get techHomeAfterPhotoRequired;

  /// No description provided for @techHomeBoxLabelLower.
  ///
  /// In vi, this message translates to:
  /// **'ô #{number}'**
  String techHomeBoxLabelLower(Object number);

  /// No description provided for @techHomeLandingPadRestored.
  ///
  /// In vi, this message translates to:
  /// **'Bãi đáp đã hoạt động lại.'**
  String get techHomeLandingPadRestored;

  /// No description provided for @techHomeLockerRestored.
  ///
  /// In vi, this message translates to:
  /// **'Tủ đã hoạt động lại.'**
  String get techHomeLockerRestored;

  /// No description provided for @techHomeBoxRestoredTestOpened.
  ///
  /// In vi, this message translates to:
  /// **'Ô đã hoạt động lại, đã gửi lệnh mở thử {box}.'**
  String techHomeBoxRestoredTestOpened(Object box);

  /// No description provided for @techHomeBoxRestored.
  ///
  /// In vi, this message translates to:
  /// **'Ô tủ đã hoạt động lại.'**
  String get techHomeBoxRestored;

  /// No description provided for @techHomeResolvedWithRestored.
  ///
  /// In vi, this message translates to:
  /// **'Đã nghiệm thu và hoàn tất sự cố! {restored}'**
  String techHomeResolvedWithRestored(Object restored);

  /// No description provided for @techHomeResolvedTestOpenFailed.
  ///
  /// In vi, this message translates to:
  /// **'Đã nghiệm thu và hoàn tất sự cố, nhưng chưa mở thử được {box}: {error}'**
  String techHomeResolvedTestOpenFailed(Object box, Object error);

  /// No description provided for @techHomeRequiredBadge.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc'**
  String get techHomeRequiredBadge;

  /// No description provided for @techHomeIncidentRpt.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố RPT-{id}'**
  String techHomeIncidentRpt(Object id);

  /// No description provided for @techHomeResolveSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nghiệm thu hoàn tất sửa chữa'**
  String get techHomeResolveSheetTitle;

  /// No description provided for @techHomeResolveSheetSubtitleWithBox.
  ///
  /// In vi, this message translates to:
  /// **'{locker} · Ô {box} · RPT-{id} · {title}'**
  String techHomeResolveSheetSubtitleWithBox(
    Object locker,
    Object box,
    Object id,
    Object title,
  );

  /// No description provided for @techHomeScenePhotosBeforeAfter.
  ///
  /// In vi, this message translates to:
  /// **'Hình ảnh hiện trường (Trước & Sau khi sửa)'**
  String get techHomeScenePhotosBeforeAfter;

  /// No description provided for @techHomeBeforeRepair.
  ///
  /// In vi, this message translates to:
  /// **'Trước khi sửa'**
  String get techHomeBeforeRepair;

  /// No description provided for @techHomeExistingScenePhotos.
  ///
  /// In vi, this message translates to:
  /// **'Đã có {count} ảnh hiện trường / người báo đối chứng'**
  String techHomeExistingScenePhotos(int count);

  /// No description provided for @techHomeBeforeRepairOptional.
  ///
  /// In vi, this message translates to:
  /// **'Tuỳ chọn · lưu thành ảnh xác nhận hiện trường'**
  String get techHomeBeforeRepairOptional;

  /// No description provided for @techHomeScenePhotosBeforeRepair.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hiện trường trước khi sửa'**
  String get techHomeScenePhotosBeforeRepair;

  /// No description provided for @techHomeTakeMorePhotos.
  ///
  /// In vi, this message translates to:
  /// **'Chụp thêm ảnh'**
  String get techHomeTakeMorePhotos;

  /// No description provided for @techHomeDuringRepair.
  ///
  /// In vi, this message translates to:
  /// **'Trong quá trình sửa'**
  String get techHomeDuringRepair;

  /// No description provided for @techHomeDuringRepairHint.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh thao tác kỹ thuật, thay thế linh kiện (tuỳ chọn)'**
  String get techHomeDuringRepairHint;

  /// No description provided for @techHomeTakeRepairPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh quá trình sửa'**
  String get techHomeTakeRepairPhotos;

  /// No description provided for @techHomeAfterRepair.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi xong'**
  String get techHomeAfterRepair;

  /// No description provided for @techHomeAcceptancePhotoRequired.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh nghiệm thu — cần ít nhất 1 ảnh'**
  String get techHomeAcceptancePhotoRequired;

  /// No description provided for @techHomeAcceptancePhotoOptional.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh nghiệm thu (tuỳ chọn)'**
  String get techHomeAcceptancePhotoOptional;

  /// No description provided for @techHomeTechNotesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú kỹ thuật & linh kiện'**
  String get techHomeTechNotesTitle;

  /// No description provided for @techHomeTechNotesHint.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả chi tiết linh kiện thay thế, các bước xử lý...'**
  String get techHomeTechNotesHint;

  /// No description provided for @techHomeCheckingTestOpen.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra ô trước khi cho phép mở thử...'**
  String get techHomeCheckingTestOpen;

  /// No description provided for @techHomeTestOpenAfterRepair.
  ///
  /// In vi, this message translates to:
  /// **'Mở thử ô sau sửa'**
  String get techHomeTestOpenAfterRepair;

  /// No description provided for @techHomeTestOpenHintWithBox.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi hoàn tất phiếu, gửi lệnh mở ô #{box} để kiểm tra chốt khoá.'**
  String techHomeTestOpenHintWithBox(Object box);

  /// No description provided for @techHomeTestOpenHint.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi hoàn tất phiếu, gửi lệnh mở ô để kiểm tra chốt khoá.'**
  String get techHomeTestOpenHint;

  /// No description provided for @techHomeTestOpenNotSuggested.
  ///
  /// In vi, this message translates to:
  /// **'Không đề nghị mở thử ô: {reason}'**
  String techHomeTestOpenNotSuggested(Object reason);

  /// No description provided for @techHomeSavingAcceptance.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu nghiệm thu...'**
  String get techHomeSavingAcceptance;

  /// No description provided for @techHomeConfirmAndCompleteRepair.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận & Hoàn tất sửa chữa'**
  String get techHomeConfirmAndCompleteRepair;

  /// No description provided for @techHomeScenePhotoRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chụp ít nhất 1 ảnh hiện trường.'**
  String get techHomeScenePhotoRequired;

  /// No description provided for @techHomeSceneConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận hiện trường'**
  String get techHomeSceneConfirmTitle;

  /// No description provided for @techHomeSceneConfirmHint.
  ///
  /// In vi, this message translates to:
  /// **'Chụp hiện trạng ô tủ ngay khi tới nơi (cửa, khoá, bo mạch...). Ảnh được lưu vào phiếu làm bằng chứng trước khi sửa.'**
  String get techHomeSceneConfirmHint;

  /// No description provided for @techHomeSceneNoteHint.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú hiện trạng (tuỳ chọn)...'**
  String get techHomeSceneNoteHint;

  /// No description provided for @techHomeCapturedScenePhotos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hiện trường KTV đã chụp ({count}):'**
  String techHomeCapturedScenePhotos(Object count);

  /// No description provided for @techHomeTakeMoreScenePhotos.
  ///
  /// In vi, this message translates to:
  /// **'Chụp thêm ảnh hiện trường mới (tuỳ chọn):'**
  String get techHomeTakeMoreScenePhotos;

  /// No description provided for @techHomeSaveScenePhotos.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ảnh hiện trường'**
  String get techHomeSaveScenePhotos;

  /// No description provided for @techHomeCustomerShort.
  ///
  /// In vi, this message translates to:
  /// **'Khách'**
  String get techHomeCustomerShort;

  /// No description provided for @techHomeOpenBoxError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi mở ô: {error}'**
  String techHomeOpenBoxError(Object error);

  /// No description provided for @techHomeInvalidTicket.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu không hợp lệ.'**
  String get techHomeInvalidTicket;

  /// No description provided for @techHomeBoxIncidentSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra ô & Xử lý sự cố'**
  String get techHomeBoxIncidentSheetTitle;

  /// No description provided for @techHomeStep1PickBox.
  ///
  /// In vi, this message translates to:
  /// **'1. Chọn ô gặp sự cố tại Kiosk:'**
  String get techHomeStep1PickBox;

  /// No description provided for @techHomeBoxIncidentOnlyReportedBox.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu báo ô #{number} nên chỉ kiểm tra và mở ô này. Muốn thử các ô khác, dùng tab Kiểm tra tủ.'**
  String techHomeBoxIncidentOnlyReportedBox(Object number);

  /// No description provided for @techHomeKioskNoBoxes.
  ///
  /// In vi, this message translates to:
  /// **'Kiosk này chưa có danh sách ô.'**
  String get techHomeKioskNoBoxes;

  /// No description provided for @techHomeOrderLookupFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tra được đơn trong ô ({error}). Kiểm tra thực tế (mở khẩn cấp) trước khi chọn phương án — tạm thời chỉ khoá ô.'**
  String techHomeOrderLookupFailed(Object error);

  /// No description provided for @techHomeEmergencyOpenShort.
  ///
  /// In vi, this message translates to:
  /// **'Mở khẩn cấp'**
  String get techHomeEmergencyOpenShort;

  /// No description provided for @techHomeBoxHasCustomerItems.
  ///
  /// In vi, this message translates to:
  /// **'Ô ĐANG CHỨA ĐỒ CỦA KHÁCH!'**
  String get techHomeBoxHasCustomerItems;

  /// No description provided for @techHomeActiveOrderLine.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng: {code} · Khách: {customer}'**
  String techHomeActiveOrderLine(Object code, Object customer);

  /// No description provided for @techHomeBoxNoActiveOrder.
  ///
  /// In vi, this message translates to:
  /// **'Ô KHÔNG CÓ ĐƠN HÀNG HOẠT ĐỘNG'**
  String get techHomeBoxNoActiveOrder;

  /// No description provided for @techHomeBoxNoActiveOrderHint.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống không tìm thấy đơn hàng trong ô này. Có thể khách đã lấy đồ, kẹt cảm biến hoặc báo nhầm ô. KTV hãy mở khẩn cấp để kiểm tra thực tế.'**
  String get techHomeBoxNoActiveOrderHint;

  /// No description provided for @techHomeBoxCurrentlyEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Ô hiện tại đang trống (Không có đồ bên trong)'**
  String get techHomeBoxCurrentlyEmpty;

  /// No description provided for @techHomeStep2PickGoodsOption.
  ///
  /// In vi, this message translates to:
  /// **'2. Chọn phương án xử lý hàng trong ô:'**
  String get techHomeStep2PickGoodsOption;

  /// No description provided for @techHomeStep2PickOption.
  ///
  /// In vi, this message translates to:
  /// **'2. Chọn phương án xử lý:'**
  String get techHomeStep2PickOption;

  /// No description provided for @techHomeOptionRelocateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều chuyển sang ô trống mới (Khuyến nghị)'**
  String get techHomeOptionRelocateTitle;

  /// No description provided for @techHomeOptionRelocateHint.
  ///
  /// In vi, this message translates to:
  /// **'Dọn đồ sang ô trống khác cùng Kiosk, cấp mã PIN mới cho khách & Khóa ô cũ.'**
  String get techHomeOptionRelocateHint;

  /// No description provided for @techHomeNoFreeBoxes.
  ///
  /// In vi, this message translates to:
  /// **'⚠️ Trạm Kiosk không còn ô trống nào! Hãy chọn phương án giao trực tiếp hoặc niêm phong.'**
  String get techHomeNoFreeBoxes;

  /// No description provided for @techHomePickTargetBox.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ô trống đích'**
  String get techHomePickTargetBox;

  /// No description provided for @techHomeTargetBoxOption.
  ///
  /// In vi, this message translates to:
  /// **'Ô #{number} ({type})'**
  String techHomeTargetBoxOption(Object number, Object type);

  /// No description provided for @techHomeOptionHandoverTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khách hàng có mặt - Bàn giao trực tiếp'**
  String get techHomeOptionHandoverTitle;

  /// No description provided for @techHomeOptionHandoverHint.
  ///
  /// In vi, this message translates to:
  /// **'Khách đang ở tại trạm nhận đồ trực tiếp, hoàn tất đơn & Khóa ô cũ.'**
  String get techHomeOptionHandoverHint;

  /// No description provided for @techHomeHandoverCodeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã PIN 6 số hoặc mã QR của đơn (bắt buộc)'**
  String get techHomeHandoverCodeLabel;

  /// No description provided for @techHomeHandoverCodeHint.
  ///
  /// In vi, this message translates to:
  /// **'Khách đọc/đưa mã lấy hàng để xác nhận bàn giao'**
  String get techHomeHandoverCodeHint;

  /// No description provided for @techHomeOptionHubTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiosk hết ô trống - Niêm phong đưa về Hub'**
  String get techHomeOptionHubTitle;

  /// No description provided for @techHomeOptionHubHint.
  ///
  /// In vi, this message translates to:
  /// **'Đóng túi niêm phong an toàn, quét mã Seal đưa về Hub lưu trữ & Khóa ô cũ.'**
  String get techHomeOptionHubHint;

  /// No description provided for @techHomeSealCodeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã Seal niêm phong (bắt buộc)'**
  String get techHomeSealCodeLabel;

  /// No description provided for @techHomeSealCodeHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập đúng mã in trên túi niêm phong'**
  String get techHomeSealCodeHint;

  /// No description provided for @techHomeOptionQuickFixKeepTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra & Xử lý tại chỗ (Không chuyển dọn đồ)'**
  String get techHomeOptionQuickFixKeepTitle;

  /// No description provided for @techHomeOptionQuickFixKeepHint.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra cảm biến, đóng chặt cửa hoặc hỗ trợ khách tại chỗ mà không cần dọn đồ.'**
  String get techHomeOptionQuickFixKeepHint;

  /// No description provided for @techHomeOptionQuickFixTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra & Xử lý tại chỗ (Khuyến nghị)'**
  String get techHomeOptionQuickFixTitle;

  /// No description provided for @techHomeOptionQuickFixHint.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra vật lý (cảm biến, chốt khóa, vệ sinh). Nếu user báo nhầm hoặc lỗi nhẹ đã khắc phục xong, không cần khóa ô.'**
  String get techHomeOptionQuickFixHint;

  /// No description provided for @techHomeOptionLockFaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lỗi phần cứng & Khóa ô bảo trì (FAULT)'**
  String get techHomeOptionLockFaultTitle;

  /// No description provided for @techHomeOptionLockFaultHint.
  ///
  /// In vi, this message translates to:
  /// **'Cần linh kiện thay thế hoặc bảo dưỡng sâu. Tạm ngưng hoạt động ô tủ để kỹ thuật viên sửa chữa.'**
  String get techHomeOptionLockFaultHint;

  /// No description provided for @techHomeLockForMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'Khóa ô tủ để bảo trì (Trạng thái: FAULT)'**
  String get techHomeLockForMaintenance;

  /// No description provided for @techHomeKeepActiveWithGoods.
  ///
  /// In vi, this message translates to:
  /// **'Giữ ô tủ hoạt động (Đang giữ hàng của khách)'**
  String get techHomeKeepActiveWithGoods;

  /// No description provided for @techHomeKeepActiveNormal.
  ///
  /// In vi, this message translates to:
  /// **'Giữ ô tủ hoạt động bình thường (AVAILABLE)'**
  String get techHomeKeepActiveNormal;

  /// No description provided for @techHomeLockOnlyHint.
  ///
  /// In vi, this message translates to:
  /// **'Kịch bản Khóa ô bảo trì (FAULT) luôn khóa ô để bảo dưỡng. Nếu không cần khóa ô, vui lòng chọn kịch bản \"Kiểm tra & Xử lý tại chỗ\".'**
  String get techHomeLockOnlyHint;

  /// No description provided for @techHomeLockedHint.
  ///
  /// In vi, this message translates to:
  /// **'Ô tủ sẽ bị tạm ngưng và không nhận đơn mới cho đến khi hoàn tất sửa chữa.'**
  String get techHomeLockedHint;

  /// No description provided for @techHomeNotLockedWithGoodsHint.
  ///
  /// In vi, this message translates to:
  /// **'Không khóa ô tủ. Đồ của khách vẫn được giữ an toàn trong ô và không bị trả về ô trống.'**
  String get techHomeNotLockedWithGoodsHint;

  /// No description provided for @techHomeNotLockedHint.
  ///
  /// In vi, this message translates to:
  /// **'Không khóa ô tủ. Phù hợp khi khách hàng báo nhầm hoặc sự cố đã được xử lý ngay tại chỗ.'**
  String get techHomeNotLockedHint;

  /// No description provided for @techHomeStep3ReasonNotes.
  ///
  /// In vi, this message translates to:
  /// **'3. Lý do & Ghi chú xử lý:'**
  String get techHomeStep3ReasonNotes;

  /// No description provided for @techHomeSystemRecordedIncident.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố ô tủ ghi nhận từ hệ thống'**
  String get techHomeSystemRecordedIncident;

  /// No description provided for @techHomeFailedInspectionContent.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung kiểm tra định kỳ không đạt:'**
  String get techHomeFailedInspectionContent;

  /// No description provided for @techHomeCustomerReportedReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do khách hàng phản ánh:'**
  String get techHomeCustomerReportedReason;

  /// No description provided for @techHomeTechFieldNotesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú hiện trường của KTV (Ghi riêng):'**
  String get techHomeTechFieldNotesLabel;

  /// No description provided for @techHomeTechFieldNotesHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập hiện trạng kiểm tra, nhận định của KTV...'**
  String get techHomeTechFieldNotesHint;

  /// No description provided for @techHomeStep4ScenePhotos.
  ///
  /// In vi, this message translates to:
  /// **'4. Ảnh hiện trường / Đối chứng (KTV kiểm tra):'**
  String get techHomeStep4ScenePhotos;

  /// No description provided for @techHomeExistingScenePhotosColon.
  ///
  /// In vi, this message translates to:
  /// **'Đã có {count} ảnh hiện trường / người báo đối chứng:'**
  String techHomeExistingScenePhotosColon(int count);

  /// No description provided for @techHomeComparisonScenePhotos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hiện trường đối chứng'**
  String get techHomeComparisonScenePhotos;

  /// No description provided for @techHomeStep5RepairPhotos.
  ///
  /// In vi, this message translates to:
  /// **'5. Ảnh trong quá trình sửa:'**
  String get techHomeStep5RepairPhotos;

  /// No description provided for @techHomeStep5RepairPhotosHint.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh tháo lắp linh kiện, thao tác kỹ thuật, kiểm tra cảm biến hoặc xử lý đồ:'**
  String get techHomeStep5RepairPhotosHint;

  /// No description provided for @techHomeExistingRepairPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Đã có {count} ảnh trong quá trình sửa:'**
  String techHomeExistingRepairPhotos(int count);

  /// No description provided for @techHomeTakeMoreRepairPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Chụp thêm ảnh quá trình sửa mới (tuỳ chọn):'**
  String get techHomeTakeMoreRepairPhotos;

  /// No description provided for @techHomeUpdating.
  ///
  /// In vi, this message translates to:
  /// **'Đang cập nhật...'**
  String get techHomeUpdating;

  /// No description provided for @techHomeConfirmAndUpdate.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận & Cập nhật hệ thống'**
  String get techHomeConfirmAndUpdate;

  /// No description provided for @techHomeCellTypeStandard.
  ///
  /// In vi, this message translates to:
  /// **'Chuẩn'**
  String get techHomeCellTypeStandard;

  /// No description provided for @techHomeForceOpenReasonForgotPin.
  ///
  /// In vi, this message translates to:
  /// **'Khách quên mã PIN / không liên lạc được'**
  String get techHomeForceOpenReasonForgotPin;

  /// No description provided for @techHomeForceOpenReasonJammed.
  ///
  /// In vi, this message translates to:
  /// **'Cửa ô bị kẹt cơ học / lỗi chốt từ'**
  String get techHomeForceOpenReasonJammed;

  /// No description provided for @techHomeForceOpenReasonTicketCheck.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra ô khi xử lý phiếu sự cố'**
  String get techHomeForceOpenReasonTicketCheck;

  /// No description provided for @techHomeForceOpenReasonManagement.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra theo yêu cầu ban quản lý'**
  String get techHomeForceOpenReasonManagement;

  /// No description provided for @techHomeForceOpenReasonEmergency.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố khẩn cấp / nghi rò rỉ hoặc dị vật'**
  String get techHomeForceOpenReasonEmergency;

  /// No description provided for @techHomeForceOpenReasonOther.
  ///
  /// In vi, this message translates to:
  /// **'Lý do khác…'**
  String get techHomeForceOpenReasonOther;

  /// No description provided for @techHomeForceOpenSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi lệnh mở khẩn cấp {box}.'**
  String techHomeForceOpenSent(Object box);

  /// No description provided for @techHomeForceOpenConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Tủ xác nhận đã mở {box}.'**
  String techHomeForceOpenConfirmed(Object box);

  /// No description provided for @techHomeForceOpenTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mở khẩn cấp {box}'**
  String techHomeForceOpenTitle(Object box);

  /// No description provided for @techHomeForceOpenHintWithTicket.
  ///
  /// In vi, this message translates to:
  /// **'Ô được mở bằng lệnh Master và ghi vào nhật ký truy cập. Lý do, ghi chú và ảnh được lưu vào nhật ký phiếu RPT-{id}.'**
  String techHomeForceOpenHintWithTicket(Object id);

  /// No description provided for @techHomeForceOpenHint.
  ///
  /// In vi, this message translates to:
  /// **'Ô được mở bằng lệnh Master và ghi vào nhật ký truy cập kèm lý do.'**
  String get techHomeForceOpenHint;

  /// No description provided for @techHomeForceOpenReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do can thiệp (bắt buộc):'**
  String get techHomeForceOpenReasonLabel;

  /// No description provided for @techHomeEnterReason.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lý do'**
  String get techHomeEnterReason;

  /// No description provided for @techHomeNoteOptional.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú (tuỳ chọn)'**
  String get techHomeNoteOptional;

  /// No description provided for @techHomeForceOpenReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do mở khẩn cấp.'**
  String get techHomeForceOpenReasonRequired;

  /// No description provided for @techHomeConfirmOpen.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận mở'**
  String get techHomeConfirmOpen;

  /// No description provided for @techHomeSlaReasonWaitingParts.
  ///
  /// In vi, this message translates to:
  /// **'Chờ linh kiện thay thế'**
  String get techHomeSlaReasonWaitingParts;

  /// No description provided for @techHomeSlaReasonDeepCircuitCheck.
  ///
  /// In vi, this message translates to:
  /// **'Cần kiểm tra sâu mạch điện'**
  String get techHomeSlaReasonDeepCircuitCheck;

  /// No description provided for @techHomeSlaReasonHardToReach.
  ///
  /// In vi, this message translates to:
  /// **'Tủ khó tiếp cận'**
  String get techHomeSlaReasonHardToReach;

  /// No description provided for @techHomeSlaReasonBuildingOps.
  ///
  /// In vi, this message translates to:
  /// **'Phối hợp bên vận hành tòa nhà'**
  String get techHomeSlaReasonBuildingOps;

  /// No description provided for @techHomeSlaReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do gia hạn SLA.'**
  String get techHomeSlaReasonRequired;

  /// No description provided for @techHomeMaxExtensionsPerTicket.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa {count} lần mỗi phiếu'**
  String techHomeMaxExtensionsPerTicket(Object count);

  /// No description provided for @techHomeExtendSlaTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gia hạn SLA phiếu RPT-{id}'**
  String techHomeExtendSlaTitle(Object id);

  /// No description provided for @techHomeCurrentDueLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hạn hiện tại:'**
  String get techHomeCurrentDueLabel;

  /// No description provided for @techHomeNewDueLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mới (dự kiến):'**
  String get techHomeNewDueLabel;

  /// No description provided for @techHomePickExtensionHours.
  ///
  /// In vi, this message translates to:
  /// **'Chọn thời gian gia hạn:'**
  String get techHomePickExtensionHours;

  /// No description provided for @techHomePickExtensionHoursCapped.
  ///
  /// In vi, this message translates to:
  /// **'Chọn thời gian gia hạn (tối đa {hours} giờ/lần):'**
  String techHomePickExtensionHoursCapped(Object hours);

  /// No description provided for @techHomePlusHours.
  ///
  /// In vi, this message translates to:
  /// **'+{hours} giờ'**
  String techHomePlusHours(Object hours);

  /// No description provided for @techHomeExtensionReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do gia hạn (bắt buộc):'**
  String get techHomeExtensionReasonLabel;

  /// No description provided for @techHomeExtensionReasonHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lý do cần thêm thời gian xử lý...'**
  String get techHomeExtensionReasonHint;

  /// No description provided for @techHomeConfirmExtendSla.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận gia hạn SLA'**
  String get techHomeConfirmExtendSla;

  /// No description provided for @techHomeDeletePhotoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá ảnh này?'**
  String get techHomeDeletePhotoTitle;

  /// No description provided for @techHomeDeletePhotoBody.
  ///
  /// In vi, this message translates to:
  /// **'{stage} sẽ bị gỡ khỏi phiếu RPT-{id}.'**
  String techHomeDeletePhotoBody(Object stage, Object id);

  /// No description provided for @techHomePhotoDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá ảnh khỏi phiếu.'**
  String get techHomePhotoDeleted;

  /// No description provided for @techHomeTicketPhotosLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được ảnh của phiếu: {error}'**
  String techHomeTicketPhotosLoadFailed(Object error);

  /// No description provided for @techHomeYourAttachedPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh bạn đã gắn ({count}) — chạm ✕ để xoá ảnh tải nhầm'**
  String techHomeYourAttachedPhotos(Object count);

  /// No description provided for @techHomeStageOnSite.
  ///
  /// In vi, this message translates to:
  /// **'Hiện trường'**
  String get techHomeStageOnSite;

  /// No description provided for @techHomeStageRepairing.
  ///
  /// In vi, this message translates to:
  /// **'Đang sửa'**
  String get techHomeStageRepairing;

  /// No description provided for @techHomeSlaRemainingExtended.
  ///
  /// In vi, this message translates to:
  /// **'Còn {time} (+{hours}h)'**
  String techHomeSlaRemainingExtended(Object time, Object hours);

  /// No description provided for @techHomeSlaRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Còn {time}'**
  String techHomeSlaRemaining(Object time);

  /// No description provided for @techHomeSlaOverdueByExtended.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn {time} (+{hours}h)'**
  String techHomeSlaOverdueByExtended(Object time, Object hours);

  /// No description provided for @techHomeSlaOverdueBy.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn {time}'**
  String techHomeSlaOverdueBy(Object time);

  /// No description provided for @techHomeTechName.
  ///
  /// In vi, this message translates to:
  /// **'KTV {name}'**
  String techHomeTechName(Object name);

  /// No description provided for @techUiRestartUnconfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi lệnh khởi động lại nhưng máy chủ chưa trả kết quả xác nhận — kiểm tra trạng thái thiết bị sau ít phút.'**
  String get techUiRestartUnconfirmed;

  /// No description provided for @techUiRestartAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Bộ điều khiển tủ đã nhận lệnh và đang khởi động lại.'**
  String get techUiRestartAccepted;

  /// No description provided for @techUiRestartTimeout.
  ///
  /// In vi, this message translates to:
  /// **'Tủ không phản hồi lệnh khởi động lại — kiểm tra kết nối của tủ.'**
  String get techUiRestartTimeout;

  /// No description provided for @techUiRestartFailed.
  ///
  /// In vi, this message translates to:
  /// **'Khởi động lại thất bại — vui lòng thử lại.'**
  String get techUiRestartFailed;

  /// No description provided for @techUiAdminAccountTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản quản trị'**
  String get techUiAdminAccountTitle;

  /// No description provided for @techUiAdminWebOnly.
  ///
  /// In vi, this message translates to:
  /// **'Trang quản trị (dashboard, thống kê, quản lý người dùng, đơn hàng, khuyến mãi...) chỉ có trên bản web.\nVui lòng đăng nhập bằng trình duyệt để tiếp tục.'**
  String get techUiAdminWebOnly;

  /// No description provided for @techUiRoleDrone.
  ///
  /// In vi, this message translates to:
  /// **'KTV drone'**
  String get techUiRoleDrone;

  /// No description provided for @techUiRoleLocker.
  ///
  /// In vi, this message translates to:
  /// **'KTV tủ'**
  String get techUiRoleLocker;

  /// No description provided for @techUiSlaExtensionUsage.
  ///
  /// In vi, this message translates to:
  /// **'Đã gia hạn {used}/{max}'**
  String techUiSlaExtensionUsage(int used, int max);

  /// No description provided for @techUiSlaExtensionLimit.
  ///
  /// In vi, this message translates to:
  /// **'Hết lượt gia hạn ({used}/{max})'**
  String techUiSlaExtensionLimit(int used, int max);

  /// No description provided for @techUiExtendSla.
  ///
  /// In vi, this message translates to:
  /// **'Gia hạn SLA'**
  String get techUiExtendSla;

  /// No description provided for @techUiSlaSuspended.
  ///
  /// In vi, this message translates to:
  /// **'Đình chỉ'**
  String get techUiSlaSuspended;

  /// No description provided for @techUiSlaRestricted.
  ///
  /// In vi, this message translates to:
  /// **'Hạn chế nhận việc'**
  String get techUiSlaRestricted;

  /// No description provided for @techUiSlaWarning.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo'**
  String get techUiSlaWarning;

  /// No description provided for @techUiSlaNormal.
  ///
  /// In vi, this message translates to:
  /// **'Bình thường'**
  String get techUiSlaNormal;

  /// No description provided for @techUiSlaNotLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được'**
  String get techUiSlaNotLoaded;

  /// No description provided for @techUiRatingSummary.
  ///
  /// In vi, this message translates to:
  /// **'{average}/5 ({count} lượt)'**
  String techUiRatingSummary(String average, int count);

  /// No description provided for @techUiSelectIncidentBox.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn ô sự cố.'**
  String get techUiSelectIncidentBox;

  /// No description provided for @techUiSelectTargetBox.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn ô trống để chuyển hàng sang.'**
  String get techUiSelectTargetBox;

  /// No description provided for @techUiEnterHandoverCode.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã PIN 6 số hoặc mã QR của đơn để xác nhận bàn giao.'**
  String get techUiEnterHandoverCode;

  /// No description provided for @techUiPinSixDigits.
  ///
  /// In vi, this message translates to:
  /// **'Mã PIN lấy hàng gồm đúng 6 chữ số.'**
  String get techUiPinSixDigits;

  /// No description provided for @techUiEnterSealCode.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã Seal in trên túi niêm phong.'**
  String get techUiEnterSealCode;

  /// No description provided for @techUiLocationDeniedForever.
  ///
  /// In vi, this message translates to:
  /// **'Quyền vị trí bị từ chối vĩnh viễn. Vui lòng mở Cài đặt để bật vị trí.'**
  String get techUiLocationDeniedForever;

  /// No description provided for @techUiLocationAccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập vị trí'**
  String get techUiLocationAccessTitle;

  /// No description provided for @techUiForTechnicianAccounts.
  ///
  /// In vi, this message translates to:
  /// **'Dành cho tài khoản Kỹ thuật viên'**
  String get techUiForTechnicianAccounts;

  /// No description provided for @techUiLocationRationale.
  ///
  /// In vi, this message translates to:
  /// **'Để hệ thống điều phối chính xác sự cố trạm tủ và nhiệm vụ drone gần bạn nhất, ứng dụng cần truy cập vị trí thiết bị khi bạn đang trong ca làm việc.'**
  String get techUiLocationRationale;

  /// No description provided for @techUiBenefitDispatchTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều phối & Phân công theo vị trí'**
  String get techUiBenefitDispatchTitle;

  /// No description provided for @techUiBenefitDispatchBody.
  ///
  /// In vi, this message translates to:
  /// **'Tự động gán phiếu xử lý, kiểm tra định kỳ và cứu hộ drone tại các tủ quanh bạn.'**
  String get techUiBenefitDispatchBody;

  /// No description provided for @techUiBenefitAutoOffTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tự động tắt khi hết ca trực'**
  String get techUiBenefitAutoOffTitle;

  /// No description provided for @techUiBenefitAutoOffBody.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí chỉ được truy cập khi bạn bật Vào ca. Khi Hết ca, định vị tự động tắt hoàn toàn để bảo vệ quyền riêng tư.'**
  String get techUiBenefitAutoOffBody;

  /// No description provided for @techUiBenefitBatteryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tối ưu pin & dữ liệu nền'**
  String get techUiBenefitBatteryTitle;

  /// No description provided for @techUiBenefitBatteryBody.
  ///
  /// In vi, this message translates to:
  /// **'Tần suất định vị tự động tối ưu theo khoảng cách di chuyển để không hao pin điện thoại.'**
  String get techUiBenefitBatteryBody;

  /// No description provided for @techUiAllowLocation.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép truy cập vị trí'**
  String get techUiAllowLocation;

  /// No description provided for @techUiGpsServiceOff.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ định vị GPS đang tắt. Vui lòng bật GPS trên thiết bị.'**
  String get techUiGpsServiceOff;

  /// No description provided for @techUiLocationBlockedForever.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập vị trí bị chặn vĩnh viễn. Vui lòng mở Cài đặt để cấp quyền.'**
  String get techUiLocationBlockedForever;

  /// No description provided for @techUiGpsUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật vị trí GPS thành công.'**
  String get techUiGpsUpdated;

  /// No description provided for @techUiLocationUpdateFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể cập nhật vị trí: {error}'**
  String techUiLocationUpdateFailed(String error);

  /// No description provided for @techUiEndShiftQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc ca trực?'**
  String get techUiEndShiftQuestion;

  /// No description provided for @techUiEndShiftBody.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống sẽ ngừng điều phối sự cố mới và ngắt hoàn toàn quyền truy cập vị trí của bạn.'**
  String get techUiEndShiftBody;

  /// No description provided for @techUiEndShift.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc ca'**
  String get techUiEndShift;

  /// No description provided for @techUiShiftStarted.
  ///
  /// In vi, this message translates to:
  /// **'Đã vào ca làm việc và kích hoạt định vị GPS.'**
  String get techUiShiftStarted;

  /// No description provided for @techUiShiftEnded.
  ///
  /// In vi, this message translates to:
  /// **'Đã kết thúc ca và tắt định vị GPS.'**
  String get techUiShiftEnded;

  /// No description provided for @techUiShiftUpdateFailed.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi cập nhật ca trực: {error}'**
  String techUiShiftUpdateFailed(String error);

  /// No description provided for @techUiNoLocationYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có vị trí'**
  String get techUiNoLocationYet;

  /// No description provided for @techUiOnShift.
  ///
  /// In vi, this message translates to:
  /// **'Đang trong ca làm việc'**
  String get techUiOnShift;

  /// No description provided for @techUiOffShift.
  ///
  /// In vi, this message translates to:
  /// **'Ngoài ca làm việc'**
  String get techUiOffShift;

  /// No description provided for @techUiOnShiftLocationNote.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí được truy cập để điều phối công việc gần bạn nhất'**
  String get techUiOnShiftLocationNote;

  /// No description provided for @techUiOffShiftLocationNote.
  ///
  /// In vi, this message translates to:
  /// **'Định vị GPS đã ngắt kết nối hoàn toàn'**
  String get techUiOffShiftLocationNote;

  /// No description provided for @techUiDeviceGpsInfo.
  ///
  /// In vi, this message translates to:
  /// **'THÔNG TIN GPS THIẾT BỊ'**
  String get techUiDeviceGpsInfo;

  /// No description provided for @techUiViewOnMap.
  ///
  /// In vi, this message translates to:
  /// **'Xem trên bản đồ'**
  String get techUiViewOnMap;

  /// No description provided for @techUiShiftLocationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí của bạn'**
  String get techUiShiftLocationTitle;

  /// No description provided for @techUiGpsCoordinates.
  ///
  /// In vi, this message translates to:
  /// **'Tọa độ GPS'**
  String get techUiGpsCoordinates;

  /// No description provided for @techUiGpsAccuracy.
  ///
  /// In vi, this message translates to:
  /// **'Độ chính xác GPS'**
  String get techUiGpsAccuracy;

  /// No description provided for @techUiAccuracyMeters.
  ///
  /// In vi, this message translates to:
  /// **'±{meters} mét'**
  String techUiAccuracyMeters(String meters);

  /// No description provided for @techUiNotYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có'**
  String get techUiNotYet;

  /// No description provided for @techUiUpdateGps.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật GPS'**
  String get techUiUpdateGps;

  /// No description provided for @techUiNoGpsYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận tọa độ GPS. Hãy bật ca trực hoặc nhấn Cập nhật vị trí.'**
  String get techUiNoGpsYet;

  /// No description provided for @techUiGetCurrentLocation.
  ///
  /// In vi, this message translates to:
  /// **'Lấy vị trí hiện tại'**
  String get techUiGetCurrentLocation;

  /// No description provided for @techUiPrivacyCommitment.
  ///
  /// In vi, this message translates to:
  /// **'Cam kết quyền riêng tư: Hệ thống chỉ truy cập vị trí khi bạn trong ca. Khi hết ca, định vị tự động tắt hoàn toàn.'**
  String get techUiPrivacyCommitment;

  /// No description provided for @techUiLoadingShift.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải trạng thái ca trực...'**
  String get techUiLoadingShift;

  /// No description provided for @techUiOnShiftBadge.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG TRONG CA'**
  String get techUiOnShiftBadge;

  /// No description provided for @techUiOffShiftBadge.
  ///
  /// In vi, this message translates to:
  /// **'NGOÀI CA'**
  String get techUiOffShiftBadge;

  /// No description provided for @techUiGpsActive.
  ///
  /// In vi, this message translates to:
  /// **'GPS: Hoạt động{accuracy} · {time}'**
  String techUiGpsActive(String accuracy, String time);

  /// No description provided for @techUiGpsSearching.
  ///
  /// In vi, this message translates to:
  /// **'Đang dò tìm tín hiệu GPS...'**
  String get techUiGpsSearching;

  /// No description provided for @techUiGpsOffHint.
  ///
  /// In vi, this message translates to:
  /// **'GPS đã tắt · Vào ca để kích hoạt vị trí'**
  String get techUiGpsOffHint;

  /// No description provided for @techUiRefreshGps.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật lại GPS'**
  String get techUiRefreshGps;

  /// No description provided for @techUiEndShiftShort.
  ///
  /// In vi, this message translates to:
  /// **'Hết ca'**
  String get techUiEndShiftShort;

  /// No description provided for @techUiStartShift.
  ///
  /// In vi, this message translates to:
  /// **'Vào ca'**
  String get techUiStartShift;

  /// No description provided for @techUiNotApplicable.
  ///
  /// In vi, this message translates to:
  /// **'Không áp dụng'**
  String get techUiNotApplicable;

  /// No description provided for @techUiInvalidScheduleId.
  ///
  /// In vi, this message translates to:
  /// **'Mã lịch kiểm tra không hợp lệ.'**
  String get techUiInvalidScheduleId;

  /// No description provided for @techUiDroneRoutineMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'Bảo trì định kỳ Drone'**
  String get techUiDroneRoutineMaintenance;

  /// No description provided for @techUiKioskRoutineInspection.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra định kỳ Kiosk'**
  String get techUiKioskRoutineInspection;

  /// No description provided for @techUiKioskLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ Kiosk'**
  String get techUiKioskLocker;

  /// No description provided for @techUiConfirmRoutineInspection.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận kiểm tra định kỳ'**
  String get techUiConfirmRoutineInspection;

  /// No description provided for @techUiCycleDays.
  ///
  /// In vi, this message translates to:
  /// **'Chu kỳ: {days} ngày'**
  String techUiCycleDays(int days);

  /// No description provided for @techUiChecklistProgress.
  ///
  /// In vi, this message translates to:
  /// **'Hạng mục kiểm tra ({answered}/{total})'**
  String techUiChecklistProgress(int answered, int total);

  /// No description provided for @techUiNoChecklistPickOverall.
  ///
  /// In vi, this message translates to:
  /// **'Lịch này chưa có checklist — chọn kết quả chung:'**
  String get techUiNoChecklistPickOverall;

  /// No description provided for @techUiInspectionNoteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú biên bản kiểm tra (tuỳ chọn)'**
  String get techUiInspectionNoteLabel;

  /// No description provided for @techUiInspectionNoteHintDrone.
  ///
  /// In vi, this message translates to:
  /// **'Tình trạng pin, động cơ, cánh quạt, cảm biến hoặc linh kiện đã thay...'**
  String get techUiInspectionNoteHintDrone;

  /// No description provided for @techUiInspectionNoteHintKiosk.
  ///
  /// In vi, this message translates to:
  /// **'Tình trạng chung, vệ sinh ô tủ, linh kiện đã thay nếu có...'**
  String get techUiInspectionNoteHintKiosk;

  /// No description provided for @techUiFieldPhotosOptional.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh minh chứng hiện trường (tuỳ chọn):'**
  String get techUiFieldPhotosOptional;

  /// No description provided for @techUiFieldPhotosHintDrone.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh Drone, pin hoặc linh kiện vừa kiểm tra để lưu hồ sơ đối soát.'**
  String get techUiFieldPhotosHintDrone;

  /// No description provided for @techUiFieldPhotosHintKiosk.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh toàn cảnh tủ, ổ khóa hoặc linh kiện vừa kiểm tra để lưu hồ sơ đối soát.'**
  String get techUiFieldPhotosHintKiosk;

  /// No description provided for @techUiUpdating.
  ///
  /// In vi, this message translates to:
  /// **'Đang cập nhật...'**
  String get techUiUpdating;

  /// No description provided for @techUiConfirmComplete.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận hoàn thành'**
  String get techUiConfirmComplete;

  /// No description provided for @techUiFaultDescOptional.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả lỗi phát hiện (tuỳ chọn)'**
  String get techUiFaultDescOptional;

  /// No description provided for @techUiNoteOptional.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú (tuỳ chọn)'**
  String get techUiNoteOptional;

  /// No description provided for @techUiItemsRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Còn {remaining}/{total} hạng mục chưa đánh giá.'**
  String techUiItemsRemaining(int remaining, int total);

  /// No description provided for @techUiPickPassOrFail.
  ///
  /// In vi, this message translates to:
  /// **'Chọn Đạt hoặc Không đạt cho lần kiểm tra này.'**
  String get techUiPickPassOrFail;

  /// No description provided for @techUiResultFailWithTicket.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả: KHÔNG ĐẠT — hệ thống sẽ mở phiếu sự cố giao cho bạn. Hạn kiểm tra kế tiếp chỉ dời khi phiếu được hoàn tất.'**
  String get techUiResultFailWithTicket;

  /// No description provided for @techUiResultFail.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả: KHÔNG ĐẠT.'**
  String get techUiResultFail;

  /// No description provided for @techUiResultPass.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả: ĐẠT — hạn kiểm tra kế tiếp dời sang {days} ngày sau.'**
  String techUiResultPass(int days);

  /// No description provided for @techUiFaultyBoxOptional.
  ///
  /// In vi, this message translates to:
  /// **'Ô bị hỏng (tuỳ chọn)'**
  String get techUiFaultyBoxOptional;

  /// No description provided for @techUiFaultyBoxHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ô ⇒ ô chuyển Hỏng và phiếu gắn với ô đó; không chọn ⇒ phiếu cấp tủ.'**
  String get techUiFaultyBoxHint;

  /// No description provided for @techUiNoBoxLockerLevel.
  ///
  /// In vi, this message translates to:
  /// **'Không gắn ô — sự cố cấp tủ'**
  String get techUiNoBoxLockerLevel;

  /// No description provided for @techUiBoxWithStatus.
  ///
  /// In vi, this message translates to:
  /// **'Ô #{number} · {status}'**
  String techUiBoxWithStatus(String number, String status);

  /// No description provided for @techUiIncidentDescOptional.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả sự cố (tuỳ chọn)'**
  String get techUiIncidentDescOptional;

  /// No description provided for @techUiIncidentDescHint.
  ///
  /// In vi, this message translates to:
  /// **'Để trống ⇒ phiếu liệt kê các mục không đạt'**
  String get techUiIncidentDescHint;

  /// No description provided for @techUiOverdueDays.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn {days} ngày'**
  String techUiOverdueDays(int days);

  /// No description provided for @techUiDueToday.
  ///
  /// In vi, this message translates to:
  /// **'Đến hạn hôm nay'**
  String get techUiDueToday;

  /// No description provided for @techUiDueInDays.
  ///
  /// In vi, this message translates to:
  /// **'Còn {days} ngày nữa đến hạn'**
  String techUiDueInDays(int days);

  /// No description provided for @techUiPrevFailedFinishTicket.
  ///
  /// In vi, this message translates to:
  /// **'Lần trước không đạt — hoàn tất phiếu RPT-{id} trước khi kiểm tra lại.'**
  String techUiPrevFailedFinishTicket(Object id);

  /// No description provided for @techUiScheduleOtherTech.
  ///
  /// In vi, this message translates to:
  /// **'Lịch do KTV khác phụ trách.'**
  String get techUiScheduleOtherTech;

  /// No description provided for @techUiPriorityUrgent.
  ///
  /// In vi, this message translates to:
  /// **'Khẩn cấp'**
  String get techUiPriorityUrgent;

  /// No description provided for @techUiPriorityHigh.
  ///
  /// In vi, this message translates to:
  /// **'Cao'**
  String get techUiPriorityHigh;

  /// No description provided for @techUiPriorityLow.
  ///
  /// In vi, this message translates to:
  /// **'Thấp'**
  String get techUiPriorityLow;

  /// No description provided for @techUiPriorityNormalDrone.
  ///
  /// In vi, this message translates to:
  /// **'Bình thường (Drone tiêu chuẩn)'**
  String get techUiPriorityNormalDrone;

  /// No description provided for @techUiPriorityNormalStation.
  ///
  /// In vi, this message translates to:
  /// **'Bình thường (Trạm tiêu chuẩn)'**
  String get techUiPriorityNormalStation;

  /// No description provided for @techUiRoutineSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Lịch kiểm tra định kỳ'**
  String get techUiRoutineSchedule;

  /// No description provided for @techUiDroneRoutine.
  ///
  /// In vi, this message translates to:
  /// **'Định kỳ Drone'**
  String get techUiDroneRoutine;

  /// No description provided for @techUiKioskRoutine.
  ///
  /// In vi, this message translates to:
  /// **'Định kỳ Kiosk'**
  String get techUiKioskRoutine;

  /// No description provided for @techUiSchedulePlanRecord.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ chi tiết kế hoạch kiểm tra bảo trì định kỳ'**
  String get techUiSchedulePlanRecord;

  /// No description provided for @techUiDroneMaintenancePlan.
  ///
  /// In vi, this message translates to:
  /// **'Kế hoạch bảo trì định kỳ Drone'**
  String get techUiDroneMaintenancePlan;

  /// No description provided for @techUiKioskInspectionPlan.
  ///
  /// In vi, this message translates to:
  /// **'Kế hoạch kiểm tra bảo trì định kỳ Kiosk'**
  String get techUiKioskInspectionPlan;

  /// No description provided for @techUiDronePlanNote.
  ///
  /// In vi, this message translates to:
  /// **'Đây là lịch bảo trì Drone theo chu kỳ do Quản trị viên thiết lập; kết quả checklist được lưu vào hồ sơ vận hành.'**
  String get techUiDronePlanNote;

  /// No description provided for @techUiKioskPlanNote.
  ///
  /// In vi, this message translates to:
  /// **'Đây là lịch kiểm tra bảo dưỡng định kỳ tự động theo chu kỳ cho trạm Kiosk do Quản trị viên thiết lập (không phải là phiếu báo hỏng sự cố).'**
  String get techUiKioskPlanNote;

  /// No description provided for @techUiInspectionDue.
  ///
  /// In vi, this message translates to:
  /// **'Đến hạn kiểm tra'**
  String get techUiInspectionDue;

  /// No description provided for @techUiPriorityLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ưu tiên: {priority}'**
  String techUiPriorityLabel(String priority);

  /// No description provided for @techUiCycleEveryDays.
  ///
  /// In vi, this message translates to:
  /// **'Chu kỳ: Mỗi {days} ngày'**
  String techUiCycleEveryDays(String days);

  /// No description provided for @techUiShiftSlot.
  ///
  /// In vi, this message translates to:
  /// **'Ca: {slot}'**
  String techUiShiftSlot(String slot);

  /// No description provided for @techUiNoTechAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Chưa giao KTV'**
  String get techUiNoTechAssigned;

  /// No description provided for @techUiTechInChargeYou.
  ///
  /// In vi, this message translates to:
  /// **'KTV phụ trách: Bạn'**
  String get techUiTechInChargeYou;

  /// No description provided for @techUiPlacementInBuilding.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí đặt trong toà nhà: {note}'**
  String techUiPlacementInBuilding(String note);

  /// No description provided for @techUiDirectionsDroneStation.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đường tới trạm Drone'**
  String get techUiDirectionsDroneStation;

  /// No description provided for @techUiPlanAndDeadline.
  ///
  /// In vi, this message translates to:
  /// **'Kế hoạch & Thời hạn kiểm tra:'**
  String get techUiPlanAndDeadline;

  /// No description provided for @techUiDueDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hạn kiểm tra tới (Ngày hẹn):'**
  String get techUiDueDateLabel;

  /// No description provided for @techUiStartTimeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giờ hẹn bắt đầu cụ thể:'**
  String get techUiStartTimeLabel;

  /// No description provided for @techUiTimeSlotLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khung giờ / Ca kiểm tra:'**
  String get techUiTimeSlotLabel;

  /// No description provided for @techUiFlexibleSlot.
  ///
  /// In vi, this message translates to:
  /// **'Khung giờ linh hoạt'**
  String get techUiFlexibleSlot;

  /// No description provided for @techUiRepeatCycleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chu kỳ lặp lại:'**
  String get techUiRepeatCycleLabel;

  /// No description provided for @techUiEveryDaysOnce.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi {days} ngày thực hiện 1 lần'**
  String techUiEveryDaysOnce(String days);

  /// No description provided for @techUiPriorityLevelLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mức độ ưu tiên:'**
  String get techUiPriorityLevelLabel;

  /// No description provided for @techUiTechnicianLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên phụ trách:'**
  String get techUiTechnicianLabel;

  /// No description provided for @techUiUnassignedWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Chưa phân công (Chờ nhận)'**
  String get techUiUnassignedWaiting;

  /// No description provided for @techUiYouAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Bạn (Được giao cho tôi)'**
  String get techUiYouAssigned;

  /// No description provided for @techUiLastInspectionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lần kiểm tra trước:'**
  String get techUiLastInspectionLabel;

  /// No description provided for @techUiNoInspectionHistory.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch sử kiểm tra'**
  String get techUiNoInspectionHistory;

  /// No description provided for @techUiChecklistCriteria.
  ///
  /// In vi, this message translates to:
  /// **'Bộ tiêu chí kiểm định ({count} mục KTV cần thực hiện):'**
  String techUiChecklistCriteria(int count);

  /// No description provided for @techUiDroneFullCheck.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra toàn diện tình trạng vận hành của Drone.'**
  String get techUiDroneFullCheck;

  /// No description provided for @techUiKioskFullCheck.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra toàn diện hoạt động của trạm tủ Kiosk.'**
  String get techUiKioskFullCheck;

  /// No description provided for @techUiSopGuide.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn nghiệp vụ (Ghi chú SOP từ Quản trị viên):'**
  String get techUiSopGuide;

  /// No description provided for @techUiPrevResultLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả kiểm tra lần trước:'**
  String get techUiPrevResultLabel;

  /// No description provided for @techUiInspectionLogsFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được nhật ký kiểm tra: {error}'**
  String techUiInspectionLogsFailed(String error);

  /// No description provided for @techUiCheckedNoOverall.
  ///
  /// In vi, this message translates to:
  /// **'Đã kiểm tra — không có kết quả chung trong nhật ký'**
  String get techUiCheckedNoOverall;

  /// No description provided for @techUiPassedAllCriteria.
  ///
  /// In vi, this message translates to:
  /// **'ĐẠT — Toàn bộ tiêu chí đạt yêu cầu'**
  String get techUiPassedAllCriteria;

  /// No description provided for @techUiFailedHasIssues.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG ĐẠT — Có hạng mục bị lỗi cần xử lý'**
  String get techUiFailedHasIssues;

  /// No description provided for @techUiLogTime.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian: {time}'**
  String techUiLogTime(String time);

  /// No description provided for @techUiLogTimeWithTech.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian: {time} · KTV: {name}'**
  String techUiLogTimeWithTech(String time, String name);

  /// No description provided for @techUiItemDetails.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết đánh giá từng hạng mục ({count} mục):'**
  String techUiItemDetails(int count);

  /// No description provided for @techUiTechNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú KTV: {note}'**
  String techUiTechNote(String note);

  /// No description provided for @techUiNoItemResultsInLog.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký lần trước không lưu kết quả từng hạng mục — chỉ có kết quả chung ở trên.'**
  String get techUiNoItemResultsInLog;

  /// No description provided for @techUiTechNoteQuoted.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú KTV: \"{note}\"'**
  String techUiTechNoteQuoted(String note);

  /// No description provided for @techUiFieldPhotosCount.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hiện trường KTV đã chụp ({count} ảnh):'**
  String techUiFieldPhotosCount(int count);

  /// No description provided for @techUiPrevInspectionPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh kiểm tra định kỳ lần trước'**
  String get techUiPrevInspectionPhotos;

  /// No description provided for @techUiRelatedTicket.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu sự cố kỹ thuật liên quan: RPT-{id}'**
  String techUiRelatedTicket(Object id);

  /// No description provided for @techUiFailedTicketOpenedNote.
  ///
  /// In vi, this message translates to:
  /// **'Do lần kiểm tra trước không đạt, hệ thống đã mở phiếu sự cố kỹ thuật. Bạn cần xử lý và nghiệm thu hoàn tất phiếu này để lịch định kỳ mở lại cho lần kiểm tra tiếp theo.'**
  String get techUiFailedTicketOpenedNote;

  /// No description provided for @techUiOpenTicketToHandle.
  ///
  /// In vi, this message translates to:
  /// **'Mở phiếu sự cố RPT-{id} để xử lý'**
  String techUiOpenTicketToHandle(Object id);

  /// No description provided for @techUiNoPrevInspection.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu kiểm tra lần trước (Lịch kiểm tra mới được thiết lập).'**
  String get techUiNoPrevInspection;

  /// No description provided for @techUiHandleTicket.
  ///
  /// In vi, this message translates to:
  /// **'Xử lý phiếu sự cố RPT-{id}'**
  String techUiHandleTicket(Object id);

  /// No description provided for @techUiScheduleOtherTechShort.
  ///
  /// In vi, this message translates to:
  /// **'Lịch do KTV khác phụ trách'**
  String get techUiScheduleOtherTechShort;

  /// No description provided for @techUiStartInspectionDue.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu kiểm tra ngay (Đến hạn)'**
  String get techUiStartInspectionDue;

  /// No description provided for @techUiInspectNow.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra ngay'**
  String get techUiInspectNow;

  /// No description provided for @techUiIncidentReport.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo sự cố'**
  String get techUiIncidentReport;

  /// No description provided for @techUiSavingChanges.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu thay đổi...'**
  String get techUiSavingChanges;

  /// No description provided for @techUiProfileUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật thông tin hồ sơ thành công!'**
  String get techUiProfileUpdated;

  /// No description provided for @techUiAvatar.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh đại diện'**
  String get techUiAvatar;

  /// No description provided for @techUiTakeNewPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh mới'**
  String get techUiTakeNewPhoto;

  /// No description provided for @techUiChooseFromGallery.
  ///
  /// In vi, this message translates to:
  /// **'Chọn từ bộ sưu tập'**
  String get techUiChooseFromGallery;

  /// No description provided for @techUiDeleteAvatar.
  ///
  /// In vi, this message translates to:
  /// **'Xóa ảnh đại diện'**
  String get techUiDeleteAvatar;

  /// No description provided for @techUiUploadingAvatar.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải lên ảnh đại diện...'**
  String get techUiUploadingAvatar;

  /// No description provided for @techUiAccountIdUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Không xác định được ID tài khoản'**
  String get techUiAccountIdUnknown;

  /// No description provided for @techUiPhotoUploadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Tải ảnh thất bại: {error}'**
  String techUiPhotoUploadFailed(String error);

  /// No description provided for @techUiAvatarUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật ảnh đại diện thành công'**
  String get techUiAvatarUpdated;

  /// No description provided for @techUiPhotoUploadError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi tải ảnh: {error}'**
  String techUiPhotoUploadError(String error);

  /// No description provided for @techUiDeleteAvatarQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Xóa ảnh đại diện?'**
  String get techUiDeleteAvatarQuestion;

  /// No description provided for @techUiDeleteAvatarBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc chắn muốn gỡ ảnh đại diện hiện tại?'**
  String get techUiDeleteAvatarBody;

  /// No description provided for @techUiDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get techUiDelete;

  /// No description provided for @techUiDeletingPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Đang xóa ảnh...'**
  String get techUiDeletingPhoto;

  /// No description provided for @techUiPhotoDeleteFailed.
  ///
  /// In vi, this message translates to:
  /// **'Xóa ảnh thất bại: {error}'**
  String techUiPhotoDeleteFailed(String error);

  /// No description provided for @techUiAvatarDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa ảnh đại diện'**
  String get techUiAvatarDeleted;

  /// No description provided for @techUiPhotoDeleteError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi xóa ảnh: {error}'**
  String techUiPhotoDeleteError(String error);

  /// No description provided for @techUiLogoutShift.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất ca trực'**
  String get techUiLogoutShift;

  /// No description provided for @techUiLogoutConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc chắn muốn kết thúc ca trực và đăng xuất khỏi tài khoản {role} không?'**
  String techUiLogoutConfirm(String role);

  /// No description provided for @techUiLockerTechnician.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên tủ'**
  String get techUiLockerTechnician;

  /// No description provided for @techUiSaving.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu...'**
  String get techUiSaving;

  /// No description provided for @techUiSaveProfileChanges.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi thông tin'**
  String get techUiSaveProfileChanges;

  /// No description provided for @techUiLogoutAccount.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất tài khoản'**
  String get techUiLogoutAccount;

  /// No description provided for @techUiTechnicianProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ kỹ thuật viên'**
  String get techUiTechnicianProfile;

  /// No description provided for @techUiRoleBadgeDrone.
  ///
  /// In vi, this message translates to:
  /// **'DRONE · Kỹ thuật viên drone'**
  String get techUiRoleBadgeDrone;

  /// No description provided for @techUiRoleBadgeLocker.
  ///
  /// In vi, this message translates to:
  /// **'KIOSK · Kỹ thuật viên tủ'**
  String get techUiRoleBadgeLocker;

  /// No description provided for @techUiStatsLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được đầy đủ chỉ số: {error}'**
  String techUiStatsLoadFailed(String error);

  /// No description provided for @techUiShiftMetrics.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ số vận hành ca trực'**
  String get techUiShiftMetrics;

  /// No description provided for @techUiMetricReceived.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu đã nhận'**
  String get techUiMetricReceived;

  /// No description provided for @techUiMetricInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang làm'**
  String get techUiMetricInProgress;

  /// No description provided for @techUiQualityRating.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá chất lượng: '**
  String get techUiQualityRating;

  /// No description provided for @techUiNoRatingYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đánh giá'**
  String get techUiNoRatingYet;

  /// No description provided for @techUiEditPersonalInfo.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa thông tin cá nhân'**
  String get techUiEditPersonalInfo;

  /// No description provided for @techUiFullNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên kỹ thuật viên *'**
  String get techUiFullNameLabel;

  /// No description provided for @techUiFullNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập họ và tên đầy đủ'**
  String get techUiFullNameHint;

  /// No description provided for @techUiFullNameMin.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên phải có ít nhất 2 ký tự'**
  String get techUiFullNameMin;

  /// No description provided for @techUiContactPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại liên hệ'**
  String get techUiContactPhone;

  /// No description provided for @techUiPhoneHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: 0912345678'**
  String get techUiPhoneHint;

  /// No description provided for @techUiPhoneMin.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại phải có ít nhất 9 chữ số'**
  String get techUiPhoneMin;

  /// No description provided for @techUiAccountEmailFixed.
  ///
  /// In vi, this message translates to:
  /// **'Email tài khoản (Cố định)'**
  String get techUiAccountEmailFixed;

  /// No description provided for @techUiIdentity.
  ///
  /// In vi, this message translates to:
  /// **'Định danh'**
  String get techUiIdentity;

  /// No description provided for @techUiRoleDroneLong.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên drone (đội bay)'**
  String get techUiRoleDroneLong;

  /// No description provided for @techUiRoleLockerLong.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên tủ (ô tủ & phần cứng)'**
  String get techUiRoleLockerLong;

  /// No description provided for @techUiRoleDroneDesc.
  ///
  /// In vi, this message translates to:
  /// **'Điều phối, bảo trì drone và xử lý phiếu sự cố drone.'**
  String get techUiRoleDroneDesc;

  /// No description provided for @techUiRoleLockerDesc.
  ///
  /// In vi, this message translates to:
  /// **'Bảo trì ô tủ, thiết bị IoT và xử lý phiếu sự cố tại tủ.'**
  String get techUiRoleLockerDesc;

  /// No description provided for @techRecLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được nhiệm vụ thu hồi: {error}'**
  String techRecLoadError(Object error);

  /// No description provided for @techRecEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có nhiệm vụ thu hồi kiện'**
  String get techRecEmptyTitle;

  /// No description provided for @techRecEmptyHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ được phân công sẽ xuất hiện tại đây.'**
  String get techRecEmptyHint;

  /// No description provided for @techRecBanner.
  ///
  /// In vi, this message translates to:
  /// **'Thu hồi kiện theo vị trí rơi đã xác minh. Phải chụp ảnh thật, ghi GPS và tình trạng kiện trước khi gửi Admin duyệt.'**
  String get techRecBanner;

  /// No description provided for @techRecUrgentTag.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ tìm kiếm khẩn cấp · Drone rơi'**
  String get techRecUrgentTag;

  /// No description provided for @techRecStallTag.
  ///
  /// In vi, this message translates to:
  /// **'Drone dừng bất thường · cần tới hiện trường'**
  String get techRecStallTag;

  /// No description provided for @techRecStallOfferedTag.
  ///
  /// In vi, this message translates to:
  /// **'Drone dừng bất thường gần bạn · bấm để nhận việc'**
  String get techRecStallOfferedTag;

  /// No description provided for @techRecIncidentHash.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố #{id}'**
  String techRecIncidentHash(Object id);

  /// No description provided for @techRecNoGps.
  ///
  /// In vi, this message translates to:
  /// **'Không có GPS · kiểm tra bằng chứng trước khi đi'**
  String get techRecNoGps;

  /// No description provided for @techRecSituation.
  ///
  /// In vi, this message translates to:
  /// **'Tình huống'**
  String get techRecSituation;

  /// No description provided for @techRecDataAccuracy.
  ///
  /// In vi, this message translates to:
  /// **'Độ chính xác dữ liệu'**
  String get techRecDataAccuracy;

  /// No description provided for @techRecAccuracyLine.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn vị trí: {source} · sai số {accuracy} · telemetry {telemetry}'**
  String techRecAccuracyLine(Object source, Object accuracy, Object telemetry);

  /// No description provided for @techRecUnknown.
  ///
  /// In vi, this message translates to:
  /// **'không rõ'**
  String get techRecUnknown;

  /// No description provided for @techRecTelemetryStale.
  ///
  /// In vi, this message translates to:
  /// **'đã cũ'**
  String get techRecTelemetryStale;

  /// No description provided for @techRecTelemetryLive.
  ///
  /// In vi, this message translates to:
  /// **'trực tuyến'**
  String get techRecTelemetryLive;

  /// No description provided for @techRecGpsSourceDrone.
  ///
  /// In vi, this message translates to:
  /// **'GPS drone'**
  String get techRecGpsSourceDrone;

  /// No description provided for @techRecGpsSourceLast.
  ///
  /// In vi, this message translates to:
  /// **'vị trí cuối cùng drone gửi'**
  String get techRecGpsSourceLast;

  /// No description provided for @techRecGpsSourceFlightPath.
  ///
  /// In vi, this message translates to:
  /// **'ước theo tuyến bay'**
  String get techRecGpsSourceFlightPath;

  /// No description provided for @techRecGpsSourceNone.
  ///
  /// In vi, this message translates to:
  /// **'chưa có'**
  String get techRecGpsSourceNone;

  /// No description provided for @techRecDirectionsToDrop.
  ///
  /// In vi, this message translates to:
  /// **'Mở chỉ đường tới vị trí rơi'**
  String get techRecDirectionsToDrop;

  /// No description provided for @techRecDirectionsToStall.
  ///
  /// In vi, this message translates to:
  /// **'Mở chỉ đường tới chỗ drone dừng'**
  String get techRecDirectionsToStall;

  /// No description provided for @techRecEvidence.
  ///
  /// In vi, this message translates to:
  /// **'Bằng chứng hiện có'**
  String get techRecEvidence;

  /// No description provided for @techRecImageLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi tải ảnh'**
  String get techRecImageLoadError;

  /// No description provided for @techRecAccept.
  ///
  /// In vi, this message translates to:
  /// **'Nhận nhiệm vụ'**
  String get techRecAccept;

  /// No description provided for @techRecClaim.
  ///
  /// In vi, this message translates to:
  /// **'Nhận việc'**
  String get techRecClaim;

  /// No description provided for @techRecOfferDistance.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cách drone khoảng {distance}'**
  String techRecOfferDistance(Object distance);

  /// No description provided for @techRecOfferHint.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống đã báo mọi KTV đang trực trong bán kính {radius}. Ai bấm Nhận việc trước thì được giao.'**
  String techRecOfferHint(Object radius);

  /// No description provided for @techRecStartSearch.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu tìm kiếm'**
  String get techRecStartSearch;

  /// No description provided for @techRecRecordResult.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận kết quả tìm kiếm'**
  String get techRecRecordResult;

  /// No description provided for @techRecConfirmHubHandover.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận bàn giao kiện về Kho lưu trữ'**
  String get techRecConfirmHubHandover;

  /// No description provided for @techRecConfirmStationHandover.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã giao kiện tại Kiosk {station}'**
  String techRecConfirmStationHandover(Object station);

  /// No description provided for @techRecSubmittedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả đã gửi'**
  String get techRecSubmittedTitle;

  /// No description provided for @techRecSubmittedBody.
  ///
  /// In vi, this message translates to:
  /// **'Admin sẽ xác minh bằng chứng và quyết định bước tiếp theo.'**
  String get techRecSubmittedBody;

  /// No description provided for @techRecClosedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất thu hồi'**
  String get techRecClosedTitle;

  /// No description provided for @techRecClosedHubBody.
  ///
  /// In vi, this message translates to:
  /// **'Admin đã xác minh và kiện đã về Kho lưu trữ. Bạn không cần làm gì thêm.'**
  String get techRecClosedHubBody;

  /// No description provided for @techRecClosedStationBody.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đã giao tại Kiosk {station}. Bạn không cần làm gì thêm.'**
  String techRecClosedStationBody(Object station);

  /// No description provided for @techRecBoxAndPin.
  ///
  /// In vi, this message translates to:
  /// **'Ô giữ kiện: #{box} · PIN mở tủ: {pin}'**
  String techRecBoxAndPin(Object box, Object pin);

  /// No description provided for @techRecOpenBox.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô tủ #{box}'**
  String techRecOpenBox(Object box);

  /// No description provided for @techRecBoxOpened.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở ô tủ để bỏ kiện sự cố.'**
  String get techRecBoxOpened;

  /// No description provided for @techRecNoGpsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không lấy được vị trí GPS'**
  String get techRecNoGpsTitle;

  /// No description provided for @techRecNoGpsBody.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả thu hồi cần toạ độ nơi chụp để Admin đối chiếu. Hãy bật định vị và cấp quyền vị trí rồi thử lại. Chỉ gửi không kèm GPS khi thật sự không thể định vị — Admin sẽ thấy bằng chứng thiếu toạ độ.'**
  String get techRecNoGpsBody;

  /// No description provided for @techRecRetryLater.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại sau'**
  String get techRecRetryLater;

  /// No description provided for @techRecSendWithoutGps.
  ///
  /// In vi, this message translates to:
  /// **'Vẫn gửi không kèm GPS'**
  String get techRecSendWithoutGps;

  /// No description provided for @techRecStationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiosk {station}'**
  String techRecStationTitle(Object station);

  /// No description provided for @techRecHandoverHubTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao kiện về Kho lưu trữ?'**
  String get techRecHandoverHubTitle;

  /// No description provided for @techRecHandoverStationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao kiện tại Kiosk {station}?'**
  String techRecHandoverStationTitle(Object station);

  /// No description provided for @techRecHandoverHubBody.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xác nhận khi kiện đã nằm ở Kho lưu trữ và đã có người nhận bàn giao. Sau bước này kiện thuộc trách nhiệm của Kho.'**
  String get techRecHandoverHubBody;

  /// No description provided for @techRecHandoverStationBody.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xác nhận khi kiện đã nằm ở Kiosk {station} (trong ô giữ hoặc bàn giao nhân viên trạm). Sau bước này kiện chờ xử lý / bay giao lại.'**
  String techRecHandoverStationBody(Object station);

  /// No description provided for @techRecHandedOver.
  ///
  /// In vi, this message translates to:
  /// **'Đã bàn giao'**
  String get techRecHandedOver;

  /// No description provided for @techRecHubHandoverDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận kiện về Kho lưu trữ.'**
  String get techRecHubHandoverDone;

  /// No description provided for @techRecStationHandoverDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận giao kiện tại Kiosk {station}.'**
  String techRecStationHandoverDone(Object station);

  /// No description provided for @techRecTagIntact.
  ///
  /// In vi, this message translates to:
  /// **'Kiện còn nguyên vẹn, niêm phong tốt'**
  String get techRecTagIntact;

  /// No description provided for @techRecTagPackagingDamaged.
  ///
  /// In vi, this message translates to:
  /// **'Bao bì rách/móp nhẹ do va đập'**
  String get techRecTagPackagingDamaged;

  /// No description provided for @techRecTagDroneStuck.
  ///
  /// In vi, this message translates to:
  /// **'Drone gãy cánh, kẹt cành cây'**
  String get techRecTagDroneStuck;

  /// No description provided for @techRecTagNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Đã tìm khắp khu vực không thấy kiện'**
  String get techRecTagNotFound;

  /// No description provided for @techRecTagUnsafe.
  ///
  /// In vi, this message translates to:
  /// **'Khu vực không an toàn, không tiếp cận được'**
  String get techRecTagUnsafe;

  /// No description provided for @techRecSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo hiện trường & Kết quả thu hồi'**
  String get techRecSheetTitle;

  /// No description provided for @techRecSheetHint.
  ///
  /// In vi, this message translates to:
  /// **'KTV kiosk phải bấm xác nhận tọa độ thực tế tại điểm tìm kiếm, nhập ghi chú tình trạng và chụp ảnh bằng chứng.'**
  String get techRecSheetHint;

  /// No description provided for @techRecGpsConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận tọa độ hiện trường'**
  String get techRecGpsConfirmed;

  /// No description provided for @techRecConfirmGpsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận tọa độ GPS tại hiện trường'**
  String get techRecConfirmGpsTitle;

  /// No description provided for @techRecConfirmGpsHint.
  ///
  /// In vi, this message translates to:
  /// **'Bấm nút bên dưới để lấy toạ độ GPS chính xác nơi bạn đang đứng đối chiếu với điểm drone rơi.'**
  String get techRecConfirmGpsHint;

  /// No description provided for @techRecGpsUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Không lấy được toạ độ GPS. Vui lòng bật định vị và cấp quyền vị trí.'**
  String get techRecGpsUnavailable;

  /// No description provided for @techRecReadingGps.
  ///
  /// In vi, this message translates to:
  /// **'Đang đọc tín hiệu GPS...'**
  String get techRecReadingGps;

  /// No description provided for @techRecConfirmGpsButton.
  ///
  /// In vi, this message translates to:
  /// **'Bấm xác nhận tọa độ hiện trường'**
  String get techRecConfirmGpsButton;

  /// No description provided for @techRecCoordinates.
  ///
  /// In vi, this message translates to:
  /// **'Tọa độ: {lat}, {lng} (Sai số: ±{accuracy} m)'**
  String techRecCoordinates(Object lat, Object lng, Object accuracy);

  /// No description provided for @techRecWithinRange.
  ///
  /// In vi, this message translates to:
  /// **'✓ Trong phạm vi hiện trường (~{meters} m từ điểm rơi)'**
  String techRecWithinRange(Object meters);

  /// No description provided for @techRecOutOfRange.
  ///
  /// In vi, this message translates to:
  /// **'⚠️ Cách điểm rơi ~{meters} m (Tiến lại gần hơn nếu có thể)'**
  String techRecOutOfRange(Object meters);

  /// No description provided for @techRecRefreshGps.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật lại GPS'**
  String get techRecRefreshGps;

  /// No description provided for @techRecSearchResult.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả tìm kiếm'**
  String get techRecSearchResult;

  /// No description provided for @techRecOutcomeFound.
  ///
  /// In vi, this message translates to:
  /// **'Đã tìm thấy kiện hàng'**
  String get techRecOutcomeFound;

  /// No description provided for @techRecOutcomeNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy kiện hàng'**
  String get techRecOutcomeNotFound;

  /// No description provided for @techRecOutcomeUnsafe.
  ///
  /// In vi, this message translates to:
  /// **'Khu vực không an toàn để tìm'**
  String get techRecOutcomeUnsafe;

  /// No description provided for @techRecCondIntact.
  ///
  /// In vi, this message translates to:
  /// **'Nguyên vẹn'**
  String get techRecCondIntact;

  /// No description provided for @techRecCondMinor.
  ///
  /// In vi, this message translates to:
  /// **'Hư hại nhẹ'**
  String get techRecCondMinor;

  /// No description provided for @techRecCondMajor.
  ///
  /// In vi, this message translates to:
  /// **'Hư hại nặng'**
  String get techRecCondMajor;

  /// No description provided for @techRecCondUnusable.
  ///
  /// In vi, this message translates to:
  /// **'Không thể sử dụng'**
  String get techRecCondUnusable;

  /// No description provided for @techRecNoteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú hiện trường (Bắt buộc nhập mô tả)'**
  String get techRecNoteLabel;

  /// No description provided for @techRecNoteHint.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả vị trí phát hiện, hiện trạng drone, tình trạng kiện, nơi lưu trữ tạm...'**
  String get techRecNoteHint;

  /// No description provided for @techRecPhotoHelper.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc ít nhất 1 ảnh chụp trực tiếp tại hiện trường (kèm toạ độ).'**
  String get techRecPhotoHelper;

  /// No description provided for @techRecPhotoRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chụp ít nhất 1 ảnh hiện trường.'**
  String get techRecPhotoRequired;

  /// No description provided for @techRecNoteRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập ghi chú hiện trường.'**
  String get techRecNoteRequired;

  /// No description provided for @techRecSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi Admin xác minh'**
  String get techRecSubmit;

  /// No description provided for @techRecBringToStation.
  ///
  /// In vi, this message translates to:
  /// **'Mang kiện tới trạm {name}'**
  String techRecBringToStation(Object name);

  /// No description provided for @techRecDistanceFromFound.
  ///
  /// In vi, this message translates to:
  /// **'Cách nơi tìm thấy ~{km} km'**
  String techRecDistanceFromFound(Object km);

  /// No description provided for @techRecStationNoDrone.
  ///
  /// In vi, this message translates to:
  /// **'Trạm đang hết drone — kiện chờ drone tại trạm'**
  String get techRecStationNoDrone;

  /// No description provided for @techRecStationHasDrone.
  ///
  /// In vi, this message translates to:
  /// **'Trạm còn drone sẵn sàng giao lại'**
  String get techRecStationHasDrone;

  /// No description provided for @techRecDirectionsToStation.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đường tới trạm'**
  String get techRecDirectionsToStation;

  /// No description provided for @techRecErrHandoverFailed.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao trực tiếp thất bại — kiểm tra lại mã PIN 6 số hoặc mã QR của đơn rồi thử lại.'**
  String get techRecErrHandoverFailed;

  /// No description provided for @techRecErrInvalidOtp.
  ///
  /// In vi, this message translates to:
  /// **'Mã PIN/QR của đơn không đúng.'**
  String get techRecErrInvalidOtp;

  /// No description provided for @techRecErrRelocateFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không chuyển được đơn sang ô mới. Hàng vẫn ở ô cũ — thử lại hoặc chọn phương án khác.'**
  String get techRecErrRelocateFailed;

  /// No description provided for @techRecErrSlaNotAssignee.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ KTV đang được giao phiếu mới gia hạn được SLA.'**
  String get techRecErrSlaNotAssignee;

  /// No description provided for @techRecErrSlaLimitReached.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu đã hết lượt tự gia hạn SLA — liên hệ admin nếu cần thêm thời gian.'**
  String get techRecErrSlaLimitReached;

  /// No description provided for @techRecErrSlaHoursExceeded.
  ///
  /// In vi, this message translates to:
  /// **'Số giờ gia hạn vượt mức cho phép mỗi lần.'**
  String get techRecErrSlaHoursExceeded;

  /// No description provided for @techRecErrSlaReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần nêu lý do gia hạn SLA.'**
  String get techRecErrSlaReasonRequired;

  /// No description provided for @techRecErrInvalidExtensionHours.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian gia hạn phải từ 1 giờ trở lên.'**
  String get techRecErrInvalidExtensionHours;

  /// No description provided for @techRecErrSlaRestricted.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang có quá nhiều phiếu trễ hạn SLA nên tạm thời không nhận được việc mới.'**
  String get techRecErrSlaRestricted;

  /// No description provided for @techRecErrReleaseReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần nêu lý do trả phiếu về hàng chờ.'**
  String get techRecErrReleaseReasonRequired;

  /// No description provided for @techRecErrReportNotClaimed.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu đang ở hàng chờ, chưa có KTV nhận.'**
  String get techRecErrReportNotClaimed;

  /// No description provided for @techRecErrReportResolved.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu đã được hoàn tất.'**
  String get techRecErrReportResolved;

  /// No description provided for @techRecErrReportOpen.
  ///
  /// In vi, this message translates to:
  /// **'Ô/bãi đáp đang có phiếu sự cố mở — hoàn tất phiếu đó trước.'**
  String get techRecErrReportOpen;

  /// No description provided for @techRecErrTargetBoxRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần chọn ô trống đích để điều chuyển hàng.'**
  String get techRecErrTargetBoxRequired;

  /// No description provided for @techRecErrTargetBoxUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Ô đích không còn trống — tải lại sơ đồ và chọn ô khác.'**
  String get techRecErrTargetBoxUnavailable;

  /// No description provided for @techRecErrBoxNotFault.
  ///
  /// In vi, this message translates to:
  /// **'Ô không còn ở trạng thái lỗi.'**
  String get techRecErrBoxNotFault;

  /// No description provided for @techRecErrHandoverOtpRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần mã PIN 6 số hoặc mã QR của đơn để bàn giao.'**
  String get techRecErrHandoverOtpRequired;

  /// No description provided for @techRecErrHandoverOtpUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Đơn chưa có mã lấy hàng nên chưa bàn giao trực tiếp được.'**
  String get techRecErrHandoverOtpUnavailable;

  /// No description provided for @techRecErrSealRequired.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã Seal in trên túi niêm phong.'**
  String get techRecErrSealRequired;

  /// No description provided for @techRecErrIncidentActionInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Phương án xử lý không hợp lệ.'**
  String get techRecErrIncidentActionInvalid;

  /// No description provided for @techRecErrIncidentBoxNotInLocker.
  ///
  /// In vi, this message translates to:
  /// **'Ô đã chọn không thuộc tủ của phiếu.'**
  String get techRecErrIncidentBoxNotInLocker;

  /// No description provided for @techRecErrForceOpenReportRequired.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh khi mở khẩn cấp chỉ lưu được khi mở từ một phiếu sự cố.'**
  String get techRecErrForceOpenReportRequired;

  /// No description provided for @techRecErrForceOpenReportMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu sự cố không thuộc tủ của ô này.'**
  String get techRecErrForceOpenReportMismatch;

  /// No description provided for @techRecErrDroneReportRequired.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu này không phải phiếu drone.'**
  String get techRecErrDroneReportRequired;

  /// No description provided for @techRecErrDeviceNotPaired.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị chưa được gắn với tủ nào.'**
  String get techRecErrDeviceNotPaired;

  /// No description provided for @techRecErrDeviceNotInScope.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị không thuộc tủ bạn phụ trách.'**
  String get techRecErrDeviceNotInScope;

  /// No description provided for @techRecErrDeviceOnlineNotAllowed.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái trực tuyến do máy chủ tự tính, không đặt tay được.'**
  String get techRecErrDeviceOnlineNotAllowed;

  /// No description provided for @dtLoadDronesFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được đội drone: {error}'**
  String dtLoadDronesFailed(Object error);

  /// No description provided for @dtLoadDeliveriesFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được hàng đợi đơn drone: {error}'**
  String dtLoadDeliveriesFailed(Object error);

  /// No description provided for @dtLoadSchedulesFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được lịch bảo trì Drone: {error}'**
  String dtLoadSchedulesFailed(Object error);

  /// No description provided for @dtLoadIncidentsFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được sự cố rơi kiện: {error}'**
  String dtLoadIncidentsFailed(Object error);

  /// No description provided for @dtPerformanceUnsupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa có thống kê hiệu suất cho KTV drone.'**
  String get dtPerformanceUnsupported;

  /// No description provided for @dtSharedQueueFailedShowingMine.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được hàng đợi sự cố chung — đang hiện phiếu giao cho bạn.'**
  String get dtSharedQueueFailedShowingMine;

  /// No description provided for @dtLoadReportsFailedPull.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được phiếu sự cố Drone. Kéo xuống để thử lại.'**
  String get dtLoadReportsFailedPull;

  /// No description provided for @dtScheduleNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy lịch bảo trì #{id} trong danh sách lịch Drone.'**
  String dtScheduleNotFound(Object id);

  /// No description provided for @dtLogoutShiftTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất ca trực'**
  String get dtLogoutShiftTitle;

  /// No description provided for @dtLogoutShiftConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc chắn muốn kết thúc ca trực và đăng xuất khỏi tài khoản KTV Drone không?'**
  String get dtLogoutShiftConfirm;

  /// No description provided for @dtGreetingMorning.
  ///
  /// In vi, this message translates to:
  /// **'☀️ Chào buổi sáng'**
  String get dtGreetingMorning;

  /// No description provided for @dtGreetingNoon.
  ///
  /// In vi, this message translates to:
  /// **'🌤️ Chào buổi trưa'**
  String get dtGreetingNoon;

  /// No description provided for @dtGreetingAfternoon.
  ///
  /// In vi, this message translates to:
  /// **'🌅 Chào buổi chiều'**
  String get dtGreetingAfternoon;

  /// No description provided for @dtGreetingEvening.
  ///
  /// In vi, this message translates to:
  /// **'🌙 Chào buổi tối'**
  String get dtGreetingEvening;

  /// No description provided for @dtDefaultName.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên drone'**
  String get dtDefaultName;

  /// No description provided for @dtRoleFlightTeam.
  ///
  /// In vi, this message translates to:
  /// **'KTV Drone (Đội bay)'**
  String get dtRoleFlightTeam;

  /// No description provided for @dtStatReceived.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu đã nhận'**
  String get dtStatReceived;

  /// No description provided for @dtStatInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý'**
  String get dtStatInProgress;

  /// No description provided for @dtStatDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất'**
  String get dtStatDone;

  /// No description provided for @dtStatOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Trễ SLA'**
  String get dtStatOverdue;

  /// No description provided for @dtQualityRatingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá chất lượng: '**
  String get dtQualityRatingLabel;

  /// No description provided for @dtSlaPolicyLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quy chế SLA: '**
  String get dtSlaPolicyLabel;

  /// No description provided for @dtNoData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu'**
  String get dtNoData;

  /// No description provided for @dtTechPhoneLabel.
  ///
  /// In vi, this message translates to:
  /// **'SĐT kỹ thuật: '**
  String get dtTechPhoneLabel;

  /// No description provided for @dtViewEditProfile.
  ///
  /// In vi, this message translates to:
  /// **'Xem & Chỉnh sửa hồ sơ'**
  String get dtViewEditProfile;

  /// No description provided for @dtRatingLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được đánh giá'**
  String get dtRatingLoadFailed;

  /// No description provided for @dtNoRatingYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đánh giá'**
  String get dtNoRatingYet;

  /// No description provided for @dtRatingValue.
  ///
  /// In vi, this message translates to:
  /// **'{value}/5 ({count} lượt)'**
  String dtRatingValue(Object value, int count);

  /// No description provided for @dtSlaNormal.
  ///
  /// In vi, this message translates to:
  /// **'Bình thường'**
  String get dtSlaNormal;

  /// No description provided for @dtSlaWarning.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo SLA'**
  String get dtSlaWarning;

  /// No description provided for @dtSlaRestricted.
  ///
  /// In vi, this message translates to:
  /// **'Hạn chế nhận việc'**
  String get dtSlaRestricted;

  /// No description provided for @dtSlaSuspended.
  ///
  /// In vi, this message translates to:
  /// **'Đình chỉ'**
  String get dtSlaSuspended;

  /// No description provided for @dtHeaderSla.
  ///
  /// In vi, this message translates to:
  /// **'SLA: {level}'**
  String dtHeaderSla(Object level);

  /// No description provided for @dtHeaderWorking.
  ///
  /// In vi, this message translates to:
  /// **'{count} phiếu đang xử lý'**
  String dtHeaderWorking(int count);

  /// No description provided for @dtHeaderNoWorking.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có phiếu đang xử lý'**
  String get dtHeaderNoWorking;

  /// No description provided for @dtAssistant.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý hỏi đáp'**
  String get dtAssistant;

  /// No description provided for @dtProfileAndEdit.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ & Chỉnh sửa'**
  String get dtProfileAndEdit;

  /// No description provided for @dtHudWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Chờ xử lý'**
  String get dtHudWaiting;

  /// No description provided for @dtHudWorking.
  ///
  /// In vi, this message translates to:
  /// **'Đang làm'**
  String get dtHudWorking;

  /// No description provided for @dtHudRoutine.
  ///
  /// In vi, this message translates to:
  /// **'Định kỳ'**
  String get dtHudRoutine;

  /// No description provided for @dtHudFleet.
  ///
  /// In vi, this message translates to:
  /// **'Đội bay'**
  String get dtHudFleet;

  /// No description provided for @dtDronesInFlight.
  ///
  /// In vi, this message translates to:
  /// **'{count} drone đang bay'**
  String dtDronesInFlight(int count);

  /// No description provided for @dtTabDispatch.
  ///
  /// In vi, this message translates to:
  /// **'Điều phối ({count})'**
  String dtTabDispatch(Object count);

  /// No description provided for @dtTabFleet.
  ///
  /// In vi, this message translates to:
  /// **'Đội bay ({count})'**
  String dtTabFleet(Object count);

  /// No description provided for @dtTabIncidents.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố ({count})'**
  String dtTabIncidents(Object count);

  /// No description provided for @dtTabMyWork.
  ///
  /// In vi, this message translates to:
  /// **'Việc của tôi ({count})'**
  String dtTabMyWork(Object count);

  /// No description provided for @dtTabRoutine.
  ///
  /// In vi, this message translates to:
  /// **'Định kỳ ({count})'**
  String dtTabRoutine(Object count);

  /// No description provided for @dtTabFlightTools.
  ///
  /// In vi, this message translates to:
  /// **'Công cụ bay'**
  String get dtTabFlightTools;

  /// No description provided for @dtSecParcelReturns.
  ///
  /// In vi, this message translates to:
  /// **'Chờ trả kiện cho người gửi ({count})'**
  String dtSecParcelReturns(Object count);

  /// No description provided for @dtSecAwaitingDispatch.
  ///
  /// In vi, this message translates to:
  /// **'Chờ tiếp nhận ({count})'**
  String dtSecAwaitingDispatch(Object count);

  /// No description provided for @dtSecAwaitingLoading.
  ///
  /// In vi, this message translates to:
  /// **'Chờ nạp hàng ({count})'**
  String dtSecAwaitingLoading(Object count);

  /// No description provided for @dtSecReadyToLaunch.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng phóng ({count})'**
  String dtSecReadyToLaunch(Object count);

  /// No description provided for @dtSecLaunching.
  ///
  /// In vi, this message translates to:
  /// **'Đang khởi phóng ({count})'**
  String dtSecLaunching(Object count);

  /// No description provided for @dtSecInFlight.
  ///
  /// In vi, this message translates to:
  /// **'Đang bay ({count})'**
  String dtSecInFlight(Object count);

  /// No description provided for @dtSecDelivered.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao · chờ khách nhận ({count})'**
  String dtSecDelivered(Object count);

  /// No description provided for @dtSecOtherAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Công việc đang phụ trách ({count})'**
  String dtSecOtherAssigned(Object count);

  /// No description provided for @dtSecCanceled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy ({count})'**
  String dtSecCanceled(Object count);

  /// No description provided for @dtDispatchEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có đơn drone đang chờ'**
  String get dtDispatchEmptyTitle;

  /// No description provided for @dtDispatchEmptySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn mới sẽ xuất hiện ở tab Điều phối.'**
  String get dtDispatchEmptySubtitle;

  /// No description provided for @dtFilterAllStatuses.
  ///
  /// In vi, this message translates to:
  /// **'Mọi trạng thái'**
  String get dtFilterAllStatuses;

  /// No description provided for @dtFilterWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Chờ nhận'**
  String get dtFilterWaiting;

  /// No description provided for @dtFilterWorking.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý'**
  String get dtFilterWorking;

  /// No description provided for @dtFilterFlying.
  ///
  /// In vi, this message translates to:
  /// **'Đang bay'**
  String get dtFilterFlying;

  /// No description provided for @dtFilterDelivered.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao'**
  String get dtFilterDelivered;

  /// No description provided for @dtFilterCanceled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy'**
  String get dtFilterCanceled;

  /// No description provided for @dtFilterWithCount.
  ///
  /// In vi, this message translates to:
  /// **'{label} ({count})'**
  String dtFilterWithCount(Object label, Object count);

  /// No description provided for @dtIncidentsWaitingBanner.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} sự cố Drone đang chờ tiếp nhận xử lý.'**
  String dtIncidentsWaitingBanner(int count);

  /// No description provided for @dtIncidentsQueueBanner.
  ///
  /// In vi, this message translates to:
  /// **'Hàng đợi sự cố Drone. Phiếu mới được ưu tiên hiển thị để đội bay tiếp nhận kịp thời.'**
  String get dtIncidentsQueueBanner;

  /// No description provided for @dtReportSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm mã phiếu, tiêu đề, drone, người báo...'**
  String get dtReportSearchHint;

  /// No description provided for @dtFilterResolved.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất'**
  String get dtFilterResolved;

  /// No description provided for @dtSecParcelDrop.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố rơi kiện ({count})'**
  String dtSecParcelDrop(Object count);

  /// No description provided for @dtSecRoutedToYou.
  ///
  /// In vi, this message translates to:
  /// **'Gửi trực tiếp cho bạn ({count})'**
  String dtSecRoutedToYou(Object count);

  /// No description provided for @dtSecSharedQueue.
  ///
  /// In vi, this message translates to:
  /// **'Hàng đợi kỹ thuật chung'**
  String get dtSecSharedQueue;

  /// No description provided for @dtSecDroneTechnical.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố kỹ thuật Drone ({count})'**
  String dtSecDroneTechnical(Object count);

  /// No description provided for @dtReportsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có phiếu sự cố Drone'**
  String get dtReportsEmptyTitle;

  /// No description provided for @dtReportsEmptySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đội bay hiện không có sự cố phù hợp bộ lọc.'**
  String get dtReportsEmptySubtitle;

  /// No description provided for @dtNoOtherInSharedQueue.
  ///
  /// In vi, this message translates to:
  /// **'Không có phiếu khác trong hàng đợi chung.'**
  String get dtNoOtherInSharedQueue;

  /// No description provided for @dtSeeMore.
  ///
  /// In vi, this message translates to:
  /// **'Xem thêm ({count})'**
  String dtSeeMore(Object count);

  /// No description provided for @dtMyWorkBanner.
  ///
  /// In vi, this message translates to:
  /// **'Công việc được giao gồm phiếu sự cố và lịch bảo trì Drone. Mọi thay đổi chỉ được ghi nhận sau khi hệ thống xác nhận.'**
  String get dtMyWorkBanner;

  /// No description provided for @dtMetricPending.
  ///
  /// In vi, this message translates to:
  /// **'Chưa làm'**
  String get dtMetricPending;

  /// No description provided for @dtMetricWorking.
  ///
  /// In vi, this message translates to:
  /// **'Đang làm'**
  String get dtMetricWorking;

  /// No description provided for @dtMetricDone.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất'**
  String get dtMetricDone;

  /// No description provided for @dtMyWorkSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm công việc, drone, mã phiếu...'**
  String get dtMyWorkSearchHint;

  /// No description provided for @dtTypeAll.
  ///
  /// In vi, this message translates to:
  /// **'Mọi loại'**
  String get dtTypeAll;

  /// No description provided for @dtTypeIncident.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố'**
  String get dtTypeIncident;

  /// No description provided for @dtTypeMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'Bảo trì'**
  String get dtTypeMaintenance;

  /// No description provided for @dtStatusActive.
  ///
  /// In vi, this message translates to:
  /// **'Cần thực hiện'**
  String get dtStatusActive;

  /// No description provided for @dtStatusDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất'**
  String get dtStatusDone;

  /// No description provided for @dtSortDue.
  ///
  /// In vi, this message translates to:
  /// **'Hạn gần nhất'**
  String get dtSortDue;

  /// No description provided for @dtSortNewest.
  ///
  /// In vi, this message translates to:
  /// **'Mới nhất'**
  String get dtSortNewest;

  /// No description provided for @dtMyWorkEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có công việc phù hợp'**
  String get dtMyWorkEmptyTitle;

  /// No description provided for @dtTryOtherFilters.
  ///
  /// In vi, this message translates to:
  /// **'Thử đổi bộ lọc hoặc kéo xuống để tải lại dữ liệu.'**
  String get dtTryOtherFilters;

  /// No description provided for @dtClearSearch.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tìm kiếm'**
  String get dtClearSearch;

  /// No description provided for @dtAssignAll.
  ///
  /// In vi, this message translates to:
  /// **'Mọi phân công'**
  String get dtAssignAll;

  /// No description provided for @dtAssignMine.
  ///
  /// In vi, this message translates to:
  /// **'Giao cho tôi'**
  String get dtAssignMine;

  /// No description provided for @dtAssignNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa phân công'**
  String get dtAssignNone;

  /// No description provided for @dtAllDrones.
  ///
  /// In vi, this message translates to:
  /// **'Mọi drone'**
  String get dtAllDrones;

  /// No description provided for @dtTimeAll.
  ///
  /// In vi, this message translates to:
  /// **'Mọi thời gian'**
  String get dtTimeAll;

  /// No description provided for @dtTime7d.
  ///
  /// In vi, this message translates to:
  /// **'7 ngày'**
  String get dtTime7d;

  /// No description provided for @dtTime30d.
  ///
  /// In vi, this message translates to:
  /// **'30 ngày'**
  String get dtTime30d;

  /// No description provided for @dtSortOldest.
  ///
  /// In vi, this message translates to:
  /// **'Cũ nhất'**
  String get dtSortOldest;

  /// No description provided for @dtSortSla.
  ///
  /// In vi, this message translates to:
  /// **'Hạn SLA'**
  String get dtSortSla;

  /// No description provided for @dtReset.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại'**
  String get dtReset;

  /// No description provided for @dtSort.
  ///
  /// In vi, this message translates to:
  /// **'Sắp xếp'**
  String get dtSort;

  /// No description provided for @dtDroneIncidentFallback.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố Drone'**
  String get dtDroneIncidentFallback;

  /// No description provided for @dtSlaOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn SLA'**
  String get dtSlaOverdue;

  /// No description provided for @dtClaim.
  ///
  /// In vi, this message translates to:
  /// **'Nhận xử lý'**
  String get dtClaim;

  /// No description provided for @dtUpdateProgress.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật xử lý'**
  String get dtUpdateProgress;

  /// No description provided for @dtClaimReportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhận xử lý sự cố Drone?'**
  String get dtClaimReportTitle;

  /// No description provided for @dtClaimReportBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ trở thành KTV phụ trách phiếu RPT-{id} của Drone {drone}.'**
  String dtClaimReportBody(Object id, Object drone);

  /// No description provided for @dtConfirmClaim.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận nhận việc'**
  String get dtConfirmClaim;

  /// No description provided for @dtClaimedReport.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận xử lý phiếu Drone RPT-{id}'**
  String dtClaimedReport(Object id);

  /// No description provided for @dtFleetBanner.
  ///
  /// In vi, this message translates to:
  /// **'Pin tự cập nhật khi drone gửi telemetry; drone chưa kết nối thì hiện lần cập nhật gần nhất (có thể do KTV nhập tay). Telemetry trực tiếp của chuyến bay xem trong chi tiết nhiệm vụ.'**
  String get dtFleetBanner;

  /// No description provided for @dtFleetEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa phụ trách drone nào'**
  String get dtFleetEmptyTitle;

  /// No description provided for @dtFleetEmptyAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Các drone bạn được phân công phụ trách sẽ hiển thị ở đây.'**
  String get dtFleetEmptyAssigned;

  /// No description provided for @dtFleetEmptyPickBelow.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một drone chưa có người phụ trách bên dưới để nhận xử lý.'**
  String get dtFleetEmptyPickBelow;

  /// No description provided for @dtUnassignedDrones.
  ///
  /// In vi, this message translates to:
  /// **'Drone chưa có KTV phụ trách ({count})'**
  String dtUnassignedDrones(Object count);

  /// No description provided for @dtScheduleBanner.
  ///
  /// In vi, this message translates to:
  /// **'Lịch bảo trì Drone do quản trị tạo. Đánh giá đủ từng mục checklist; nếu có mục không đạt, Drone chuyển sang trạng thái lỗi và hệ thống mở phiếu sự cố.'**
  String get dtScheduleBanner;

  /// No description provided for @dtScheduleSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm lịch, mã Drone, KTV phụ trách...'**
  String get dtScheduleSearchHint;

  /// No description provided for @dtAllWithCount.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả ({count})'**
  String dtAllWithCount(Object count);

  /// No description provided for @dtDueWithCount.
  ///
  /// In vi, this message translates to:
  /// **'Đến hạn ({count})'**
  String dtDueWithCount(Object count);

  /// No description provided for @dtUpcomingWithCount.
  ///
  /// In vi, this message translates to:
  /// **'Sắp tới ({count})'**
  String dtUpcomingWithCount(Object count);

  /// No description provided for @dtPriorityAll.
  ///
  /// In vi, this message translates to:
  /// **'Mọi ưu tiên'**
  String get dtPriorityAll;

  /// No description provided for @dtPriorityUrgent.
  ///
  /// In vi, this message translates to:
  /// **'Khẩn cấp'**
  String get dtPriorityUrgent;

  /// No description provided for @dtPriorityHighShort.
  ///
  /// In vi, this message translates to:
  /// **'Cao'**
  String get dtPriorityHighShort;

  /// No description provided for @dtPriorityNormal.
  ///
  /// In vi, this message translates to:
  /// **'Bình thường'**
  String get dtPriorityNormal;

  /// No description provided for @dtPriorityLowShort.
  ///
  /// In vi, this message translates to:
  /// **'Thấp'**
  String get dtPriorityLowShort;

  /// No description provided for @dtSortPriority.
  ///
  /// In vi, this message translates to:
  /// **'Ưu tiên'**
  String get dtSortPriority;

  /// No description provided for @dtSortNewlyCreated.
  ///
  /// In vi, this message translates to:
  /// **'Mới tạo'**
  String get dtSortNewlyCreated;

  /// No description provided for @dtSchedulesEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch bảo trì định kỳ nào'**
  String get dtSchedulesEmptyTitle;

  /// No description provided for @dtSchedulesNoMatch.
  ///
  /// In vi, this message translates to:
  /// **'Không có lịch bảo trì Drone phù hợp'**
  String get dtSchedulesNoMatch;

  /// No description provided for @dtSchedulesEmptySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Các lịch bảo trì Drone bạn được phân công phụ trách sẽ hiển thị ở đây.'**
  String get dtSchedulesEmptySubtitle;

  /// No description provided for @dtToolMissionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lập kế hoạch bay (Mission Planner)'**
  String get dtToolMissionTitle;

  /// No description provided for @dtToolMissionSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Vẽ waypoint, đặt độ cao/lệnh, xuất file mission'**
  String get dtToolMissionSubtitle;

  /// No description provided for @dtToolFlightTitle.
  ///
  /// In vi, this message translates to:
  /// **'Telemetry & điều khiển (Flight Data)'**
  String get dtToolFlightTitle;

  /// No description provided for @dtToolFlightSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối MAVLink, xem vị trí/HUD live, gửi lệnh bay — chỉ dùng với SITL hoặc kênh điều khiển riêng'**
  String get dtToolFlightSubtitle;

  /// No description provided for @dtDueBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đến hạn'**
  String get dtDueBadge;

  /// No description provided for @dtEveryDays.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi {days} ngày'**
  String dtEveryDays(Object days);

  /// No description provided for @dtDueAt.
  ///
  /// In vi, this message translates to:
  /// **'Hạn: {date}'**
  String dtDueAt(Object date);

  /// No description provided for @dtLastDone.
  ///
  /// In vi, this message translates to:
  /// **'Lần trước: {date}'**
  String dtLastDone(Object date);

  /// No description provided for @dtFinishTicketBeforeNext.
  ///
  /// In vi, this message translates to:
  /// **'Cần hoàn tất phiếu RPT-{id} trước lần kiểm tra tiếp theo.'**
  String dtFinishTicketBeforeNext(Object id);

  /// No description provided for @dtInspectNow.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra ngay'**
  String get dtInspectNow;

  /// No description provided for @dtInspect.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra'**
  String get dtInspect;

  /// No description provided for @dtPriorityHigh.
  ///
  /// In vi, this message translates to:
  /// **'Ưu tiên cao'**
  String get dtPriorityHigh;

  /// No description provided for @dtPriorityLow.
  ///
  /// In vi, this message translates to:
  /// **'Ưu tiên thấp'**
  String get dtPriorityLow;

  /// No description provided for @dtInspectionFailedSnack.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận bảo trì KHÔNG ĐẠT. Drone đã chuyển sang lỗi và phiếu sự cố đã được hệ thống mở.'**
  String get dtInspectionFailedSnack;

  /// No description provided for @dtInspectionPassedSnack.
  ///
  /// In vi, this message translates to:
  /// **'Đã nộp biên bản ĐẠT, chu kỳ tiếp theo đã được cập nhật. Drone vẫn ở trạng thái Bảo trì cho tới khi quản trị viên ghi nhận.'**
  String get dtInspectionPassedSnack;

  /// No description provided for @dtScheduleNoAddress.
  ///
  /// In vi, this message translates to:
  /// **'Lịch này chưa có địa chỉ trạm Drone.'**
  String get dtScheduleNoAddress;

  /// No description provided for @dtSourceLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nguồn'**
  String get dtSourceLocker;

  /// No description provided for @dtDestinationLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ đích'**
  String get dtDestinationLocker;

  /// No description provided for @dtReceiveBoxNumber.
  ///
  /// In vi, this message translates to:
  /// **'Ô nhận số {number}'**
  String dtReceiveBoxNumber(Object number);

  /// No description provided for @dtReceiveBoxHeld.
  ///
  /// In vi, this message translates to:
  /// **'Đã giữ ô nhận'**
  String get dtReceiveBoxHeld;

  /// No description provided for @dtActionAccept.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp nhận'**
  String get dtActionAccept;

  /// No description provided for @dtActionLoad.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận nạp'**
  String get dtActionLoad;

  /// No description provided for @dtActionLaunch.
  ///
  /// In vi, this message translates to:
  /// **'Phóng'**
  String get dtActionLaunch;

  /// No description provided for @dtActionLaunching.
  ///
  /// In vi, this message translates to:
  /// **'Đang phóng'**
  String get dtActionLaunching;

  /// No description provided for @dtActionTrack.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi'**
  String get dtActionTrack;

  /// No description provided for @dtCancelBeforeFlight.
  ///
  /// In vi, this message translates to:
  /// **'Hủy trước khi bay'**
  String get dtCancelBeforeFlight;

  /// No description provided for @dtRouteGroundedCantAccept.
  ///
  /// In vi, this message translates to:
  /// **'{reason} — chưa tiếp nhận được đơn này.'**
  String dtRouteGroundedCantAccept(Object reason);

  /// No description provided for @dtRouteGroundedCantLaunch.
  ///
  /// In vi, this message translates to:
  /// **'{reason} — chưa phóng được đơn này.'**
  String dtRouteGroundedCantLaunch(Object reason);

  /// No description provided for @dtGoods.
  ///
  /// In vi, this message translates to:
  /// **'Hàng: {description}'**
  String dtGoods(Object description);

  /// No description provided for @dtParcel.
  ///
  /// In vi, this message translates to:
  /// **'Kiện: {summary}'**
  String dtParcel(Object summary);

  /// No description provided for @dtLiveTrackingPill.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang gửi tín hiệu · chặng bay tự cập nhật'**
  String get dtLiveTrackingPill;

  /// No description provided for @dtConfirmStage.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận {label}'**
  String dtConfirmStage(Object label);

  /// No description provided for @dtBlockedBy.
  ///
  /// In vi, this message translates to:
  /// **'Đang gặp sự cố: {reason}'**
  String dtBlockedBy(Object reason);

  /// No description provided for @dtBlockedTicket.
  ///
  /// In vi, this message translates to:
  /// **' · phiếu #{id}'**
  String dtBlockedTicket(Object id);

  /// No description provided for @dtChangeDrone.
  ///
  /// In vi, this message translates to:
  /// **'Đổi drone'**
  String get dtChangeDrone;

  /// No description provided for @dtFailDelivery.
  ///
  /// In vi, this message translates to:
  /// **'Giao không hoàn tất'**
  String get dtFailDelivery;

  /// No description provided for @dtReportFlightFailure.
  ///
  /// In vi, this message translates to:
  /// **'Báo chuyến bay thất bại'**
  String get dtReportFlightFailure;

  /// No description provided for @dtUnpaidCantAccept.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thanh toán · chưa thể tiếp nhận'**
  String get dtUnpaidCantAccept;

  /// No description provided for @dtNotDroppedCantAccept.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi chưa bỏ kiện vào ô gửi · chưa thể tiếp nhận'**
  String get dtNotDroppedCantAccept;

  /// No description provided for @dtOverweightAwaitingPayment.
  ///
  /// In vi, this message translates to:
  /// **'Kiện nặng hơn khai báo · chờ khách trả thêm phí'**
  String get dtOverweightAwaitingPayment;

  /// No description provided for @dtStageLine.
  ///
  /// In vi, this message translates to:
  /// **'Chặng: {stage}'**
  String dtStageLine(Object stage);

  /// No description provided for @dtMissionLine.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ: {status}'**
  String dtMissionLine(Object status);

  /// No description provided for @dtUpdatedTapDetail.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật {time} · chạm để xem chi tiết'**
  String dtUpdatedTapDetail(Object time);

  /// No description provided for @dtGroundedPaused.
  ///
  /// In vi, this message translates to:
  /// **'đang tạm dừng bay ({reason})'**
  String dtGroundedPaused(Object reason);

  /// No description provided for @dtGroundedPausedByAdmin.
  ///
  /// In vi, this message translates to:
  /// **'admin dừng'**
  String get dtGroundedPausedByAdmin;

  /// No description provided for @dtGroundedNoForecast.
  ///
  /// In vi, this message translates to:
  /// **'chưa có dự báo thời tiết'**
  String get dtGroundedNoForecast;

  /// No description provided for @dtGroundedWeather.
  ///
  /// In vi, this message translates to:
  /// **'thời tiết không cho phép bay'**
  String get dtGroundedWeather;

  /// No description provided for @dtGroundedTakeoffStation.
  ///
  /// In vi, this message translates to:
  /// **'Trạm cất cánh {status}'**
  String dtGroundedTakeoffStation(Object status);

  /// No description provided for @dtGroundedReceivingLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nhận {status}'**
  String dtGroundedReceivingLocker(Object status);

  /// No description provided for @dtNextStageLaunching.
  ///
  /// In vi, this message translates to:
  /// **'drone đã rời trạm'**
  String get dtNextStageLaunching;

  /// No description provided for @dtNextStageDeparted.
  ///
  /// In vi, this message translates to:
  /// **'drone đang trên đường'**
  String get dtNextStageDeparted;

  /// No description provided for @dtNextStageEnRoute.
  ///
  /// In vi, this message translates to:
  /// **'drone sắp tới tủ nhận'**
  String get dtNextStageEnRoute;

  /// No description provided for @dtNextStageApproaching.
  ///
  /// In vi, this message translates to:
  /// **'drone đã tới tủ nhận'**
  String get dtNextStageApproaching;

  /// No description provided for @dtNextStageArrived.
  ///
  /// In vi, this message translates to:
  /// **'hàng đã vào ô tủ nhận'**
  String get dtNextStageArrived;

  /// No description provided for @dtStageDropReported.
  ///
  /// In vi, this message translates to:
  /// **'Đã báo rơi kiện'**
  String get dtStageDropReported;

  /// No description provided for @dtStageReadyToLaunch.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng phóng'**
  String get dtStageReadyToLaunch;

  /// No description provided for @dtNoOtherIdleDrone.
  ///
  /// In vi, this message translates to:
  /// **'Tủ gửi không còn drone nào khác đang sẵn sàng. Hãy xác nhận giao không hoàn tất nếu không khắc phục được.'**
  String get dtNoOtherIdleDrone;

  /// No description provided for @dtChangeDroneHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn drone khác đang sẵn sàng tại tủ gửi. Kiện phải được nạp và kiểm lại trên drone mới.'**
  String get dtChangeDroneHint;

  /// No description provided for @dtChangedDrone.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi drone · nạp lại kiện rồi phóng'**
  String get dtChangedDrone;

  /// No description provided for @dtFailDeliveryIntro.
  ///
  /// In vi, this message translates to:
  /// **'Đơn sẽ đóng lại, người gửi được hoàn tiền và bạn mang kiện trả lại người gửi. Không hoàn tác được.'**
  String get dtFailDeliveryIntro;

  /// No description provided for @dtFailedDeliveryDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng đơn · mang kiện trả lại người gửi'**
  String get dtFailedDeliveryDone;

  /// No description provided for @dtConfirmStageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận chặng bay'**
  String get dtConfirmStageTitle;

  /// No description provided for @dtConfirmStageBody.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận {label}?\n\nKhách sẽ thấy chặng mới ngay và không hoàn tác được.'**
  String dtConfirmStageBody(Object label);

  /// No description provided for @dtConfirmedStage.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận: {label}'**
  String dtConfirmedStage(Object label);

  /// No description provided for @dtDeclaredValue.
  ///
  /// In vi, this message translates to:
  /// **'khai báo {price}'**
  String dtDeclaredValue(Object price);

  /// No description provided for @dtFragileUpper.
  ///
  /// In vi, this message translates to:
  /// **'DỄ VỠ'**
  String get dtFragileUpper;

  /// No description provided for @dtOrderNumber.
  ///
  /// In vi, this message translates to:
  /// **'Đơn #{id}'**
  String dtOrderNumber(Object id);

  /// No description provided for @dtFlightFailedLower.
  ///
  /// In vi, this message translates to:
  /// **'chuyến bay thất bại'**
  String get dtFlightFailedLower;

  /// No description provided for @dtDeliveryNotCompletedLower.
  ///
  /// In vi, this message translates to:
  /// **'giao không hoàn tất'**
  String get dtDeliveryNotCompletedLower;

  /// No description provided for @dtCanceledLower.
  ///
  /// In vi, this message translates to:
  /// **'đã huỷ'**
  String get dtCanceledLower;

  /// No description provided for @dtParcelInSourceBox.
  ///
  /// In vi, this message translates to:
  /// **'Kiện còn trong ô gửi · {locker}'**
  String dtParcelInSourceBox(Object locker);

  /// No description provided for @dtParcelInSourceBoxNumber.
  ///
  /// In vi, this message translates to:
  /// **'Kiện còn trong ô gửi số {box} · {locker}'**
  String dtParcelInSourceBoxNumber(Object box, Object locker);

  /// No description provided for @dtSendingLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ gửi'**
  String get dtSendingLocker;

  /// No description provided for @dtParcelHeldByTeam.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đang do đội bay giữ'**
  String get dtParcelHeldByTeam;

  /// No description provided for @dtSender.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi: {sender}'**
  String dtSender(Object sender);

  /// No description provided for @dtConfirmParcelReturned.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã trả kiện'**
  String get dtConfirmParcelReturned;

  /// No description provided for @dtParcelReturnHint.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xác nhận khi kiện đã về tay người gửi. Đơn cũ còn giữ ô ở tủ gửi thì ô đó được nhả.'**
  String get dtParcelReturnHint;

  /// No description provided for @dtNoteOptional.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú (tùy chọn)'**
  String get dtNoteOptional;

  /// No description provided for @dtParcelReturned.
  ///
  /// In vi, this message translates to:
  /// **'Đã trả kiện'**
  String get dtParcelReturned;

  /// No description provided for @dtParcelReturnRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận trả kiện cho người gửi'**
  String get dtParcelReturnRecorded;

  /// No description provided for @dtReceivingLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nhận'**
  String get dtReceivingLocker;

  /// No description provided for @dtLaunchCommandSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã phát lệnh phóng nhiệm vụ'**
  String get dtLaunchCommandSent;

  /// No description provided for @dtConfirmLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận nạp hàng'**
  String get dtConfirmLoadingTitle;

  /// No description provided for @dtSourceBoxCustody.
  ///
  /// In vi, this message translates to:
  /// **'Lấy kiện từ ô #{box} · PIN mở tủ: {pin}'**
  String dtSourceBoxCustody(Object box, Object pin);

  /// No description provided for @dtOpenSourceBox.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô lấy hàng'**
  String get dtOpenSourceBox;

  /// No description provided for @dtSourceBoxOpened.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở ô lấy kiện để nạp lên drone.'**
  String get dtSourceBoxOpened;

  /// No description provided for @dtConfirmLoadingIntro.
  ///
  /// In vi, this message translates to:
  /// **'Cân kiện và hoàn tất toàn bộ checklist trước khi cho phép phóng.'**
  String get dtConfirmLoadingIntro;

  /// No description provided for @dtActualWeightLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khối lượng cân thực tế (gram) *'**
  String get dtActualWeightLabel;

  /// No description provided for @dtActualWeightHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số gram đọc trên cân'**
  String get dtActualWeightHint;

  /// No description provided for @dtActualWeightInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập khối lượng thực tế lớn hơn 0'**
  String get dtActualWeightInvalid;

  /// No description provided for @dtNoDeclaredWeight.
  ///
  /// In vi, this message translates to:
  /// **'Khách chưa khai báo khối lượng.'**
  String get dtNoDeclaredWeight;

  /// No description provided for @dtDeclaredWeight.
  ///
  /// In vi, this message translates to:
  /// **'Khách khai báo {weight}.'**
  String dtDeclaredWeight(Object weight);

  /// No description provided for @dtDeclaredWeightWithFee.
  ///
  /// In vi, this message translates to:
  /// **'Khách khai báo {weight} · phí đã tính {price}.'**
  String dtDeclaredWeightWithFee(Object weight, Object price);

  /// No description provided for @dtOverweightSurcharge.
  ///
  /// In vi, this message translates to:
  /// **'Nặng hơn khai báo: khách phải trả thêm {price}. Drone chỉ phóng được sau khi khách thanh toán.'**
  String dtOverweightSurcharge(Object price);

  /// No description provided for @dtSealCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã niêm phong'**
  String get dtSealCode;

  /// No description provided for @dtSealCodeHint.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống cấp mã sau khi xác nhận nạp — ghi mã đó lên niêm phong của kiện.'**
  String get dtSealCodeHint;

  /// No description provided for @dtCheckParcelMatched.
  ///
  /// In vi, this message translates to:
  /// **'Đúng kiện hàng và đúng đơn'**
  String get dtCheckParcelMatched;

  /// No description provided for @dtCheckPayloadSecured.
  ///
  /// In vi, this message translates to:
  /// **'Kiện hàng đã được cố định'**
  String get dtCheckPayloadSecured;

  /// No description provided for @dtCheckCompartmentLocked.
  ///
  /// In vi, this message translates to:
  /// **'Khoang hàng đã khóa'**
  String get dtCheckCompartmentLocked;

  /// No description provided for @dtChecklistIncomplete.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng hoàn tất toàn bộ checklist'**
  String get dtChecklistIncomplete;

  /// No description provided for @dtConfirmLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã nạp'**
  String get dtConfirmLoaded;

  /// No description provided for @dtSealSuffix.
  ///
  /// In vi, this message translates to:
  /// **' (niêm phong {seal})'**
  String dtSealSuffix(Object seal);

  /// No description provided for @dtLoadedOverweight.
  ///
  /// In vi, this message translates to:
  /// **'Đã nạp hàng{seal}. Kiện nặng hơn khai báo — chờ khách trả thêm {price} rồi mới phóng.'**
  String dtLoadedOverweight(Object seal, Object price);

  /// No description provided for @dtLoadedReady.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận nạp hàng{seal} — nhiệm vụ sẵn sàng phóng'**
  String dtLoadedReady(Object seal);

  /// No description provided for @dtCancelMissionBeforeFlight.
  ///
  /// In vi, this message translates to:
  /// **'Hủy nhiệm vụ trước khi bay'**
  String get dtCancelMissionBeforeFlight;

  /// No description provided for @dtFlightFailureIntro.
  ///
  /// In vi, this message translates to:
  /// **'Đơn sẽ đóng lại và khách được hoàn tiền; drone chuyển sang trạng thái lỗi cho tới khi bạn kiểm tra xong. Không hoàn tác được.'**
  String get dtFlightFailureIntro;

  /// No description provided for @dtCancelMissionIntro.
  ///
  /// In vi, this message translates to:
  /// **'Đơn sẽ đóng lại, người gửi được hoàn tiền và bạn mang kiện trả lại người gửi. Chọn \"Drone lỗi\" thì drone chuyển sang trạng thái lỗi, không nhận đơn mới cho tới khi kiểm tra xong.'**
  String get dtCancelMissionIntro;

  /// No description provided for @dtNoteRequired.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú (bắt buộc)'**
  String get dtNoteRequired;

  /// No description provided for @dtPickReason.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một lý do'**
  String get dtPickReason;

  /// No description provided for @dtNoteRequiredForOther.
  ///
  /// In vi, this message translates to:
  /// **'Cần nhập ghi chú khi chọn Khác'**
  String get dtNoteRequiredForOther;

  /// No description provided for @dtConfirmFailure.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận thất bại'**
  String get dtConfirmFailure;

  /// No description provided for @dtConfirmCancel.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận hủy'**
  String get dtConfirmCancel;

  /// No description provided for @dtFlightFailureReported.
  ///
  /// In vi, this message translates to:
  /// **'Đã báo chuyến bay thất bại · khách được hoàn tiền'**
  String get dtFlightFailureReported;

  /// No description provided for @dtMissionCanceled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy nhiệm vụ drone'**
  String get dtMissionCanceled;

  /// No description provided for @dtIneligibleInactive.
  ///
  /// In vi, this message translates to:
  /// **'ngưng hoạt động'**
  String get dtIneligibleInactive;

  /// No description provided for @dtIneligibleUnknownBattery.
  ///
  /// In vi, this message translates to:
  /// **'chưa biết mức pin'**
  String get dtIneligibleUnknownBattery;

  /// No description provided for @dtIneligibleLowBattery.
  ///
  /// In vi, this message translates to:
  /// **'pin {battery}% (cần trên {min}%)'**
  String dtIneligibleLowBattery(Object battery, Object min);

  /// No description provided for @dtNoDroneAtSource.
  ///
  /// In vi, this message translates to:
  /// **'Tủ gửi của đơn không có drone nào.'**
  String get dtNoDroneAtSource;

  /// No description provided for @dtNoEligibleDroneAtSource.
  ///
  /// In vi, this message translates to:
  /// **'Không có drone đủ điều kiện tại tủ gửi: {list}.'**
  String dtNoEligibleDroneAtSource(Object list);

  /// No description provided for @dtAssignDroneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gán drone cho đơn'**
  String get dtAssignDroneTitle;

  /// No description provided for @dtAssignDroneRoute.
  ///
  /// In vi, this message translates to:
  /// **'Tuyến {route}.'**
  String dtAssignDroneRoute(Object route);

  /// No description provided for @dtAssignDroneRouteBox.
  ///
  /// In vi, this message translates to:
  /// **'Tuyến {route} · ô nhận số {box}.'**
  String dtAssignDroneRouteBox(Object route, Object box);

  /// No description provided for @dtAssignDronePick.
  ///
  /// In vi, this message translates to:
  /// **'Chọn drone đang sẵn sàng tại tủ gửi:'**
  String get dtAssignDronePick;

  /// No description provided for @dtIneligibleDronesHint.
  ///
  /// In vi, this message translates to:
  /// **'Drone bị mờ không nhận được đơn (ngưng hoạt động, không ở trạng thái Sẵn sàng, chưa biết pin hoặc pin ≤ {min}%).'**
  String dtIneligibleDronesHint(Object min);

  /// No description provided for @dtAssignDrone.
  ///
  /// In vi, this message translates to:
  /// **'Gán drone'**
  String get dtAssignDrone;

  /// No description provided for @dtAcceptedAndAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Đã tiếp nhận và gán drone cho nhiệm vụ'**
  String get dtAcceptedAndAssigned;

  /// No description provided for @dtLockerNumber.
  ///
  /// In vi, this message translates to:
  /// **'Tủ {id}'**
  String dtLockerNumber(Object id);

  /// No description provided for @dtNoBatteryData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có số pin'**
  String get dtNoBatteryData;

  /// No description provided for @dtBatteryPercentPin.
  ///
  /// In vi, this message translates to:
  /// **'{battery}% pin'**
  String dtBatteryPercentPin(Object battery);

  /// No description provided for @dtNotClaimed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nhận'**
  String get dtNotClaimed;

  /// No description provided for @dtBatteryPercent.
  ///
  /// In vi, this message translates to:
  /// **'Pin {battery}%'**
  String dtBatteryPercent(Object battery);

  /// No description provided for @dtYouAreInCharge.
  ///
  /// In vi, this message translates to:
  /// **' · bạn đang phụ trách'**
  String get dtYouAreInCharge;

  /// No description provided for @dtClaimDrone.
  ///
  /// In vi, this message translates to:
  /// **'Nhận xử lý'**
  String get dtClaimDrone;

  /// No description provided for @dtClaimedDrone.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận phụ trách drone'**
  String get dtClaimedDrone;

  /// No description provided for @dtReleaseDrone.
  ///
  /// In vi, this message translates to:
  /// **'Nhả phụ trách'**
  String get dtReleaseDrone;

  /// No description provided for @dtReleasedDrone.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhả phụ trách drone'**
  String get dtReleasedDrone;

  /// No description provided for @dtChangeStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đổi trạng thái'**
  String get dtChangeStatus;

  /// No description provided for @dtUpdateBattery.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật pin %'**
  String get dtUpdateBattery;

  /// No description provided for @dtMaintenanceLog.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký bảo trì'**
  String get dtMaintenanceLog;

  /// No description provided for @dtDroneInFlightTitle.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang bay'**
  String get dtDroneInFlightTitle;

  /// No description provided for @dtDroneInFlightBody.
  ///
  /// In vi, this message translates to:
  /// **'Không đổi trạng thái drone khi đang bay. Nếu chuyến bay gặp sự cố, dùng \"Báo chuyến bay thất bại\" trên nhiệm vụ: đơn được đóng, khách được hoàn tiền và drone chuyển sang Lỗi.'**
  String get dtDroneInFlightBody;

  /// No description provided for @dtViewInFlightMission.
  ///
  /// In vi, this message translates to:
  /// **'Xem nhiệm vụ đang bay'**
  String get dtViewInFlightMission;

  /// No description provided for @dtChangeDroneStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi trạng thái drone'**
  String get dtChangeDroneStatusTitle;

  /// No description provided for @dtDroneHasOpenReports.
  ///
  /// In vi, this message translates to:
  /// **'Drone còn phiếu {tickets} chưa hoàn tất: hoàn tất phiếu trước khi chuyển về Sẵn sàng hoặc Đang sạc.'**
  String dtDroneHasOpenReports(Object tickets);

  /// No description provided for @dtReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Lý do (bắt buộc)'**
  String get dtReasonRequired;

  /// No description provided for @dtMaintenanceReasonOptional.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung / lý do bảo trì'**
  String get dtMaintenanceReasonOptional;

  /// No description provided for @dtMaintenanceReasonHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: kiểm tra pin, thay cánh quạt, hiệu chuẩn cảm biến...'**
  String get dtMaintenanceReasonHint;

  /// No description provided for @dtMaintenanceTicketHint.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sang Bảo trì sẽ tạo phiếu bảo trì và giao cho bạn xử lý.'**
  String get dtMaintenanceTicketHint;

  /// No description provided for @dtFaultTicketHint.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sang Lỗi sẽ tạo phiếu sửa chữa/sự cố và giao cho bạn xử lý.'**
  String get dtFaultTicketHint;

  /// No description provided for @dtStatusChangedWithTicket.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi trạng thái drone và tạo phiếu cho bạn xử lý'**
  String get dtStatusChangedWithTicket;

  /// No description provided for @dtOpenReportTile.
  ///
  /// In vi, this message translates to:
  /// **'Xem phiếu RPT-{id}'**
  String dtOpenReportTile(Object id);

  /// No description provided for @dtHandleReportTile.
  ///
  /// In vi, this message translates to:
  /// **'Xử lý phiếu RPT-{id}'**
  String dtHandleReportTile(Object id);

  /// No description provided for @dtOpenScheduleTile.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra phiếu bảo trì #{id}'**
  String dtOpenScheduleTile(Object id);

  /// No description provided for @dtMaintenanceScheduleCreated.
  ///
  /// In vi, this message translates to:
  /// **'Đã chuyển drone sang Bảo trì và mở phiếu bảo trì #{id}'**
  String dtMaintenanceScheduleCreated(Object id);

  /// No description provided for @dtMaintenanceScheduleDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảo trì Drone {code}'**
  String dtMaintenanceScheduleDefaultTitle(Object code);

  /// No description provided for @dtMaintenanceDefaultDesc.
  ///
  /// In vi, this message translates to:
  /// **'Đưa drone vào bảo trì và kiểm tra vận hành'**
  String get dtMaintenanceDefaultDesc;

  /// No description provided for @dtStatusUnchanged.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái không thay đổi'**
  String get dtStatusUnchanged;

  /// No description provided for @dtFaultReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần nhập lý do khi chuyển sang FAULT'**
  String get dtFaultReasonRequired;

  /// No description provided for @dtStatusChanged.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi trạng thái drone'**
  String get dtStatusChanged;

  /// No description provided for @dtBatteryRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Pin còn lại (0-100)'**
  String get dtBatteryRemaining;

  /// No description provided for @dtBatteryRange.
  ///
  /// In vi, this message translates to:
  /// **'Pin phải trong khoảng 0-100'**
  String get dtBatteryRange;

  /// No description provided for @dtBatteryUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật pin drone'**
  String get dtBatteryUpdated;

  /// No description provided for @dtTechnicianNumber.
  ///
  /// In vi, this message translates to:
  /// **' · KTV #{id}'**
  String dtTechnicianNumber(Object id);

  /// No description provided for @dtMaintenanceLogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký bảo trì · {drone}'**
  String dtMaintenanceLogTitle(Object drone);

  /// No description provided for @dtLogLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được nhật ký: {error}'**
  String dtLogLoadFailed(Object error);

  /// No description provided for @dtLogEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú nào'**
  String get dtLogEmptyTitle;

  /// No description provided for @dtLogEmptyCanWrite.
  ///
  /// In vi, this message translates to:
  /// **'Thêm bước xử lý đầu tiên bên dưới.'**
  String get dtLogEmptyCanWrite;

  /// No description provided for @dtLogEmptyReadOnly.
  ///
  /// In vi, this message translates to:
  /// **'Drone này chưa có nhật ký bảo trì.'**
  String get dtLogEmptyReadOnly;

  /// No description provided for @dtLogReadOnlyHint.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ KTV đang phụ trách drone mới thêm được nhật ký. Nhận phụ trách drone để ghi bước xử lý.'**
  String get dtLogReadOnlyHint;

  /// No description provided for @dtLogInputHint.
  ///
  /// In vi, this message translates to:
  /// **'Thêm bước xử lý / ghi chú...'**
  String get dtLogInputHint;

  /// No description provided for @dtMissionDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết nhiệm vụ drone'**
  String get dtMissionDetailTitle;

  /// No description provided for @dtRealtimeUpdates.
  ///
  /// In vi, this message translates to:
  /// **'Tự cập nhật theo thời gian thực'**
  String get dtRealtimeUpdates;

  /// No description provided for @dtDropReportedBanner.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã báo rơi kiện và dừng giao. Theo dõi tiến trình xử lý ở mục \"Sự cố rơi kiện\" trong tab Điều phối.'**
  String get dtDropReportedBanner;

  /// No description provided for @dtCancelReasonWeather.
  ///
  /// In vi, this message translates to:
  /// **'Thời tiết xấu'**
  String get dtCancelReasonWeather;

  /// No description provided for @dtCancelReasonDroneFault.
  ///
  /// In vi, this message translates to:
  /// **'Drone lỗi'**
  String get dtCancelReasonDroneFault;

  /// No description provided for @dtCancelReasonLandingPad.
  ///
  /// In vi, this message translates to:
  /// **'Bãi đáp không sẵn sàng'**
  String get dtCancelReasonLandingPad;

  /// No description provided for @dtCancelReasonOperational.
  ///
  /// In vi, this message translates to:
  /// **'Lý do vận hành'**
  String get dtCancelReasonOperational;

  /// No description provided for @dtCancelReasonOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get dtCancelReasonOther;

  /// No description provided for @dtDroneStatusIdle.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng'**
  String get dtDroneStatusIdle;

  /// No description provided for @dtDroneStatusReserved.
  ///
  /// In vi, this message translates to:
  /// **'Đã giữ cho nhiệm vụ'**
  String get dtDroneStatusReserved;

  /// No description provided for @dtDroneStatusCharging.
  ///
  /// In vi, this message translates to:
  /// **'Đang sạc'**
  String get dtDroneStatusCharging;

  /// No description provided for @dtDroneStatusInFlight.
  ///
  /// In vi, this message translates to:
  /// **'Đang bay'**
  String get dtDroneStatusInFlight;

  /// No description provided for @dtDroneStatusReturning.
  ///
  /// In vi, this message translates to:
  /// **'Đang bay về trạm'**
  String get dtDroneStatusReturning;

  /// No description provided for @dtReturnHomeStation.
  ///
  /// In vi, this message translates to:
  /// **'trạm nhà'**
  String get dtReturnHomeStation;

  /// No description provided for @dtReturnInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang bay về {station}'**
  String dtReturnInProgress(Object station);

  /// No description provided for @dtReturnInProgressBy.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang bay về {station} · hạn {time}'**
  String dtReturnInProgressBy(Object station, Object time);

  /// No description provided for @dtReturnOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Drone chưa về {station} — quá hạn, đã báo sự cố'**
  String dtReturnOverdue(Object station);

  /// No description provided for @dtReturnDone.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã về {station}'**
  String dtReturnDone(Object station);

  /// No description provided for @dtReturnBattery.
  ///
  /// In vi, this message translates to:
  /// **'pin {battery}%'**
  String dtReturnBattery(Object battery);

  /// No description provided for @dtReturnBySimulator.
  ///
  /// In vi, this message translates to:
  /// **'hệ thống mô phỏng tự xác nhận (đơn DEMO, chưa ai bấm)'**
  String get dtReturnBySimulator;

  /// No description provided for @dtReturnByTelemetry.
  ///
  /// In vi, this message translates to:
  /// **'telemetry tự xác nhận'**
  String get dtReturnByTelemetry;

  /// No description provided for @dtReturnByTechnician.
  ///
  /// In vi, this message translates to:
  /// **'KTV drone xác nhận'**
  String get dtReturnByTechnician;

  /// No description provided for @dtReturnByStationTechnician.
  ///
  /// In vi, this message translates to:
  /// **'KTV tủ ở trạm xác nhận'**
  String get dtReturnByStationTechnician;

  /// No description provided for @dtReturnByAdmin.
  ///
  /// In vi, this message translates to:
  /// **'admin xác nhận'**
  String get dtReturnByAdmin;

  /// No description provided for @dtReturnByPerson.
  ///
  /// In vi, this message translates to:
  /// **'{role}: {name}'**
  String dtReturnByPerson(Object role, Object name);

  /// No description provided for @dtReturnConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã về trạm'**
  String get dtReturnConfirmAction;

  /// No description provided for @dtReturnConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận drone đã về trạm'**
  String get dtReturnConfirmTitle;

  /// No description provided for @dtReturnConfirmHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mức pin đọc trên drone. Pin từ {min}% trở xuống thì drone chuyển sang sạc, còn lại sẵn sàng nhận đơn mới.'**
  String dtReturnConfirmHint(int min);

  /// No description provided for @dtReturnConfirmHintOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Drone về trễ nên đang ở trạng thái Lỗi kèm phiếu sự cố. Xác nhận để ghi nhận drone đã về; hoàn tất phiếu để drone hoạt động lại.'**
  String get dtReturnConfirmHintOverdue;

  /// No description provided for @dtReturnConfirmHintLive.
  ///
  /// In vi, this message translates to:
  /// **'Pin đọc tự động từ drone, chỉ cần bấm xác nhận. Pin từ {min}% trở xuống thì drone chuyển sang sạc, còn lại sẵn sàng nhận đơn mới.'**
  String dtReturnConfirmHintLive(int min);

  /// No description provided for @dtReturnLiveBatteryValue.
  ///
  /// In vi, this message translates to:
  /// **'Pin hiện tại: {percent}%'**
  String dtReturnLiveBatteryValue(int percent);

  /// No description provided for @dtReturnLiveBatterySourcePixhawk.
  ///
  /// In vi, this message translates to:
  /// **'Đọc từ Pixhawk'**
  String get dtReturnLiveBatterySourcePixhawk;

  /// No description provided for @dtReturnLiveBatterySourceVoltage.
  ///
  /// In vi, this message translates to:
  /// **'Ước tính theo điện áp pin'**
  String get dtReturnLiveBatterySourceVoltage;

  /// No description provided for @dtReturnLiveBatteryAt.
  ///
  /// In vi, this message translates to:
  /// **'lúc {time}'**
  String dtReturnLiveBatteryAt(Object time);

  /// No description provided for @dtReturnEditBattery.
  ///
  /// In vi, this message translates to:
  /// **'Số pin khác trên drone? Sửa số pin'**
  String get dtReturnEditBattery;

  /// No description provided for @dtReturnUseLiveBattery.
  ///
  /// In vi, this message translates to:
  /// **'Dùng pin đọc từ drone'**
  String get dtReturnUseLiveBattery;

  /// No description provided for @dtReturnBatteryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mức pin hiện tại'**
  String get dtReturnBatteryLabel;

  /// No description provided for @dtReturnBatteryInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số từ 0 đến 100'**
  String get dtReturnBatteryInvalid;

  /// No description provided for @dtReturnConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận drone về trạm'**
  String get dtReturnConfirmed;

  /// No description provided for @dtDroneStatusMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'Đang bảo trì'**
  String get dtDroneStatusMaintenance;

  /// No description provided for @dtDroneStatusFault.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi'**
  String get dtDroneStatusFault;

  /// No description provided for @dtErrDroneHasOpenReport.
  ///
  /// In vi, this message translates to:
  /// **'Drone còn phiếu sự cố chưa hoàn tất. Hoàn tất phiếu trước khi đưa drone về Sẵn sàng hoặc Đang sạc.'**
  String get dtErrDroneHasOpenReport;

  /// No description provided for @dtErrDroneInFlightUseFail.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang bay: dùng \"Báo chuyến bay thất bại\" trên nhiệm vụ đang bay thay vì đổi trạng thái.'**
  String get dtErrDroneInFlightUseFail;

  /// No description provided for @dtErrStageChanged.
  ///
  /// In vi, this message translates to:
  /// **'Chặng bay vừa thay đổi (drone tự cập nhật hoặc đã có người xác nhận). Danh sách đã được tải lại, hãy kiểm tra rồi xác nhận lại.'**
  String get dtErrStageChanged;

  /// No description provided for @dtErrSlaNotAssignee.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ KTV đang được giao phiếu mới gia hạn được SLA.'**
  String get dtErrSlaNotAssignee;

  /// No description provided for @dtErrSlaLimitReached.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu đã dùng hết số lần gia hạn SLA. Liên hệ quản trị nếu cần thêm thời gian.'**
  String get dtErrSlaLimitReached;

  /// No description provided for @dtErrSlaHoursExceeded.
  ///
  /// In vi, this message translates to:
  /// **'Số giờ gia hạn vượt mức tối đa cho mỗi lần.'**
  String get dtErrSlaHoursExceeded;

  /// No description provided for @dtErrSlaReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần nhập lý do gia hạn SLA.'**
  String get dtErrSlaReasonRequired;

  /// No description provided for @dtErrInvalidExtensionHours.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian gia hạn phải từ 1 giờ trở lên.'**
  String get dtErrInvalidExtensionHours;

  /// No description provided for @dtErrReportNotAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ KTV đang giữ phiếu mới trả được phiếu.'**
  String get dtErrReportNotAssigned;

  /// No description provided for @dtErrReportNotClaimed.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu đang ở hàng chờ, chưa có KTV nhận.'**
  String get dtErrReportNotClaimed;

  /// No description provided for @dtErrReleaseReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần nhập lý do trả phiếu.'**
  String get dtErrReleaseReasonRequired;

  /// No description provided for @dtErrReportAlreadyResolved.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu đã hoàn tất, không thao tác được nữa.'**
  String get dtErrReportAlreadyResolved;

  /// No description provided for @dtErrDroneReportRequired.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu này không phải phiếu sự cố drone.'**
  String get dtErrDroneReportRequired;

  /// No description provided for @dtErrJourneyForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ KTV đã tiếp nhận nhiệm vụ mới xem được camera của chuyến bay.'**
  String get dtErrJourneyForbidden;

  /// No description provided for @dtErrMissionNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Đơn này chưa có nhiệm vụ bay.'**
  String get dtErrMissionNotFound;

  /// No description provided for @dtErrIncidentNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy sự cố.'**
  String get dtErrIncidentNotFound;

  /// No description provided for @dtErrTechnicianRequired.
  ///
  /// In vi, this message translates to:
  /// **'Chức năng này chỉ dành cho KTV drone.'**
  String get dtErrTechnicianRequired;

  /// No description provided for @dtErrIncidentForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền xem sự cố này.'**
  String get dtErrIncidentForbidden;

  /// No description provided for @dtErrServerUnsupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ chức năng này.'**
  String get dtErrServerUnsupported;

  /// No description provided for @dtRdClaimBody.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận nhận phiếu RPT-{id} và chịu trách nhiệm cập nhật nhật ký xử lý.'**
  String dtRdClaimBody(Object id);

  /// No description provided for @dtRdTakeJob.
  ///
  /// In vi, this message translates to:
  /// **'Nhận việc'**
  String get dtRdTakeJob;

  /// No description provided for @dtRdLogUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật nhật ký xử lý'**
  String get dtRdLogUpdated;

  /// No description provided for @dtRdResolved.
  ///
  /// In vi, this message translates to:
  /// **'Đã nghiệm thu và hoàn tất sự cố Drone'**
  String get dtRdResolved;

  /// No description provided for @dtRdSlaExtended.
  ///
  /// In vi, this message translates to:
  /// **'Đã gia hạn SLA thêm {hours} giờ.'**
  String dtRdSlaExtended(Object hours);

  /// No description provided for @dtRdSlaExtendedUsed.
  ///
  /// In vi, this message translates to:
  /// **'Đã gia hạn SLA thêm {hours} giờ (đã dùng {used}/{max} lần).'**
  String dtRdSlaExtendedUsed(Object hours, Object used, Object max);

  /// No description provided for @dtRdReleased.
  ///
  /// In vi, this message translates to:
  /// **'Đã trả phiếu RPT-{id} về hàng chờ.'**
  String dtRdReleased(Object id);

  /// No description provided for @dtRdSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ chi tiết phiếu sự cố kỹ thuật Drone'**
  String get dtRdSubtitle;

  /// No description provided for @dtRdLoadPartial.
  ///
  /// In vi, this message translates to:
  /// **'Không tải đủ hồ sơ: {error}'**
  String dtRdLoadPartial(Object error);

  /// No description provided for @dtRdInfoSection.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin sự cố'**
  String get dtRdInfoSection;

  /// No description provided for @dtRdStation.
  ///
  /// In vi, this message translates to:
  /// **'Trạm/Kiosk'**
  String get dtRdStation;

  /// No description provided for @dtRdReporter.
  ///
  /// In vi, this message translates to:
  /// **'Người báo'**
  String get dtRdReporter;

  /// No description provided for @dtRdUserNumber.
  ///
  /// In vi, this message translates to:
  /// **'Người dùng #{id}'**
  String dtRdUserNumber(Object id);

  /// No description provided for @dtRdAssignee.
  ///
  /// In vi, this message translates to:
  /// **'KTV phụ trách'**
  String get dtRdAssignee;

  /// No description provided for @dtRdYouSuffix.
  ///
  /// In vi, this message translates to:
  /// **'{name} (bạn)'**
  String dtRdYouSuffix(Object name);

  /// No description provided for @dtRdNoAssignee.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có KTV nhận việc'**
  String get dtRdNoAssignee;

  /// No description provided for @dtRdYou.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get dtRdYou;

  /// No description provided for @dtRdTechNumber.
  ///
  /// In vi, this message translates to:
  /// **'KTV #{id}'**
  String dtRdTechNumber(Object id);

  /// No description provided for @dtRdSlaDue.
  ///
  /// In vi, this message translates to:
  /// **'Hạn SLA'**
  String get dtRdSlaDue;

  /// No description provided for @dtRdSlaOverdueSuffix.
  ///
  /// In vi, this message translates to:
  /// **'{date} · đã quá hạn'**
  String dtRdSlaOverdueSuffix(Object date);

  /// No description provided for @dtRdSlaExtensions.
  ///
  /// In vi, this message translates to:
  /// **'Gia hạn SLA'**
  String get dtRdSlaExtensions;

  /// No description provided for @dtRdExtendedCount.
  ///
  /// In vi, this message translates to:
  /// **'Đã gia hạn {used} lần'**
  String dtRdExtendedCount(Object used);

  /// No description provided for @dtRdExtendedCountMax.
  ///
  /// In vi, this message translates to:
  /// **'Đã gia hạn {used}/{max} lần'**
  String dtRdExtendedCountMax(Object used, Object max);

  /// No description provided for @dtRdCreatedAt.
  ///
  /// In vi, this message translates to:
  /// **'Tạo lúc'**
  String get dtRdCreatedAt;

  /// No description provided for @dtRdDescriptionSection.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả hiện trường'**
  String get dtRdDescriptionSection;

  /// No description provided for @dtRdNoDescription.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có mô tả chi tiết.'**
  String get dtRdNoDescription;

  /// No description provided for @dtRdPhotosSection.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hồ sơ theo giai đoạn'**
  String get dtRdPhotosSection;

  /// No description provided for @dtRdLogsSection.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký & lịch sử xử lý của KTV'**
  String get dtRdLogsSection;

  /// No description provided for @dtRdResolveButton.
  ///
  /// In vi, this message translates to:
  /// **'Nghiệm thu & hoàn tất sự cố'**
  String get dtRdResolveButton;

  /// No description provided for @dtRdExtendSlaCount.
  ///
  /// In vi, this message translates to:
  /// **'Gia hạn SLA ({used}/{max})'**
  String dtRdExtendSlaCount(Object used, Object max);

  /// No description provided for @dtRdExtendSla.
  ///
  /// In vi, this message translates to:
  /// **'Gia hạn SLA'**
  String get dtRdExtendSla;

  /// No description provided for @dtRdReleaseTicket.
  ///
  /// In vi, this message translates to:
  /// **'Trả lại phiếu'**
  String get dtRdReleaseTicket;

  /// No description provided for @dtRdNoLogs.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú xử lý. Mỗi bước kiểm tra hoặc sửa chữa sẽ được lưu tại đây.'**
  String get dtRdNoLogs;

  /// No description provided for @dtRdLogViewerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký Drone · {date}'**
  String dtRdLogViewerTitle(Object date);

  /// No description provided for @dtRdTechnician.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên'**
  String get dtRdTechnician;

  /// No description provided for @dtRdAddStep.
  ///
  /// In vi, this message translates to:
  /// **'Thêm bước xử lý / ảnh tiến độ'**
  String get dtRdAddStep;

  /// No description provided for @dtRdAddPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ảnh'**
  String get dtRdAddPhoto;

  /// No description provided for @dtRdPhotoHelper.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh kiểm tra hoặc tiến độ sửa chữa'**
  String get dtRdPhotoHelper;

  /// No description provided for @dtRdNoteHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập việc đã kiểm tra hoặc sửa chữa...'**
  String get dtRdNoteHint;

  /// No description provided for @dtRdSaveLog.
  ///
  /// In vi, this message translates to:
  /// **'Lưu nhật ký'**
  String get dtRdSaveLog;

  /// No description provided for @dtRdSlaUnsupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ gia hạn SLA cho phiếu drone.'**
  String get dtRdSlaUnsupported;

  /// No description provided for @dtRdExtendTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gia hạn SLA · RPT-{id}'**
  String dtRdExtendTitle(Object id);

  /// No description provided for @dtRdExtendIntroUsed.
  ///
  /// In vi, this message translates to:
  /// **'Đã gia hạn {used}/{max} lần. Mỗi lần gia hạn được ghi vào nhật ký phiếu.'**
  String dtRdExtendIntroUsed(Object used, Object max);

  /// No description provided for @dtRdExtendIntro.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi lần gia hạn được ghi vào nhật ký phiếu; số lần và số giờ tối đa theo cấu hình.'**
  String get dtRdExtendIntro;

  /// No description provided for @dtRdAddTime.
  ///
  /// In vi, this message translates to:
  /// **'Thêm thời gian'**
  String get dtRdAddTime;

  /// No description provided for @dtRdHours.
  ///
  /// In vi, this message translates to:
  /// **'{hours} giờ'**
  String dtRdHours(int hours);

  /// No description provided for @dtRdExtendReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do gia hạn *'**
  String get dtRdExtendReason;

  /// No description provided for @dtRdExtend.
  ///
  /// In vi, this message translates to:
  /// **'Gia hạn'**
  String get dtRdExtend;

  /// No description provided for @dtRdReleaseUnsupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ trả phiếu drone.'**
  String get dtRdReleaseUnsupported;

  /// No description provided for @dtRdReleaseTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trả lại phiếu RPT-{id}?'**
  String dtRdReleaseTitle(Object id);

  /// No description provided for @dtRdReleaseIntro.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu quay về hàng chờ để KTV khác nhận; bạn không còn phụ trách phiếu này.'**
  String get dtRdReleaseIntro;

  /// No description provided for @dtRdReleaseReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do trả phiếu *'**
  String get dtRdReleaseReason;

  /// No description provided for @dtRdRelease.
  ///
  /// In vi, this message translates to:
  /// **'Trả phiếu'**
  String get dtRdRelease;

  /// No description provided for @dtRdNeedResolutionPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chụp ít nhất 1 ảnh sau khi sửa xong để nghiệm thu.'**
  String get dtRdNeedResolutionPhoto;

  /// No description provided for @dtRdResolveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nghiệm thu sự cố Drone'**
  String get dtRdResolveTitle;

  /// No description provided for @dtRdResolveIntro.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ảnh tiến độ và ảnh sau khi khắc phục giống quy trình nghiệm thu sự cố tủ.'**
  String get dtRdResolveIntro;

  /// No description provided for @dtRdResolutionResult.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả khắc phục'**
  String get dtRdResolutionResult;

  /// No description provided for @dtRdResolutionHint.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả linh kiện hoặc thao tác đã xử lý...'**
  String get dtRdResolutionHint;

  /// No description provided for @dtRdProgressPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh trong quá trình sửa'**
  String get dtRdProgressPhotos;

  /// No description provided for @dtRdProgressPhotosHint.
  ///
  /// In vi, this message translates to:
  /// **'Không bắt buộc, dùng để ghi nhận thao tác kỹ thuật.'**
  String get dtRdProgressPhotosHint;

  /// No description provided for @dtRdResolutionPhotosRequired.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh sau khi sửa xong *'**
  String get dtRdResolutionPhotosRequired;

  /// No description provided for @dtRdResolutionPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh sau khi sửa xong'**
  String get dtRdResolutionPhotos;

  /// No description provided for @dtRdResolutionPhotosRequiredHint.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc ít nhất 1 ảnh để nghiệm thu.'**
  String get dtRdResolutionPhotosRequiredHint;

  /// No description provided for @dtRdResolutionPhotosOptionalHint.
  ///
  /// In vi, this message translates to:
  /// **'Không bắt buộc, dùng để lưu ảnh nghiệm thu.'**
  String get dtRdResolutionPhotosOptionalHint;

  /// No description provided for @dtRdConfirmResolve.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận hoàn tất'**
  String get dtRdConfirmResolve;

  /// No description provided for @dtPqNoteRequiredForReason.
  ///
  /// In vi, this message translates to:
  /// **'Cần nhập ghi chú cho lý do này'**
  String get dtPqNoteRequiredForReason;

  /// No description provided for @dtPqDeclineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối lời mời lấy hàng?'**
  String get dtPqDeclineTitle;

  /// No description provided for @dtPqDeclineBody.
  ///
  /// In vi, this message translates to:
  /// **'Đơn {order} sẽ được mời người khác và bạn không được mời lại đơn này trong một thời gian.'**
  String dtPqDeclineBody(Object order);

  /// No description provided for @dtPqDecline.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối'**
  String get dtPqDecline;

  /// No description provided for @dtPqDeclined.
  ///
  /// In vi, this message translates to:
  /// **'Đã từ chối · hệ thống mời người khác'**
  String get dtPqDeclined;

  /// No description provided for @dtPqConfirmPickupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã lấy hàng'**
  String get dtPqConfirmPickupTitle;

  /// No description provided for @dtPqDeclaredParcelAsk.
  ///
  /// In vi, this message translates to:
  /// **'Kiện khai báo: {summary}.\nNhờ người gửi đọc mã lấy hàng trong đơn của họ.'**
  String dtPqDeclaredParcelAsk(Object summary);

  /// No description provided for @dtPqPickupCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã lấy hàng (6 số)'**
  String get dtPqPickupCode;

  /// No description provided for @dtPqParcelMatches.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đúng khai báo (loại hàng, kích thước, khối lượng) và không có hàng cấm bay.'**
  String get dtPqParcelMatches;

  /// No description provided for @dtPqPhotoRequired.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh kiện tại điểm lấy là bắt buộc.'**
  String get dtPqPhotoRequired;

  /// No description provided for @dtPqCameraFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được máy ảnh. Kiểm tra quyền camera.'**
  String get dtPqCameraFailed;

  /// No description provided for @dtPqTakePhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh kiện'**
  String get dtPqTakePhoto;

  /// No description provided for @dtPqPhotoHint.
  ///
  /// In vi, this message translates to:
  /// **'Chụp rõ toàn bộ kiện trước khi xác nhận đã lấy.'**
  String get dtPqPhotoHint;

  /// No description provided for @dtPqEnterSixDigits.
  ///
  /// In vi, this message translates to:
  /// **'Nhập đủ 6 chữ số'**
  String get dtPqEnterSixDigits;

  /// No description provided for @dtPqConfirmMatchOrFail.
  ///
  /// In vi, this message translates to:
  /// **'Cần xác nhận kiện đúng khai báo, hoặc báo không lấy được'**
  String get dtPqConfirmMatchOrFail;

  /// No description provided for @dtPqNeedPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Cần chụp ảnh kiện trước khi xác nhận'**
  String get dtPqNeedPhoto;

  /// No description provided for @dtPqUploadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được ảnh kiện lên. Thử lại.'**
  String get dtPqUploadFailed;

  /// No description provided for @dtPqNoGps.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lấy được vị trí GPS hiện tại. Bật định vị rồi thử lại.'**
  String get dtPqNoGps;

  /// No description provided for @dtPqPickedUp.
  ///
  /// In vi, this message translates to:
  /// **'Đã lấy hàng'**
  String get dtPqPickedUp;

  /// No description provided for @dtPqPickedUpDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã lấy hàng và lưu ảnh kiện. Mang kiện tới drone được phân công và nạp trực tiếp; không bỏ vào ô tủ bay.'**
  String get dtPqPickedUpDone;

  /// No description provided for @dtPqFailPickupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không lấy được hàng'**
  String get dtPqFailPickupTitle;

  /// No description provided for @dtPqFailPickupIntro.
  ///
  /// In vi, this message translates to:
  /// **'Đơn sẽ kết thúc \"giao không hoàn tất\" và người gửi được hoàn tiền. Không hoàn tác được.'**
  String get dtPqFailPickupIntro;

  /// No description provided for @dtPqFailPickupDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã báo không lấy được hàng · người gửi được hoàn tiền'**
  String get dtPqFailPickupDone;

  /// No description provided for @dtPqExpired.
  ///
  /// In vi, this message translates to:
  /// **'đã hết hạn'**
  String get dtPqExpired;

  /// No description provided for @dtPqTimeLeft.
  ///
  /// In vi, this message translates to:
  /// **'còn {time}'**
  String dtPqTimeLeft(Object time);

  /// No description provided for @dtPqSecOffers.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời lấy hàng ({count})'**
  String dtPqSecOffers(Object count);

  /// No description provided for @dtPqSecAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Đang đi lấy hàng ({count})'**
  String dtPqSecAccepted(Object count);

  /// No description provided for @dtPqSecCarrying.
  ///
  /// In vi, this message translates to:
  /// **'Đã lấy hàng · chờ nạp trực tiếp lên drone ({count})'**
  String dtPqSecCarrying(Object count);

  /// No description provided for @dtPqOffersWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} lời mời đang chờ bạn trả lời.'**
  String dtPqOffersWaiting(int count);

  /// No description provided for @dtPqNeedShift.
  ///
  /// In vi, this message translates to:
  /// **'Bấm \"Vào ca\" ở thẻ Ca trực phía trên để nhận việc lấy hàng — hệ thống mời ngay đơn đang chờ gần bạn.'**
  String get dtPqNeedShift;

  /// No description provided for @dtPqBusy.
  ///
  /// In vi, this message translates to:
  /// **'Đang nhận việc · đang bận một việc nên chưa được mời thêm.'**
  String get dtPqBusy;

  /// No description provided for @dtPqFree.
  ///
  /// In vi, this message translates to:
  /// **'Đang nhận việc · rảnh, sẽ được mời khi có đơn gần bạn.'**
  String get dtPqFree;

  /// No description provided for @dtPqFreeWithLocation.
  ///
  /// In vi, this message translates to:
  /// **'Đang nhận việc · rảnh, sẽ được mời khi có đơn gần bạn · vị trí lúc {time}.'**
  String dtPqFreeWithLocation(Object time);

  /// No description provided for @dtPqOnDutyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang trong ca · nhận việc lấy hàng'**
  String get dtPqOnDutyTitle;

  /// No description provided for @dtPqOffDutyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa vào ca · chưa nhận việc lấy hàng'**
  String get dtPqOffDutyTitle;

  /// No description provided for @dtPqPickupAt.
  ///
  /// In vi, this message translates to:
  /// **'Lấy tại: {address}'**
  String dtPqPickupAt(Object address);

  /// No description provided for @dtPqDistanceParcel.
  ///
  /// In vi, this message translates to:
  /// **'Cách bạn {distance} · kiện {summary}'**
  String dtPqDistanceParcel(Object distance, Object summary);

  /// No description provided for @dtPqReplyIn.
  ///
  /// In vi, this message translates to:
  /// **'Trả lời {countdown}'**
  String dtPqReplyIn(Object countdown);

  /// No description provided for @dtPqAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận. Tới điểm lấy hàng và hỏi mã lấy hàng của người gửi.'**
  String get dtPqAccepted;

  /// No description provided for @dtPqAcceptPickup.
  ///
  /// In vi, this message translates to:
  /// **'Nhận lấy hàng'**
  String get dtPqAcceptPickup;

  /// No description provided for @dtPqInstructions.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ dẫn: {note}'**
  String dtPqInstructions(Object note);

  /// No description provided for @dtPqDeclaredParcel.
  ///
  /// In vi, this message translates to:
  /// **'Kiện khai báo: {summary}'**
  String dtPqDeclaredParcel(Object summary);

  /// No description provided for @dtPqDirections.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đường'**
  String get dtPqDirections;

  /// No description provided for @dtPqNoLocation.
  ///
  /// In vi, this message translates to:
  /// **'Điểm này chưa có toạ độ hoặc địa chỉ để chỉ đường.'**
  String get dtPqNoLocation;

  /// No description provided for @dtPqCantPickUp.
  ///
  /// In vi, this message translates to:
  /// **'Không lấy được'**
  String get dtPqCantPickUp;

  /// No description provided for @dtPqSendingLockerNumber.
  ///
  /// In vi, this message translates to:
  /// **'Tủ gửi #{id}'**
  String dtPqSendingLockerNumber(Object id);

  /// No description provided for @dtPqBringToDrone.
  ///
  /// In vi, this message translates to:
  /// **'Mang kiện tới drone tại: {locker}'**
  String dtPqBringToDrone(Object locker);

  /// No description provided for @dtPqDirectionsToDrone.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đường tới drone'**
  String get dtPqDirectionsToDrone;

  /// No description provided for @dtRtlRequested.
  ///
  /// In vi, this message translates to:
  /// **'Đã yêu cầu drone quay về (RTL)'**
  String get dtRtlRequested;

  /// No description provided for @dtRtlAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã nhận lệnh RTL'**
  String get dtRtlAccepted;

  /// No description provided for @dtRtlReturning.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang bay về trạm'**
  String get dtRtlReturning;

  /// No description provided for @dtRtlCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã về trạm'**
  String get dtRtlCompleted;

  /// No description provided for @dtRtlFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chờ KTV đưa drone về trạm'**
  String get dtRtlFailed;

  /// No description provided for @dtRtlManual.
  ///
  /// In vi, this message translates to:
  /// **'Chờ KTV đưa drone về trạm'**
  String get dtRtlManual;

  /// No description provided for @dtConfirmReturnAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận drone đã về trạm'**
  String get dtConfirmReturnAction;

  /// No description provided for @dtConfirmReturnHint.
  ///
  /// In vi, this message translates to:
  /// **'Đưa drone về trạm rồi bấm xác nhận. Sau đó hệ thống mới tạo phiếu kiểm tra an toàn drone sau sự cố rơi kiện.'**
  String get dtConfirmReturnHint;

  /// No description provided for @dtConfirmReturnTitle.
  ///
  /// In vi, this message translates to:
  /// **'Drone {drone} đã về trạm?'**
  String dtConfirmReturnTitle(Object drone);

  /// No description provided for @dtConfirmReturnBody.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xác nhận khi drone đã đáp an toàn tại trạm. Sau khi xác nhận, phiếu kiểm tra an toàn drone sau sự cố rơi kiện sẽ được tạo.'**
  String get dtConfirmReturnBody;

  /// No description provided for @dtConfirmReturnDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận drone về trạm — đã tạo phiếu kiểm tra an toàn drone.'**
  String get dtConfirmReturnDone;

  /// No description provided for @dtIncidentNumber.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố #{id}'**
  String dtIncidentNumber(Object id);

  /// No description provided for @dtIncDroneStatus.
  ///
  /// In vi, this message translates to:
  /// **'Drone {drone} · {status}'**
  String dtIncDroneStatus(Object drone, Object status);

  /// No description provided for @dtIncReturn.
  ///
  /// In vi, this message translates to:
  /// **'Quay về: {status}'**
  String dtIncReturn(Object status);

  /// No description provided for @dtIncReportedAt.
  ///
  /// In vi, this message translates to:
  /// **'Báo lúc {time}'**
  String dtIncReportedAt(Object time);

  /// No description provided for @dtIncDetailUnsupported.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ chưa hỗ trợ xem chi tiết sự cố.'**
  String get dtIncDetailUnsupported;

  /// No description provided for @dtIncSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố rơi kiện {code}'**
  String dtIncSheetTitle(Object code);

  /// No description provided for @dtIncStatusRow.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái'**
  String get dtIncStatusRow;

  /// No description provided for @dtIncReturnRow.
  ///
  /// In vi, this message translates to:
  /// **'Quay về'**
  String get dtIncReturnRow;

  /// No description provided for @dtIncParcelRow.
  ///
  /// In vi, this message translates to:
  /// **'Kiện hàng'**
  String get dtIncParcelRow;

  /// No description provided for @dtIncRecoveryRow.
  ///
  /// In vi, this message translates to:
  /// **'Thu hồi kiện'**
  String get dtIncRecoveryRow;

  /// No description provided for @dtIncDescriptionRow.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả'**
  String get dtIncDescriptionRow;

  /// No description provided for @dtIncDropLocationRow.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí báo rơi'**
  String get dtIncDropLocationRow;

  /// No description provided for @dtIncTelemetryStale.
  ///
  /// In vi, this message translates to:
  /// **' (telemetry cũ)'**
  String get dtIncTelemetryStale;

  /// No description provided for @dtIncNoCoordinates.
  ///
  /// In vi, this message translates to:
  /// **'Không có toạ độ'**
  String get dtIncNoCoordinates;

  /// No description provided for @dtIncRecoveryStationRow.
  ///
  /// In vi, this message translates to:
  /// **'Trạm nhận kiện'**
  String get dtIncRecoveryStationRow;

  /// No description provided for @dtIncWaitingDrone.
  ///
  /// In vi, this message translates to:
  /// **' (đang chờ drone)'**
  String get dtIncWaitingDrone;

  /// No description provided for @dtIncRecoveryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thu hồi sự cố {code}'**
  String dtIncRecoveryTitle(Object code);

  /// No description provided for @dtIncOpenRecovery.
  ///
  /// In vi, this message translates to:
  /// **'Mở nhiệm vụ tìm kiếm & thu hồi kiện'**
  String get dtIncOpenRecovery;

  /// No description provided for @dtIncTimeline.
  ///
  /// In vi, this message translates to:
  /// **'Dòng thời gian'**
  String get dtIncTimeline;

  /// No description provided for @dtCamTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giám sát camera trực tiếp'**
  String get dtCamTitle;

  /// No description provided for @dtCamGatewayUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Camera gateway chưa khả dụng. Có thể báo sự cố thủ công và chụp ảnh thật.'**
  String get dtCamGatewayUnavailable;

  /// No description provided for @dtCamBattery.
  ///
  /// In vi, this message translates to:
  /// **'Pin'**
  String get dtCamBattery;

  /// No description provided for @dtCamFlightMode.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ bay'**
  String get dtCamFlightMode;

  /// No description provided for @dtCamAltitude.
  ///
  /// In vi, this message translates to:
  /// **'Độ cao'**
  String get dtCamAltitude;

  /// No description provided for @dtCamArucoHeight.
  ///
  /// In vi, this message translates to:
  /// **'Độ cao tới mã ArUco'**
  String get dtCamArucoHeight;

  /// No description provided for @dtCamArucoReleaseAt.
  ///
  /// In vi, this message translates to:
  /// **'nhả hàng khi ≤ {max} m'**
  String dtCamArucoReleaseAt(Object max);

  /// No description provided for @dtCamArucoOk.
  ///
  /// In vi, this message translates to:
  /// **'Đủ thấp — drone được nhả hàng'**
  String get dtCamArucoOk;

  /// No description provided for @dtCamArucoTooHigh.
  ///
  /// In vi, this message translates to:
  /// **'Còn cao — hạ thêm {delta} m'**
  String dtCamArucoTooHigh(Object delta);

  /// No description provided for @dtCamArucoNotVisible.
  ///
  /// In vi, this message translates to:
  /// **'Camera chưa thấy mã ArUco'**
  String get dtCamArucoNotVisible;

  /// No description provided for @dtCamArucoOtherMarker.
  ///
  /// In vi, this message translates to:
  /// **'Không phải mã ô đích #{id}'**
  String dtCamArucoOtherMarker(Object id);

  /// No description provided for @dtCamArucoDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Đã tắt điều kiện độ cao nhả hàng'**
  String get dtCamArucoDisabled;

  /// No description provided for @dtCamArucoNoData.
  ///
  /// In vi, this message translates to:
  /// **'Pi drone chưa gửi độ cao tới mã ArUco'**
  String get dtCamArucoNoData;

  /// No description provided for @dtCamSpeed.
  ///
  /// In vi, this message translates to:
  /// **'Tốc độ'**
  String get dtCamSpeed;

  /// No description provided for @dtCamHeading.
  ///
  /// In vi, this message translates to:
  /// **'Hướng'**
  String get dtCamHeading;

  /// No description provided for @dtCamMeasuredAt.
  ///
  /// In vi, this message translates to:
  /// **'Số đo lúc'**
  String get dtCamMeasuredAt;

  /// No description provided for @dtCamReportDrop.
  ///
  /// In vi, this message translates to:
  /// **'Báo rơi kiện'**
  String get dtCamReportDrop;

  /// No description provided for @dtCamNoData.
  ///
  /// In vi, this message translates to:
  /// **'Không có dữ liệu'**
  String get dtCamNoData;

  /// No description provided for @dtCamNoTelemetry.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nhận telemetry'**
  String get dtCamNoTelemetry;

  /// No description provided for @dtCamOnline.
  ///
  /// In vi, this message translates to:
  /// **'Trực tuyến'**
  String get dtCamOnline;

  /// No description provided for @dtCamStale.
  ///
  /// In vi, this message translates to:
  /// **'Cũ / mất kết nối'**
  String get dtCamStale;

  /// No description provided for @dtCamSatellites.
  ///
  /// In vi, this message translates to:
  /// **'{count} vệ tinh'**
  String dtCamSatellites(Object count);

  /// No description provided for @dtCamNoFix.
  ///
  /// In vi, this message translates to:
  /// **'chưa có fix'**
  String get dtCamNoFix;

  /// No description provided for @dtCamConfirmDropTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận báo rơi kiện'**
  String get dtCamConfirmDropTitle;

  /// No description provided for @dtCamDropWarning.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác này dừng luồng giao hiện tại. RTL chỉ được yêu cầu khi telemetry và điều kiện an toàn hợp lệ.'**
  String get dtCamDropWarning;

  /// No description provided for @dtCamObservation.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả quan sát *'**
  String get dtCamObservation;

  /// No description provided for @dtCamPhotoLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh camera / hiện trường'**
  String get dtCamPhotoLabel;

  /// No description provided for @dtCamPhotoHelper.
  ///
  /// In vi, this message translates to:
  /// **'Không bắt buộc khi camera mất kết nối; không dùng ảnh giả.'**
  String get dtCamPhotoHelper;

  /// No description provided for @dtCamEnterObservation.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mô tả điều bạn quan sát được.'**
  String get dtCamEnterObservation;

  /// No description provided for @dtCamHandledElsewhere.
  ///
  /// In vi, this message translates to:
  /// **'Chuyến bay này đã được báo rơi kiện (hoặc đã dừng) từ nơi khác. Theo dõi ở mục \"Sự cố rơi kiện\" trong tab Điều phối.'**
  String get dtCamHandledElsewhere;

  /// No description provided for @dtCamDropCreated.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo sự cố rơi kiện và dừng luồng giao. Theo dõi tiếp ở mục \"Sự cố rơi kiện\" trong tab Điều phối.'**
  String get dtCamDropCreated;

  /// No description provided for @dtCamOrder.
  ///
  /// In vi, this message translates to:
  /// **'Đơn'**
  String get dtCamOrder;

  /// No description provided for @dtCamNoDataYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu'**
  String get dtCamNoDataYet;

  /// No description provided for @dtCamJourneyStage.
  ///
  /// In vi, this message translates to:
  /// **'Chặng bay'**
  String get dtCamJourneyStage;

  /// No description provided for @dtCamStaleNotConnected.
  ///
  /// In vi, this message translates to:
  /// **'Cũ / chưa kết nối'**
  String get dtCamStaleNotConnected;

  /// No description provided for @dtCamSavedLocation.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí lưu vào phiếu'**
  String get dtCamSavedLocation;

  /// No description provided for @dtCamSimulated.
  ///
  /// In vi, this message translates to:
  /// **' · Mô phỏng FPT HCM'**
  String get dtCamSimulated;

  /// No description provided for @dtCamEstimatedLocation.
  ///
  /// In vi, this message translates to:
  /// **'Ước theo tuyến bay (chưa có GPS tin cậy)'**
  String get dtCamEstimatedLocation;

  /// No description provided for @dtCamAutoRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu tự ghi vào phiếu'**
  String get dtCamAutoRecorded;

  /// No description provided for @dtCamOfflineHint.
  ///
  /// In vi, this message translates to:
  /// **'Telemetry không trực tuyến: phiếu lưu vị trí ước theo tuyến bay, KTV thu hồi xác nhận toạ độ thật tại hiện trường.'**
  String get dtCamOfflineHint;

  /// No description provided for @dtCamLive.
  ///
  /// In vi, this message translates to:
  /// **'Đang trực tiếp'**
  String get dtCamLive;

  /// No description provided for @dtCamUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chưa khả dụng'**
  String get dtCamUnavailable;

  /// No description provided for @dtCamError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi kết nối'**
  String get dtCamError;

  /// No description provided for @dtCamConnecting.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối'**
  String get dtCamConnecting;

  /// No description provided for @dtCamStageLaunching.
  ///
  /// In vi, this message translates to:
  /// **'Đang khởi phóng'**
  String get dtCamStageLaunching;

  /// No description provided for @dtCamStageDeparted.
  ///
  /// In vi, this message translates to:
  /// **'Đã rời trạm'**
  String get dtCamStageDeparted;

  /// No description provided for @dtCamStageEnRoute.
  ///
  /// In vi, this message translates to:
  /// **'Đang bay tới tủ nhận'**
  String get dtCamStageEnRoute;

  /// No description provided for @dtCamStageApproaching.
  ///
  /// In vi, this message translates to:
  /// **'Đang tiếp cận tủ nhận'**
  String get dtCamStageApproaching;

  /// No description provided for @dtCamStageArrived.
  ///
  /// In vi, this message translates to:
  /// **'Đã đến tủ nhận'**
  String get dtCamStageArrived;

  /// No description provided for @dtMavTakeoff.
  ///
  /// In vi, this message translates to:
  /// **'Cất cánh'**
  String get dtMavTakeoff;

  /// No description provided for @dtMavWaypoint.
  ///
  /// In vi, this message translates to:
  /// **'Bay tới điểm'**
  String get dtMavWaypoint;

  /// No description provided for @dtMavLoiterTime.
  ///
  /// In vi, this message translates to:
  /// **'Bay vòng (thời gian)'**
  String get dtMavLoiterTime;

  /// No description provided for @dtMavLoiterTurns.
  ///
  /// In vi, this message translates to:
  /// **'Bay vòng (số vòng)'**
  String get dtMavLoiterTurns;

  /// No description provided for @dtMavLoiterUnlim.
  ///
  /// In vi, this message translates to:
  /// **'Bay vòng vô hạn'**
  String get dtMavLoiterUnlim;

  /// No description provided for @dtMavRtl.
  ///
  /// In vi, this message translates to:
  /// **'Về điểm xuất phát (RTL)'**
  String get dtMavRtl;

  /// No description provided for @dtMavLand.
  ///
  /// In vi, this message translates to:
  /// **'Hạ cánh'**
  String get dtMavLand;

  /// No description provided for @dtMavChangeSpeed.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tốc độ bay'**
  String get dtMavChangeSpeed;

  /// No description provided for @dtMavHoldAtPoint.
  ///
  /// In vi, this message translates to:
  /// **'Giữ tại điểm'**
  String get dtMavHoldAtPoint;

  /// No description provided for @dtMavDuration.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get dtMavDuration;

  /// No description provided for @dtMavTurns.
  ///
  /// In vi, this message translates to:
  /// **'Số vòng'**
  String get dtMavTurns;

  /// No description provided for @dtMavSpeed.
  ///
  /// In vi, this message translates to:
  /// **'Tốc độ'**
  String get dtMavSpeed;

  /// No description provided for @dtMavSeconds.
  ///
  /// In vi, this message translates to:
  /// **'giây'**
  String get dtMavSeconds;

  /// No description provided for @dtMavTurnsUnit.
  ///
  /// In vi, this message translates to:
  /// **'vòng'**
  String get dtMavTurnsUnit;

  /// No description provided for @dtFcConfirmArm.
  ///
  /// In vi, this message translates to:
  /// **'Arm động cơ? Cánh quạt sẽ quay.'**
  String get dtFcConfirmArm;

  /// No description provided for @dtFcConfirmDisarm.
  ///
  /// In vi, this message translates to:
  /// **'Disarm động cơ? Nếu drone đang bay, drone sẽ rơi.'**
  String get dtFcConfirmDisarm;

  /// No description provided for @dtFcConfirmRtl.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sang RTL: drone tự bay về điểm xuất phát?'**
  String get dtFcConfirmRtl;

  /// No description provided for @dtFcConfirmLoiter.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sang LOITER: drone giữ nguyên vị trí?'**
  String get dtFcConfirmLoiter;

  /// No description provided for @dtFcConfirmGuided.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sang GUIDED: drone nhận lệnh điều khiển từ ứng dụng?'**
  String get dtFcConfirmGuided;

  /// No description provided for @dtFcConfirmAuto.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sang AUTO: drone chạy mission đã nạp?'**
  String get dtFcConfirmAuto;

  /// No description provided for @dtFcConfirmTakeoff.
  ///
  /// In vi, this message translates to:
  /// **'Cất cánh tới độ cao đã nhập?'**
  String get dtFcConfirmTakeoff;

  /// No description provided for @dtFcNotConnected.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối flight controller.'**
  String get dtFcNotConnected;

  /// No description provided for @dtFcPeerUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa biết địa chỉ drone — chờ drone gửi gói tin đầu tiên.'**
  String get dtFcPeerUnknown;

  /// No description provided for @dtFcNoHeartbeat.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nhận heartbeat từ drone.'**
  String get dtFcNoHeartbeat;

  /// No description provided for @dtFcHeartbeatLost.
  ///
  /// In vi, this message translates to:
  /// **'Mất heartbeat từ drone (quá 3 giây).'**
  String get dtFcHeartbeatLost;

  /// No description provided for @dtFcMissionLocked.
  ///
  /// In vi, this message translates to:
  /// **'Drone bạn phụ trách đang có nhiệm vụ giao hàng — lệnh tay đang bị khoá.'**
  String get dtFcMissionLocked;

  /// No description provided for @dtFcPending.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ drone phản hồi lệnh trước.'**
  String get dtFcPending;

  /// No description provided for @dtFcAlreadyArmed.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã ARM.'**
  String get dtFcAlreadyArmed;

  /// No description provided for @dtFcNotArmed.
  ///
  /// In vi, this message translates to:
  /// **'Drone chưa ARM.'**
  String get dtFcNotArmed;

  /// No description provided for @dtFcTakeoffNeedsArm.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ cất cánh khi drone đã ARM.'**
  String get dtFcTakeoffNeedsArm;

  /// No description provided for @dtFcTakeoffNeedsGuided.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ cất cánh ở chế độ GUIDED (hiện tại: {mode}).'**
  String dtFcTakeoffNeedsGuided(Object mode);

  /// No description provided for @dtFcEnterAltitude.
  ///
  /// In vi, this message translates to:
  /// **'Nhập độ cao (m).'**
  String get dtFcEnterAltitude;

  /// No description provided for @dtFcMinAltitude.
  ///
  /// In vi, this message translates to:
  /// **'Độ cao tối thiểu {value} m.'**
  String dtFcMinAltitude(Object value);

  /// No description provided for @dtFcMaxAltitude.
  ///
  /// In vi, this message translates to:
  /// **'Độ cao tối đa {value} m.'**
  String dtFcMaxAltitude(Object value);

  /// No description provided for @dtFcResultAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận (ACCEPTED)'**
  String get dtFcResultAccepted;

  /// No description provided for @dtFcResultTempRejected.
  ///
  /// In vi, this message translates to:
  /// **'Tạm từ chối (TEMPORARILY_REJECTED)'**
  String get dtFcResultTempRejected;

  /// No description provided for @dtFcResultDenied.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối (DENIED)'**
  String get dtFcResultDenied;

  /// No description provided for @dtFcResultUnsupported.
  ///
  /// In vi, this message translates to:
  /// **'Không hỗ trợ (UNSUPPORTED)'**
  String get dtFcResultUnsupported;

  /// No description provided for @dtFcResultFailed.
  ///
  /// In vi, this message translates to:
  /// **'Thất bại (FAILED)'**
  String get dtFcResultFailed;

  /// No description provided for @dtFcResultInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang thực hiện (IN_PROGRESS)'**
  String get dtFcResultInProgress;

  /// No description provided for @dtFcResultCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã huỷ (CANCELLED)'**
  String get dtFcResultCancelled;

  /// No description provided for @dtFcResultCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã kết quả {code}'**
  String dtFcResultCode(Object code);

  /// No description provided for @dtFcLinkClosed.
  ///
  /// In vi, this message translates to:
  /// **'Link đã đóng.'**
  String get dtFcLinkClosed;

  /// No description provided for @dtFcDone.
  ///
  /// In vi, this message translates to:
  /// **'{command}: drone đã thực hiện'**
  String dtFcDone(Object command);

  /// No description provided for @dtFcSwitched.
  ///
  /// In vi, this message translates to:
  /// **'{command}: drone đã chuyển sang {mode}'**
  String dtFcSwitched(Object command, Object mode);

  /// No description provided for @dtFcTimeout.
  ///
  /// In vi, this message translates to:
  /// **'{command}: hết giờ — không nhận được phản hồi từ drone'**
  String dtFcTimeout(Object command);

  /// No description provided for @dtFcSent.
  ///
  /// In vi, this message translates to:
  /// **'{command}: đã gửi, đang chờ drone phản hồi…'**
  String dtFcSent(Object command);

  /// No description provided for @dtFdBusyDrone.
  ///
  /// In vi, this message translates to:
  /// **'{drone} (đơn {order})'**
  String dtFdBusyDrone(Object drone, Object order);

  /// No description provided for @dtFdMissionCheckFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không kiểm tra được nhiệm vụ của drone bạn phụ trách ({error}). Chỉ gửi lệnh khi chắc chắn kết nối này không phải drone đang giao hàng.'**
  String dtFdMissionCheckFailed(Object error);

  /// No description provided for @dtFdUnlockTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mở khoá lệnh tay?'**
  String get dtFdUnlockTitle;

  /// No description provided for @dtFdUnlockBody.
  ///
  /// In vi, this message translates to:
  /// **'Drone bạn phụ trách đang có nhiệm vụ giao hàng: {drones}.\n\nChỉ mở khoá khi chắc chắn kết nối hiện tại là SITL hoặc một drone khác, KHÔNG phải drone đang giao hàng.'**
  String dtFdUnlockBody(Object drones);

  /// No description provided for @dtFdKeepLocked.
  ///
  /// In vi, this message translates to:
  /// **'Giữ khoá'**
  String get dtFdKeepLocked;

  /// No description provided for @dtFdConfirmUnlock.
  ///
  /// In vi, this message translates to:
  /// **'Tôi xác nhận, mở khoá'**
  String get dtFdConfirmUnlock;

  /// No description provided for @dtFdConnectTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối flight controller'**
  String get dtFdConnectTitle;

  /// No description provided for @dtFdConnectSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'MAVLink qua UDP/TCP — tương thích ArduPilot/PX4 thật và SITL.'**
  String get dtFdConnectSubtitle;

  /// No description provided for @dtFdDroneAddressUdp.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ drone (để trống = chờ drone gửi tới)'**
  String get dtFdDroneAddressUdp;

  /// No description provided for @dtFdDroneAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ drone'**
  String get dtFdDroneAddress;

  /// No description provided for @dtFdAddressHintUdp.
  ///
  /// In vi, this message translates to:
  /// **'192.168.4.1 hoặc trống'**
  String get dtFdAddressHintUdp;

  /// No description provided for @dtFdPort.
  ///
  /// In vi, this message translates to:
  /// **'Cổng'**
  String get dtFdPort;

  /// No description provided for @dtFdLocalPort.
  ///
  /// In vi, this message translates to:
  /// **'Cổng local'**
  String get dtFdLocalPort;

  /// No description provided for @dtFdConnect.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối'**
  String get dtFdConnect;

  /// No description provided for @dtFdReceiving.
  ///
  /// In vi, this message translates to:
  /// **'Đang nhận telemetry'**
  String get dtFdReceiving;

  /// No description provided for @dtFdLinkedWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Đã nối · chờ dữ liệu'**
  String get dtFdLinkedWaiting;

  /// No description provided for @dtFdConnecting.
  ///
  /// In vi, this message translates to:
  /// **'Đang kết nối...'**
  String get dtFdConnecting;

  /// No description provided for @dtFdConnectionError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi kết nối'**
  String get dtFdConnectionError;

  /// No description provided for @dtFdDisconnected.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kết nối'**
  String get dtFdDisconnected;

  /// No description provided for @dtFdSitlOnlyBanner.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ dùng với SITL hoặc kênh điều khiển riêng — hệ thống không điều khiển drone'**
  String get dtFdSitlOnlyBanner;

  /// No description provided for @dtFdAltRel.
  ///
  /// In vi, this message translates to:
  /// **'Cao (rel)'**
  String get dtFdAltRel;

  /// No description provided for @dtFdGroundSpeed.
  ///
  /// In vi, this message translates to:
  /// **'Tốc độ đất'**
  String get dtFdGroundSpeed;

  /// No description provided for @dtFdClimb.
  ///
  /// In vi, this message translates to:
  /// **'Leo/xuống'**
  String get dtFdClimb;

  /// No description provided for @dtFdHeading.
  ///
  /// In vi, this message translates to:
  /// **'Hướng'**
  String get dtFdHeading;

  /// No description provided for @dtFdBattery.
  ///
  /// In vi, this message translates to:
  /// **'Pin'**
  String get dtFdBattery;

  /// No description provided for @dtFdConflictAcknowledged.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo: drone bạn phụ trách đang giao hàng ({drones}). Bạn đã xác nhận kết nối này không phải drone đó.'**
  String dtFdConflictAcknowledged(Object drones);

  /// No description provided for @dtFdConflictLocked.
  ///
  /// In vi, this message translates to:
  /// **'Drone bạn phụ trách đang có nhiệm vụ giao hàng ({drones}). Lệnh tay bị khoá để không can thiệp chuyến bay.'**
  String dtFdConflictLocked(Object drones);

  /// No description provided for @dtFdNotThatDrone.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối này không phải drone đó'**
  String get dtFdNotThatDrone;

  /// No description provided for @dtFdSendCommandTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lệnh {command}?'**
  String dtFdSendCommandTitle(Object command);

  /// No description provided for @dtFdSendCommandBody.
  ///
  /// In vi, this message translates to:
  /// **'{message}\n\nChỉ gửi khi đang kết nối SITL hoặc kênh điều khiển riêng của đội bay.'**
  String dtFdSendCommandBody(Object message);

  /// No description provided for @dtFdSendCommand.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lệnh'**
  String get dtFdSendCommand;

  /// No description provided for @dtFdNotSent.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi {command}: {reason}'**
  String dtFdNotSent(Object command, Object reason);

  /// No description provided for @dtFdTakeoffTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận cất cánh (GUIDED)'**
  String get dtFdTakeoffTitle;

  /// No description provided for @dtFdTakeoffBody.
  ///
  /// In vi, this message translates to:
  /// **'Drone đã ARM và ở chế độ GUIDED. Nhập độ cao cất cánh ({min}–{max} m):'**
  String dtFdTakeoffBody(Object min, Object max);

  /// No description provided for @dtFdTakeoff.
  ///
  /// In vi, this message translates to:
  /// **'Cất cánh'**
  String get dtFdTakeoff;

  /// No description provided for @dtMpTapToMovePoint.
  ///
  /// In vi, this message translates to:
  /// **'Chạm lên bản đồ để đặt lại vị trí điểm {index}.'**
  String dtMpTapToMovePoint(Object index);

  /// No description provided for @dtMpRenameTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tên kế hoạch bay'**
  String get dtMpRenameTitle;

  /// No description provided for @dtMpRenameHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Tuần tra khu A'**
  String get dtMpRenameHint;

  /// No description provided for @dtMpSettingsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt kế hoạch'**
  String get dtMpSettingsTitle;

  /// No description provided for @dtMpDefaultAltitude.
  ///
  /// In vi, this message translates to:
  /// **'Độ cao mặc định cho điểm mới (m)'**
  String get dtMpDefaultAltitude;

  /// No description provided for @dtMpCruiseSpeed.
  ///
  /// In vi, this message translates to:
  /// **'Tốc độ bay ước tính (m/s)'**
  String get dtMpCruiseSpeed;

  /// No description provided for @dtMpApply.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng'**
  String get dtMpApply;

  /// No description provided for @dtMpSavedToLibrary.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu \"{name}\" vào thư viện.'**
  String dtMpSavedToLibrary(Object name);

  /// No description provided for @dtMpLibraryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thư viện kế hoạch bay'**
  String get dtMpLibraryTitle;

  /// No description provided for @dtMpLibraryEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có kế hoạch đã lưu'**
  String get dtMpLibraryEmptyTitle;

  /// No description provided for @dtMpLibraryEmptySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu kế hoạch hiện tại để mở lại sau.'**
  String get dtMpLibraryEmptySubtitle;

  /// No description provided for @dtMpOpened.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở \"{name}\".'**
  String dtMpOpened(Object name);

  /// No description provided for @dtMpPointsDistance.
  ///
  /// In vi, this message translates to:
  /// **'{count} điểm · {distance}'**
  String dtMpPointsDistance(int count, Object distance);

  /// No description provided for @dtMpDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá \"{name}\".'**
  String dtMpDeleted(Object name);

  /// No description provided for @dtMpImported.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhập \"{name}\" ({count} điểm).'**
  String dtMpImported(Object name, int count);

  /// No description provided for @dtMpNothingToExport.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có điểm bay nào để xuất.'**
  String get dtMpNothingToExport;

  /// No description provided for @dtMpExported.
  ///
  /// In vi, this message translates to:
  /// **'Đã xuất file: {path}'**
  String dtMpExported(Object path);

  /// No description provided for @dtMpExportFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không xuất được file: {error}'**
  String dtMpExportFailed(Object error);

  /// No description provided for @dtMpHomeSet.
  ///
  /// In vi, this message translates to:
  /// **'Đã đặt điểm xuất phát (HOME) tại tâm bản đồ.'**
  String get dtMpHomeSet;

  /// No description provided for @dtMpConfirmClearAll.
  ///
  /// In vi, this message translates to:
  /// **'Xoá tất cả điểm bay của kế hoạch hiện tại?'**
  String get dtMpConfirmClearAll;

  /// No description provided for @dtMpConfirmNew.
  ///
  /// In vi, this message translates to:
  /// **'Tạo kế hoạch mới? Thay đổi chưa lưu sẽ mất.'**
  String get dtMpConfirmNew;

  /// No description provided for @dtMpActionRename.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tên kế hoạch'**
  String get dtMpActionRename;

  /// No description provided for @dtMpActionSettings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt (độ cao/tốc độ)'**
  String get dtMpActionSettings;

  /// No description provided for @dtMpActionSetHome.
  ///
  /// In vi, this message translates to:
  /// **'Đặt HOME tại tâm bản đồ'**
  String get dtMpActionSetHome;

  /// No description provided for @dtMpActionSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu vào thư viện'**
  String get dtMpActionSave;

  /// No description provided for @dtMpActionOpen.
  ///
  /// In vi, this message translates to:
  /// **'Mở từ thư viện'**
  String get dtMpActionOpen;

  /// No description provided for @dtMpActionExportWaypoints.
  ///
  /// In vi, this message translates to:
  /// **'Xuất file .waypoints (QGC)'**
  String get dtMpActionExportWaypoints;

  /// No description provided for @dtMpActionExportJson.
  ///
  /// In vi, this message translates to:
  /// **'Xuất file JSON'**
  String get dtMpActionExportJson;

  /// No description provided for @dtMpActionImport.
  ///
  /// In vi, this message translates to:
  /// **'Nhập từ file'**
  String get dtMpActionImport;

  /// No description provided for @dtMpActionNew.
  ///
  /// In vi, this message translates to:
  /// **'Tạo kế hoạch mới'**
  String get dtMpActionNew;

  /// No description provided for @dtMpActionClearAll.
  ///
  /// In vi, this message translates to:
  /// **'Xoá tất cả điểm'**
  String get dtMpActionClearAll;

  /// No description provided for @dtMpWaypointList.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách điểm bay ({count})'**
  String dtMpWaypointList(Object count);

  /// No description provided for @dtMpNoWaypointsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có điểm bay'**
  String get dtMpNoWaypointsTitle;

  /// No description provided for @dtMpNoWaypointsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chạm lên bản đồ để thêm điểm.'**
  String get dtMpNoWaypointsSubtitle;

  /// No description provided for @dtMpHomeTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Điểm xuất phát (HOME)'**
  String get dtMpHomeTooltip;

  /// No description provided for @dtMpTapToMove.
  ///
  /// In vi, this message translates to:
  /// **'Chạm lên bản đồ để đặt lại vị trí điểm bay.'**
  String get dtMpTapToMove;

  /// No description provided for @dtMpStatPoints.
  ///
  /// In vi, this message translates to:
  /// **'điểm'**
  String get dtMpStatPoints;

  /// No description provided for @dtMpStatDistance.
  ///
  /// In vi, this message translates to:
  /// **'quãng đường'**
  String get dtMpStatDistance;

  /// No description provided for @dtMpStatEstimate.
  ///
  /// In vi, this message translates to:
  /// **'ước tính'**
  String get dtMpStatEstimate;

  /// No description provided for @dtMpList.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách'**
  String get dtMpList;

  /// No description provided for @dtMpExportMission.
  ///
  /// In vi, this message translates to:
  /// **'Xuất mission'**
  String get dtMpExportMission;

  /// No description provided for @dtMpAgree.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý'**
  String get dtMpAgree;

  /// No description provided for @dtMpZeroMinutes.
  ///
  /// In vi, this message translates to:
  /// **'0 phút'**
  String get dtMpZeroMinutes;

  /// No description provided for @dtMpUnderOneMinute.
  ///
  /// In vi, this message translates to:
  /// **'<1 phút'**
  String get dtMpUnderOneMinute;

  /// No description provided for @dtMpMinutes.
  ///
  /// In vi, this message translates to:
  /// **'{minutes} phút'**
  String dtMpMinutes(Object minutes);

  /// No description provided for @dtWpTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm bay {index}/{total}'**
  String dtWpTitle(Object index, Object total);

  /// No description provided for @dtWpCommand.
  ///
  /// In vi, this message translates to:
  /// **'Lệnh (MAVLink)'**
  String get dtWpCommand;

  /// No description provided for @dtWpAltitude.
  ///
  /// In vi, this message translates to:
  /// **'Độ cao (m, so với điểm xuất phát)'**
  String get dtWpAltitude;

  /// No description provided for @dtWpNoPositionHint.
  ///
  /// In vi, this message translates to:
  /// **'Lệnh này không gắn toạ độ — nó áp dụng tại vị trí của điểm bay liền trước trong danh sách.'**
  String get dtWpNoPositionHint;

  /// No description provided for @dtWpMoveOnMap.
  ///
  /// In vi, this message translates to:
  /// **'Di chuyển điểm này trên bản đồ'**
  String get dtWpMoveOnMap;

  /// No description provided for @dtWpDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xoá điểm bay'**
  String get dtWpDelete;

  /// No description provided for @dtWpSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get dtWpSave;

  /// No description provided for @dtMcImportedPlan.
  ///
  /// In vi, this message translates to:
  /// **'Kế hoạch nhập'**
  String get dtMcImportedPlan;

  /// No description provided for @dtMcMissingHeader.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu header \"QGC WPL 110\" — không phải file mission hợp lệ.'**
  String get dtMcMissingHeader;

  /// No description provided for @dtMcMissingColumns.
  ///
  /// In vi, this message translates to:
  /// **'Dòng {line} thiếu cột (cần 12, có {count}).'**
  String dtMcMissingColumns(Object line, Object count);

  /// No description provided for @dtMcInvalidJson.
  ///
  /// In vi, this message translates to:
  /// **'JSON không hợp lệ: {error}'**
  String dtMcInvalidJson(Object error);

  /// No description provided for @dtMcBadJsonStructure.
  ///
  /// In vi, this message translates to:
  /// **'Cấu trúc JSON mission không đúng.'**
  String get dtMcBadJsonStructure;

  /// No description provided for @dtMcCantReadFile.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được nội dung file đã chọn.'**
  String get dtMcCantReadFile;

  /// No description provided for @dtMcUnknownFormat.
  ///
  /// In vi, this message translates to:
  /// **'Định dạng không nhận diện được (cần QGC WPL hoặc JSON mission).'**
  String get dtMcUnknownFormat;

  /// No description provided for @dtMcSaveDialogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu file mission'**
  String get dtMcSaveDialogTitle;

  /// No description provided for @dtMcNewPlan.
  ///
  /// In vi, this message translates to:
  /// **'Kế hoạch bay mới'**
  String get dtMcNewPlan;

  /// No description provided for @dtMcPlan.
  ///
  /// In vi, this message translates to:
  /// **'Kế hoạch bay'**
  String get dtMcPlan;

  /// No description provided for @dtWxCantConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Không thể xác nhận thời tiết tuyến bay.'**
  String get dtWxCantConfirm;

  /// No description provided for @dtWxFlyable.
  ///
  /// In vi, this message translates to:
  /// **'Bay được'**
  String get dtWxFlyable;

  /// No description provided for @dtWxNoForecast.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dự báo'**
  String get dtWxNoForecast;

  /// No description provided for @dtWxUnsafe.
  ///
  /// In vi, this message translates to:
  /// **'Không an toàn để bay'**
  String get dtWxUnsafe;

  /// No description provided for @dtWxCheckOff.
  ///
  /// In vi, this message translates to:
  /// **'Đang tắt kiểm tra thời tiết (thử nghiệm) — không chặn bay'**
  String get dtWxCheckOff;

  /// No description provided for @dtWxForecastStatus.
  ///
  /// In vi, this message translates to:
  /// **'Dự báo: {status}'**
  String dtWxForecastStatus(Object status);

  /// No description provided for @dtWxWind.
  ///
  /// In vi, this message translates to:
  /// **'Gió {value} km/h'**
  String dtWxWind(Object value);

  /// No description provided for @dtWxGust.
  ///
  /// In vi, this message translates to:
  /// **'Giật {value} km/h'**
  String dtWxGust(Object value);

  /// No description provided for @dtWxRain.
  ///
  /// In vi, this message translates to:
  /// **'Mưa {value} mm'**
  String dtWxRain(Object value);

  /// No description provided for @dtWxForecastWindow.
  ///
  /// In vi, this message translates to:
  /// **'Dự báo {minutes} phút tới'**
  String dtWxForecastWindow(Object minutes);

  /// No description provided for @dtWxUpdated.
  ///
  /// In vi, this message translates to:
  /// **'cập nhật {time}'**
  String dtWxUpdated(Object time);

  /// No description provided for @dtWxSource.
  ///
  /// In vi, this message translates to:
  /// **'nguồn {provider}'**
  String dtWxSource(Object provider);

  /// No description provided for @dtWxRouteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thời tiết tuyến bay'**
  String get dtWxRouteTitle;

  /// No description provided for @dtWxReload.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại'**
  String get dtWxReload;

  /// No description provided for @dtWxFromLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ bay'**
  String get dtWxFromLocker;

  /// No description provided for @dtWxToLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nhận'**
  String get dtWxToLocker;

  /// No description provided for @dtWxLoadingLockers.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải thời tiết các tủ…'**
  String get dtWxLoadingLockers;

  /// No description provided for @dtWxAllFlyable.
  ///
  /// In vi, this message translates to:
  /// **'Cả {count} tủ đều bay được trong {minutes} phút tới'**
  String dtWxAllFlyable(Object count, Object minutes);

  /// No description provided for @dtWxSomeGrounded.
  ///
  /// In vi, this message translates to:
  /// **'{unsafe}/{count} tủ đang không bay được hoặc chưa có dự báo'**
  String dtWxSomeGrounded(Object unsafe, Object count);

  /// No description provided for @dtWxLockersTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thời tiết tại các tủ drone'**
  String get dtWxLockersTitle;

  /// No description provided for @dtWxLockerNumber.
  ///
  /// In vi, this message translates to:
  /// **'Tủ #{id}'**
  String dtWxLockerNumber(Object id);

  /// No description provided for @dtWxStationSuspended.
  ///
  /// In vi, this message translates to:
  /// **'Trạm đang tạm dừng bay: {reason}'**
  String dtWxStationSuspended(Object reason);

  /// No description provided for @dtObtTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn drone bị phiếu này ảnh hưởng ({count})'**
  String dtObtTitle(Object count);

  /// No description provided for @dtObtFailed.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao không hoàn tất · {reason}'**
  String dtObtFailed(Object reason);

  /// No description provided for @dtObtBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Đang bị chặn ({stage}) · {reason}'**
  String dtObtBlocked(Object stage, Object reason);

  /// No description provided for @sendStorageTime.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian giữ hàng'**
  String get sendStorageTime;

  /// No description provided for @sendStorageExtra.
  ///
  /// In vi, this message translates to:
  /// **'Phí gửi đã gồm {included} giờ · giữ thêm {extra} giờ: +{price}'**
  String sendStorageExtra(int included, int extra, String price);

  /// No description provided for @sendStorageIncluded.
  ///
  /// In vi, this message translates to:
  /// **'Đã gồm trong phí gửi {price} ({hours} giờ). Chọn lâu hơn thì trả thêm phần giờ vượt theo giá thuê ô.'**
  String sendStorageIncluded(int hours, String price);

  /// No description provided for @sendStorageHoursDays.
  ///
  /// In vi, this message translates to:
  /// **'{hours} giờ ({days} ngày)'**
  String sendStorageHoursDays(int hours, int days);

  /// No description provided for @ordSendStorageMaxed.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã giữ tối đa {hours} giờ, không gia hạn thêm được.'**
  String ordSendStorageMaxed(int hours);

  /// No description provided for @ordExtendSend.
  ///
  /// In vi, this message translates to:
  /// **'Gia hạn giữ hàng'**
  String get ordExtendSend;

  /// No description provided for @ordSendExtendFee.
  ///
  /// In vi, this message translates to:
  /// **'Phí thêm: {price}'**
  String ordSendExtendFee(String price);

  /// No description provided for @ordSendExtendPaidNote.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã thanh toán: bạn trả phần gia hạn ngay sau bước này, trả xong hạn lấy hàng mới được dời.'**
  String get ordSendExtendPaidNote;

  /// No description provided for @ordPaySendExtension.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán gia hạn {hours} giờ · {price}'**
  String ordPaySendExtension(int hours, String price);

  /// No description provided for @ordSendStoragePending.
  ///
  /// In vi, this message translates to:
  /// **'{hours} giờ (+{pending} giờ chờ thanh toán)'**
  String ordSendStoragePending(int hours, int pending);

  /// No description provided for @custOrderMinutes.
  ///
  /// In vi, this message translates to:
  /// **'{totalMinutes} phút'**
  String custOrderMinutes(Object totalMinutes);

  /// No description provided for @custOrderHours.
  ///
  /// In vi, this message translates to:
  /// **'{hours} giờ'**
  String custOrderHours(Object hours);

  /// No description provided for @custOrderHoursMinutes.
  ///
  /// In vi, this message translates to:
  /// **'{hours} giờ {minutes} phút'**
  String custOrderHoursMinutes(Object hours, Object minutes);

  /// No description provided for @custOrderTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết đơn hàng'**
  String get custOrderTitle;

  /// No description provided for @custOrderLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải chi tiết đơn hàng...'**
  String get custOrderLoading;

  /// No description provided for @custOrderUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật thông tin'**
  String get custOrderUpdated;

  /// No description provided for @custOrderCode.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng #{orderCode}'**
  String custOrderCode(Object orderCode);

  /// No description provided for @custOrderCreatedAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian tạo đơn: {toLocal}'**
  String custOrderCreatedAt(Object toLocal);

  /// No description provided for @custOrderOtpTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mã mở tủ (OTP)'**
  String get custOrderOtpTitle;

  /// No description provided for @custOrderOtpHint.
  ///
  /// In vi, this message translates to:
  /// **'Dùng mã này để mở tủ tại Kiosk'**
  String get custOrderOtpHint;

  /// No description provided for @custOrderLockerInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin tủ locker'**
  String get custOrderLockerInfo;

  /// No description provided for @custOrderLockerId.
  ///
  /// In vi, this message translates to:
  /// **'ID Tủ'**
  String get custOrderLockerId;

  /// No description provided for @custOrderBox.
  ///
  /// In vi, this message translates to:
  /// **'Ngăn tủ'**
  String get custOrderBox;

  /// No description provided for @custOrderLockerStatus.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái tủ'**
  String get custOrderLockerStatus;

  /// No description provided for @custOrderItemType.
  ///
  /// In vi, this message translates to:
  /// **'Loại mặt hàng'**
  String get custOrderItemType;

  /// No description provided for @custOrderItemFood.
  ///
  /// In vi, this message translates to:
  /// **'Đồ ăn'**
  String get custOrderItemFood;

  /// No description provided for @custOrderItemOther.
  ///
  /// In vi, this message translates to:
  /// **'Hàng hóa khác'**
  String get custOrderItemOther;

  /// No description provided for @custOrderBoxList.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách ngăn'**
  String get custOrderBoxList;

  /// No description provided for @custOrderBoxCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã: {code}'**
  String custOrderBoxCode(Object code);

  /// No description provided for @custOrderCostTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí & Thanh toán'**
  String get custOrderCostTitle;

  /// No description provided for @custOrderRentalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết thuê'**
  String get custOrderRentalTitle;

  /// No description provided for @custOrderStart.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get custOrderStart;

  /// No description provided for @custOrderExpectedEnd.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc dự kiến'**
  String get custOrderExpectedEnd;

  /// No description provided for @custOrderCurrentRate.
  ///
  /// In vi, this message translates to:
  /// **'Giá thuê hiện tại'**
  String get custOrderCurrentRate;

  /// No description provided for @custOrderAccruedFee.
  ///
  /// In vi, this message translates to:
  /// **'Phí tích lũy'**
  String get custOrderAccruedFee;

  /// No description provided for @custOrderTotalCollected.
  ///
  /// In vi, this message translates to:
  /// **'Tổng đã thu'**
  String get custOrderTotalCollected;

  /// No description provided for @custOrderVoucher.
  ///
  /// In vi, this message translates to:
  /// **'Voucher áp dụng'**
  String get custOrderVoucher;

  /// No description provided for @custOrderRentedTime.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian đã thuê'**
  String get custOrderRentedTime;

  /// No description provided for @custOrderPayDebt.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán nợ phí'**
  String get custOrderPayDebt;

  /// No description provided for @custOrderPaying.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý thanh toán...'**
  String get custOrderPaying;

  /// No description provided for @custOrderPaySuccess.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán thành công!'**
  String get custOrderPaySuccess;

  /// No description provided for @custOrderPaySuccessMsg.
  ///
  /// In vi, this message translates to:
  /// **'Phí quá hạn đã được thanh toán. Bạn có thể mở tủ để lấy đồ.'**
  String get custOrderPaySuccessMsg;

  /// No description provided for @custOrderPayFailed.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán thất bại'**
  String get custOrderPayFailed;

  /// No description provided for @custOrderPayFailedMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán phí quá hạn không thành công. Vui lòng kiểm tra lại.'**
  String get custOrderPayFailedMsg;

  /// No description provided for @custOrderJamWarning.
  ///
  /// In vi, this message translates to:
  /// **'CẢNH BÁO: Cửa tủ bị kẹt!'**
  String get custOrderJamWarning;

  /// No description provided for @custOrderJamWarningMsg.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống ghi nhận ngăn tủ đang bị kẹt. Vui lòng liên hệ hỗ trợ kỹ thuật ngay hoặc kiểm tra lại ngăn tủ.'**
  String get custOrderJamWarningMsg;

  /// No description provided for @custOrderAutoCancelNote.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý: Hệ thống sẽ tự động hủy đơn hàng nếu tài xế phải chờ quá lâu tại điểm lấy hàng.'**
  String get custOrderAutoCancelNote;

  /// No description provided for @custOrderTempOpen.
  ///
  /// In vi, this message translates to:
  /// **'Mở tủ tạm thời'**
  String get custOrderTempOpen;

  /// No description provided for @custOrderReturn.
  ///
  /// In vi, this message translates to:
  /// **'Trả tủ'**
  String get custOrderReturn;

  /// No description provided for @custOrderNewCode.
  ///
  /// In vi, this message translates to:
  /// **'Tạo mã mở tủ mới'**
  String get custOrderNewCode;

  /// No description provided for @custOrderCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy đơn hàng'**
  String get custOrderCancel;

  /// No description provided for @custOrderCancelConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận hủy đơn'**
  String get custOrderCancelConfirmTitle;

  /// No description provided for @custOrderCancelConfirmMsg.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc chắn muốn hủy đơn hàng này không? Hệ thống sẽ thu một khoản phí hủy và hoàn trả lại phần còn lại.'**
  String get custOrderCancelConfirmMsg;

  /// No description provided for @custOrderNo.
  ///
  /// In vi, this message translates to:
  /// **'Không'**
  String get custOrderNo;

  /// No description provided for @custOrderConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận'**
  String get custOrderConfirm;

  /// No description provided for @custOrderInvalidCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã đơn không hợp lệ'**
  String get custOrderInvalidCode;

  /// No description provided for @custOrderCanceling.
  ///
  /// In vi, this message translates to:
  /// **'Đang hủy đơn hàng...'**
  String get custOrderCanceling;

  /// No description provided for @custOrderCanceled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy đơn hàng thành công'**
  String get custOrderCanceled;

  /// No description provided for @custOrderCreatingCode.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo mã mới...'**
  String get custOrderCreatingCode;

  /// No description provided for @custOrderCodeCreated.
  ///
  /// In vi, this message translates to:
  /// **'Tạo mã thành công!'**
  String get custOrderCodeCreated;

  /// No description provided for @custOrderLockerNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy thông tin tủ'**
  String get custOrderLockerNotFound;

  /// No description provided for @custOrderNoStation.
  ///
  /// In vi, this message translates to:
  /// **'Không có thông tin trạm tủ'**
  String get custOrderNoStation;

  /// No description provided for @custOrderLoadingLocker.
  ///
  /// In vi, this message translates to:
  /// **'Đang lấy thông tin tủ...'**
  String get custOrderLoadingLocker;

  /// No description provided for @custOrderLockerDetailFallback.
  ///
  /// In vi, this message translates to:
  /// **'Không lấy được thông tin chi tiết tủ, sử dụng ID'**
  String get custOrderLockerDetailFallback;

  /// No description provided for @custOrderLockedForDebt.
  ///
  /// In vi, this message translates to:
  /// **'Tủ đang bị khóa do nợ phí. Vui lòng thanh toán để tiếp tục sử dụng.'**
  String get custOrderLockedForDebt;

  /// No description provided for @custOrderPayToOpen.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán để mở tủ'**
  String get custOrderPayToOpen;

  /// No description provided for @custOrderReturnConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận trả tủ'**
  String get custOrderReturnConfirmTitle;

  /// No description provided for @custOrderReturnConfirmMsg.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc chắn muốn trả tủ ngay bây giờ? Sau khi xác nhận, ngăn tủ sẽ được mở và phiên thuê sẽ kết thúc.'**
  String get custOrderReturnConfirmMsg;

  /// No description provided for @custOrderCancelAction.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get custOrderCancelAction;

  /// No description provided for @custOrderOpening.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở tủ...'**
  String get custOrderOpening;

  /// No description provided for @custOrderError.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi: {message}'**
  String custOrderError(Object message);

  /// No description provided for @custOrderTempOpenSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi lệnh mở tủ tạm thời!'**
  String get custOrderTempOpenSent;

  /// No description provided for @custOrderReturning.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý trả tủ...'**
  String get custOrderReturning;

  /// No description provided for @custOrderReturned.
  ///
  /// In vi, this message translates to:
  /// **'Trả tủ thành công!'**
  String get custOrderReturned;

  /// No description provided for @custOrderPickupAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ lấy hàng'**
  String get custOrderPickupAddress;

  /// No description provided for @custOrderOriginLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ gửi (Origin)'**
  String get custOrderOriginLocker;

  /// No description provided for @custOrderLoadingShort.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải...'**
  String get custOrderLoadingShort;

  /// No description provided for @custOrderDestinationLocker.
  ///
  /// In vi, this message translates to:
  /// **'Tủ nhận (Destination)'**
  String get custOrderDestinationLocker;

  /// No description provided for @custOrderRouteInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin lộ trình'**
  String get custOrderRouteInfo;

  /// No description provided for @custOrderPickedUpAt.
  ///
  /// In vi, this message translates to:
  /// **'Đã lấy: {toLocal}'**
  String custOrderPickedUpAt(Object toLocal);

  /// No description provided for @custOrderNotPickedUp.
  ///
  /// In vi, this message translates to:
  /// **'Đã lấy: Chưa lấy hàng'**
  String get custOrderNotPickedUp;

  /// No description provided for @custOrderReceivedAt.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận: {toLocal}'**
  String custOrderReceivedAt(Object toLocal);

  /// No description provided for @custOrderNotReceived.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận: Chưa nhận hàng'**
  String get custOrderNotReceived;

  /// No description provided for @custOrderReceiverInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin người nhận'**
  String get custOrderReceiverInfo;

  /// No description provided for @custOrderFullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên'**
  String get custOrderFullName;

  /// No description provided for @custOrderPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get custOrderPhone;

  /// No description provided for @custOrderReceiverAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ nhận'**
  String get custOrderReceiverAddress;

  /// No description provided for @custOrderPickupPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Hình ảnh lấy hàng'**
  String get custOrderPickupPhotos;

  /// No description provided for @custOrderMap.
  ///
  /// In vi, this message translates to:
  /// **'Bản đồ'**
  String get custOrderMap;

  /// No description provided for @custOrderMapFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được bản đồ.'**
  String get custOrderMapFailed;

  /// No description provided for @custOrderAutoCancelling.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng đang được xử lý tự động hủy do quá hạn.'**
  String get custOrderAutoCancelling;

  /// No description provided for @custOrderStoreWaitTime.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian chờ cất hàng'**
  String get custOrderStoreWaitTime;

  /// No description provided for @custOrderAutoCancelIn.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng sẽ tự động hủy sau:'**
  String get custOrderAutoCancelIn;

  /// No description provided for @custOrderCodeFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tạo mã mới'**
  String get custOrderCodeFailed;

  /// No description provided for @dbLockerInactive.
  ///
  /// In vi, this message translates to:
  /// **'Chưa hoạt động'**
  String get dbLockerInactive;

  /// No description provided for @dbPadMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'Bãi đáp đang bảo trì'**
  String get dbPadMaintenance;

  /// No description provided for @dbPadFault.
  ///
  /// In vi, this message translates to:
  /// **'Bãi đáp đang lỗi'**
  String get dbPadFault;

  /// No description provided for @forceOpenUnconfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Tủ chưa xác nhận đã mở ô — ô có thể chưa mở, vui lòng kiểm tra tại tủ rồi thử lại.'**
  String get forceOpenUnconfirmed;

  /// No description provided for @ordPayStorageFeeShort.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán phí lưu kho'**
  String get ordPayStorageFeeShort;

  /// No description provided for @ordPayStorageFee.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán phí lưu kho ({amount})'**
  String ordPayStorageFee(Object amount);

  /// No description provided for @ordPickupAtCounter.
  ///
  /// In vi, this message translates to:
  /// **'Nhận đồ tại quầy'**
  String get ordPickupAtCounter;

  /// No description provided for @ordPickupAtCounterBody.
  ///
  /// In vi, this message translates to:
  /// **'Đồ của đơn đang được giữ tại quầy. Quý khách tới quầy và đọc 4 số cuối điện thoại đã đăng ký để nhân viên đối chiếu. Nhân viên sẽ trao đồ và hoàn tất đơn.'**
  String get ordPickupAtCounterBody;

  /// No description provided for @ordStoragePaidGoToCounter.
  ///
  /// In vi, this message translates to:
  /// **'Đã thanh toán {amount}. Quý khách tới quầy nhận đồ và đọc 4 số cuối điện thoại đã đăng ký để nhân viên đối chiếu. Nhân viên sẽ trao đồ và hoàn tất đơn.'**
  String ordStoragePaidGoToCounter(Object amount);

  /// No description provided for @apiErrBleOrderForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này không được mở ô của đơn này.'**
  String get apiErrBleOrderForbidden;

  /// No description provided for @apiErrBleOrderNotOpenable.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đang ở trạng thái không mở ô được.'**
  String get apiErrBleOrderNotOpenable;

  /// No description provided for @apiErrOrderNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy đơn (có thể đã bị huỷ hoặc thay đổi).'**
  String get apiErrOrderNotFound;

  /// No description provided for @bleOrderIntro.
  ///
  /// In vi, this message translates to:
  /// **'Điện thoại gửi mã mở ô thẳng cho tủ qua Bluetooth — đứng sát tủ (dưới 2 m).'**
  String get bleOrderIntro;

  /// No description provided for @bleOrderNotOpened.
  ///
  /// In vi, this message translates to:
  /// **'Chưa mở được bằng Bluetooth'**
  String get bleOrderNotOpened;

  /// No description provided for @bleOrderRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại Bluetooth'**
  String get bleOrderRetry;

  /// No description provided for @bleOrderTurnOn.
  ///
  /// In vi, this message translates to:
  /// **'Bật Bluetooth'**
  String get bleOrderTurnOn;

  /// No description provided for @bleOrderTurnOnIos.
  ///
  /// In vi, this message translates to:
  /// **'Mở Trung tâm điều khiển hoặc Cài đặt để bật Bluetooth rồi bấm Thử lại Bluetooth.'**
  String get bleOrderTurnOnIos;

  /// No description provided for @bleOrderKioskBody.
  ///
  /// In vi, this message translates to:
  /// **'Đưa mã QR này vào máy quét của kiosk hoặc nhập mã PIN trên màn hình kiosk.'**
  String get bleOrderKioskBody;

  /// No description provided for @bleOrderOtherWays.
  ///
  /// In vi, this message translates to:
  /// **'Hoặc chọn cách mở khác'**
  String get bleOrderOtherWays;

  /// No description provided for @bleOrderUseQr.
  ///
  /// In vi, this message translates to:
  /// **'Quét mã QR'**
  String get bleOrderUseQr;

  /// No description provided for @bleOrderUseQrBody.
  ///
  /// In vi, this message translates to:
  /// **'Quét tem QR dán trên tủ — ô mở qua Internet.'**
  String get bleOrderUseQrBody;

  /// No description provided for @bleOrderUseOtp.
  ///
  /// In vi, this message translates to:
  /// **'Dùng mã OTP'**
  String get bleOrderUseOtp;

  /// No description provided for @bleOrderUseOtpBody.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã OTP trên màn hình kiosk hoặc đưa mã QR của đơn vào máy quét.'**
  String get bleOrderUseOtpBody;

  /// No description provided for @bleOrderUseRentalPin.
  ///
  /// In vi, this message translates to:
  /// **'Dùng mã PIN mở ô'**
  String get bleOrderUseRentalPin;

  /// No description provided for @bleOrderUseRentalPinBody.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã PIN mở ô trên màn hình kiosk (dùng được nhiều lần trong kỳ thuê) hoặc đưa mã QR của đơn vào máy quét.'**
  String get bleOrderUseRentalPinBody;

  /// No description provided for @instListTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lắp đặt tủ'**
  String get instListTitle;

  /// No description provided for @instListEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hồ sơ lắp đặt nào được giao cho bạn.'**
  String get instListEmpty;

  /// No description provided for @instListHint.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ admin giao cho bạn. Tủ chỉ hoạt động sau khi admin duyệt nghiệm thu.'**
  String get instListHint;

  /// No description provided for @instHomeButton.
  ///
  /// In vi, this message translates to:
  /// **'Lắp đặt tủ'**
  String get instHomeButton;

  /// No description provided for @instHomeBanner.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có {count} hồ sơ lắp đặt tủ đang mở'**
  String instHomeBanner(Object count);

  /// No description provided for @instScheduledAt.
  ///
  /// In vi, this message translates to:
  /// **'Lịch lắp: {time}'**
  String instScheduledAt(Object time);

  /// No description provided for @instProgress.
  ///
  /// In vi, this message translates to:
  /// **'{done}/{total} bước đã xong'**
  String instProgress(Object done, Object total);

  /// No description provided for @instReturnedReason.
  ///
  /// In vi, this message translates to:
  /// **'Admin trả lại: {reason}'**
  String instReturnedReason(Object reason);

  /// No description provided for @instStatusScheduled.
  ///
  /// In vi, this message translates to:
  /// **'Chờ lắp đặt'**
  String get instStatusScheduled;

  /// No description provided for @instStatusInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang lắp đặt'**
  String get instStatusInProgress;

  /// No description provided for @instStatusSubmitted.
  ///
  /// In vi, this message translates to:
  /// **'Chờ duyệt'**
  String get instStatusSubmitted;

  /// No description provided for @instStatusApproved.
  ///
  /// In vi, this message translates to:
  /// **'Đã nghiệm thu'**
  String get instStatusApproved;

  /// No description provided for @instStatusCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã huỷ'**
  String get instStatusCancelled;

  /// No description provided for @instFilterOpenCount.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở ({count})'**
  String instFilterOpenCount(Object count);

  /// No description provided for @instFilterClosedCount.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất ({count})'**
  String instFilterClosedCount(Object count);

  /// No description provided for @instApprovedAt.
  ///
  /// In vi, this message translates to:
  /// **'Nghiệm thu lúc {time}'**
  String instApprovedAt(Object time);

  /// No description provided for @instCheckPassed.
  ///
  /// In vi, this message translates to:
  /// **'Đạt'**
  String get instCheckPassed;

  /// No description provided for @instCheckFailed.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi'**
  String get instCheckFailed;

  /// No description provided for @instCheckNotApplicable.
  ///
  /// In vi, this message translates to:
  /// **'Không áp dụng'**
  String get instCheckNotApplicable;

  /// No description provided for @instCheckPending.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xong'**
  String get instCheckPending;

  /// No description provided for @instByAuto.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống tự kiểm từ dữ liệu tủ'**
  String get instByAuto;

  /// No description provided for @instByTechnician.
  ///
  /// In vi, this message translates to:
  /// **'KTV xác nhận'**
  String get instByTechnician;

  /// No description provided for @instByTechnicianPhoto.
  ///
  /// In vi, this message translates to:
  /// **'KTV xác nhận — bắt buộc ảnh'**
  String get instByTechnicianPhoto;

  /// No description provided for @instChecklistTitle.
  ///
  /// In vi, this message translates to:
  /// **'Checklist nghiệm thu ({done}/{total})'**
  String instChecklistTitle(Object done, Object total);

  /// No description provided for @instPowerSource.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn điện: {value}'**
  String instPowerSource(Object value);

  /// No description provided for @instNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Mạng: {value}'**
  String instNetwork(Object value);

  /// No description provided for @instCabinet.
  ///
  /// In vi, this message translates to:
  /// **'Tủ: {value}'**
  String instCabinet(Object value);

  /// No description provided for @instSiteContact.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ: {value}'**
  String instSiteContact(Object value);

  /// No description provided for @instCall.
  ///
  /// In vi, this message translates to:
  /// **'Gọi'**
  String get instCall;

  /// No description provided for @instScheduledHint.
  ///
  /// In vi, this message translates to:
  /// **'Đến hiện trường rồi bấm Bắt đầu lắp đặt. Tủ chưa hiện với khách.'**
  String get instScheduledHint;

  /// No description provided for @instSubmittedHint.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi duyệt — chờ admin nghiệm thu.'**
  String get instSubmittedHint;

  /// No description provided for @instApprovedHint.
  ///
  /// In vi, this message translates to:
  /// **'Admin đã duyệt, tủ đang hoạt động.'**
  String get instApprovedHint;

  /// No description provided for @instCancelledHint.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ đã bị huỷ.'**
  String get instCancelledHint;

  /// No description provided for @instIotUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc được dữ liệu tủ — các bước tự động đang hiện kết quả cũ. Kéo xuống để thử lại.'**
  String get instIotUnavailable;

  /// No description provided for @instStart.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu lắp đặt'**
  String get instStart;

  /// No description provided for @instStarted.
  ///
  /// In vi, this message translates to:
  /// **'Đã bắt đầu lắp đặt'**
  String get instStarted;

  /// No description provided for @instSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi duyệt nghiệm thu'**
  String get instSubmit;

  /// No description provided for @instSubmitNotReady.
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} mục chưa xong'**
  String instSubmitNotReady(Object count);

  /// No description provided for @instSubmitTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi hồ sơ nghiệm thu?'**
  String get instSubmitTitle;

  /// No description provided for @instSubmitBody.
  ///
  /// In vi, this message translates to:
  /// **'Admin sẽ kiểm tra checklist và ảnh rồi duyệt để tủ bắt đầu hoạt động.'**
  String get instSubmitBody;

  /// No description provided for @instSubmitted.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi duyệt'**
  String get instSubmitted;

  /// No description provided for @instReasonHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lý do'**
  String get instReasonHint;

  /// No description provided for @instFailReasonTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo lỗi: {step}'**
  String instFailReasonTitle(Object step);

  /// No description provided for @instNaReasonTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không áp dụng: {step}'**
  String instNaReasonTitle(Object step);

  /// No description provided for @instPhotosAdded.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm {count} ảnh'**
  String instPhotosAdded(Object count);

  /// No description provided for @instDeletePhotoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá ảnh này?'**
  String get instDeletePhotoTitle;

  /// No description provided for @instPairAction.
  ///
  /// In vi, this message translates to:
  /// **'Gán bộ điều khiển'**
  String get instPairAction;

  /// No description provided for @instPairAgain.
  ///
  /// In vi, this message translates to:
  /// **'Gán lại'**
  String get instPairAgain;

  /// No description provided for @instPairSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gán — tủ đang cài sơ đồ ô và mở thử từng ô'**
  String get instPairSent;

  /// No description provided for @instPairTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gán bộ điều khiển'**
  String get instPairTitle;

  /// No description provided for @instPairHint.
  ///
  /// In vi, this message translates to:
  /// **'Màn kiosk của Pi chưa gán hiện mã QR \"LOCKR-PI:…\". Quét mã đó, hoặc chọn đúng MAC trong danh sách Pi đang online.'**
  String get instPairHint;

  /// No description provided for @instPairScan.
  ///
  /// In vi, this message translates to:
  /// **'Quét QR'**
  String get instPairScan;

  /// No description provided for @instPairPick.
  ///
  /// In vi, this message translates to:
  /// **'Chọn trong danh sách'**
  String get instPairPick;

  /// No description provided for @instPairBinding.
  ///
  /// In vi, this message translates to:
  /// **'Đang gán…'**
  String get instPairBinding;

  /// No description provided for @instPairInvalidQr.
  ///
  /// In vi, this message translates to:
  /// **'Không phải mã gán bộ điều khiển — quét QR trên màn kiosk của tủ.'**
  String get instPairInvalidQr;

  /// No description provided for @instPairNoCandidates.
  ///
  /// In vi, this message translates to:
  /// **'Không thấy Pi nào đang online chưa gán. Bật nguồn, nối mạng rồi chờ khoảng 1 phút.'**
  String get instPairNoCandidates;

  /// No description provided for @instPairPickHint.
  ///
  /// In vi, this message translates to:
  /// **'So MAC với dòng chữ dưới mã QR trên kiosk.'**
  String get instPairPickHint;

  /// No description provided for @instPairAlreadyThisLocker.
  ///
  /// In vi, this message translates to:
  /// **'Đã gắn với tủ này'**
  String get instPairAlreadyThisLocker;

  /// No description provided for @instPairLastSeen.
  ///
  /// In vi, this message translates to:
  /// **'Liên lạc lần cuối {time}'**
  String instPairLastSeen(Object time);

  /// No description provided for @instPairBind.
  ///
  /// In vi, this message translates to:
  /// **'Gán'**
  String get instPairBind;

  /// No description provided for @instLidOpen.
  ///
  /// In vi, this message translates to:
  /// **'Mở nắp'**
  String get instLidOpen;

  /// No description provided for @instLidClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng nắp'**
  String get instLidClose;

  /// No description provided for @instMarkNa.
  ///
  /// In vi, this message translates to:
  /// **'Không áp dụng'**
  String get instMarkNa;

  /// No description provided for @instUndoNa.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ đánh dấu không áp dụng'**
  String get instUndoNa;

  /// No description provided for @instTakePhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh'**
  String get instTakePhoto;

  /// No description provided for @instConfirmPassed.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đạt'**
  String get instConfirmPassed;

  /// No description provided for @instReportFailed.
  ///
  /// In vi, this message translates to:
  /// **'Báo lỗi'**
  String get instReportFailed;

  /// No description provided for @instUndo.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ xác nhận'**
  String get instUndo;

  /// No description provided for @instUndoFailed.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ báo lỗi'**
  String get instUndoFailed;

  /// No description provided for @instAddPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ảnh'**
  String get instAddPhoto;

  /// No description provided for @instBoxOpened.
  ///
  /// In vi, this message translates to:
  /// **'Ô #{number} đã mở'**
  String instBoxOpened(Object number);

  /// No description provided for @instBoxOpenFailed.
  ///
  /// In vi, this message translates to:
  /// **'Ô #{number} chưa mở được: {reason}'**
  String instBoxOpenFailed(Object number, Object reason);

  /// No description provided for @instBoxTestHint.
  ///
  /// In vi, this message translates to:
  /// **'Chạm từng ô để mở thử, kiểm tra cửa bật ra rồi đóng lại. Hệ thống ghi kết quả từ tủ.'**
  String get instBoxTestHint;

  /// No description provided for @instBoxTestNeedController.
  ///
  /// In vi, this message translates to:
  /// **'Gán bộ điều khiển trước khi mở thử ô.'**
  String get instBoxTestNeedController;

  /// No description provided for @instBoxTestAll.
  ///
  /// In vi, this message translates to:
  /// **'Mở thử lần lượt các ô chưa đạt'**
  String get instBoxTestAll;

  /// No description provided for @instSitePhotos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hiện trường ({count})'**
  String instSitePhotos(Object count);

  /// No description provided for @instSitePhotosHint.
  ///
  /// In vi, this message translates to:
  /// **'Cần ít nhất 2 ảnh toàn cảnh vị trí đặt tủ. Nhấn giữ ảnh để xoá.'**
  String get instSitePhotosHint;

  /// No description provided for @instSitePhotosTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hiện trường'**
  String get instSitePhotosTitle;

  /// No description provided for @instMissingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Còn thiếu để gửi duyệt'**
  String get instMissingTitle;

  /// No description provided for @instPhotoSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh: {step}'**
  String instPhotoSheetTitle(Object step);

  /// No description provided for @instPhotoSheetHint.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa 10 ảnh mỗi lần'**
  String get instPhotoSheetHint;

  /// No description provided for @instPhotoUpload.
  ///
  /// In vi, this message translates to:
  /// **'Tải lên {count} ảnh'**
  String instPhotoUpload(Object count);

  /// No description provided for @tourHeaderButton.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn'**
  String get tourHeaderButton;

  /// No description provided for @tourWelcomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chào {name}!'**
  String tourWelcomeTitle(Object name);

  /// No description provided for @tourWelcomeTitleNoName.
  ///
  /// In vi, this message translates to:
  /// **'Chào bạn!'**
  String get tourWelcomeTitleNoName;

  /// No description provided for @tourWelcomeBody.
  ///
  /// In vi, this message translates to:
  /// **'Lần đầu dùng Lock.R? Xem nhanh {count} khu chức năng chính, mỗi khu vài bước.'**
  String tourWelcomeBody(Object count);

  /// No description provided for @tourSkip.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua'**
  String get tourSkip;

  /// No description provided for @tourSkipForever.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua vĩnh viễn'**
  String get tourSkipForever;

  /// No description provided for @tourStart.
  ///
  /// In vi, this message translates to:
  /// **'Xem hướng dẫn'**
  String get tourStart;

  /// No description provided for @tourChoose.
  ///
  /// In vi, this message translates to:
  /// **'Tự chọn nhóm muốn xem'**
  String get tourChoose;

  /// No description provided for @tourWhatsNewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Có hướng dẫn mới'**
  String get tourWhatsNewTitle;

  /// No description provided for @tourWhatsNewBody.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} khu chức năng mới hoặc vừa thay đổi kể từ lần bạn xem trước.'**
  String tourWhatsNewBody(Object count);

  /// No description provided for @tourLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get tourLater;

  /// No description provided for @tourStartNew.
  ///
  /// In vi, this message translates to:
  /// **'Xem phần mới'**
  String get tourStartNew;

  /// No description provided for @tourStatusNew.
  ///
  /// In vi, this message translates to:
  /// **'Mới'**
  String get tourStatusNew;

  /// No description provided for @tourStatusUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Có cập nhật'**
  String get tourStatusUpdated;

  /// No description provided for @tourStatusSeen.
  ///
  /// In vi, this message translates to:
  /// **'Đã xem'**
  String get tourStatusSeen;

  /// No description provided for @tourPickerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn sử dụng'**
  String get tourPickerTitle;

  /// No description provided for @tourPickerDescription.
  ///
  /// In vi, this message translates to:
  /// **'Chọn khu chức năng muốn xem lại. Hướng dẫn khoanh từng phần trên màn hình.'**
  String get tourPickerDescription;

  /// No description provided for @tourView.
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get tourView;

  /// No description provided for @tourOnlyOnWeb.
  ///
  /// In vi, this message translates to:
  /// **'Trên web quản trị'**
  String get tourOnlyOnWeb;

  /// No description provided for @tourAutoShow.
  ///
  /// In vi, this message translates to:
  /// **'Tự mở hướng dẫn khi đăng nhập hoặc khi có nội dung mới'**
  String get tourAutoShow;

  /// No description provided for @tourViewNew.
  ///
  /// In vi, this message translates to:
  /// **'Xem {count} nhóm mới'**
  String tourViewNew(Object count);

  /// No description provided for @tourViewSelected.
  ///
  /// In vi, this message translates to:
  /// **'Xem {count} nhóm đã chọn'**
  String tourViewSelected(Object count);

  /// No description provided for @tourNext.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp'**
  String get tourNext;

  /// No description provided for @tourPrev.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get tourPrev;

  /// No description provided for @tourDone.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get tourDone;

  /// No description provided for @tourNextGroup.
  ///
  /// In vi, this message translates to:
  /// **'Sang nhóm tiếp'**
  String get tourNextGroup;

  /// No description provided for @tourClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng hướng dẫn'**
  String get tourClose;

  /// No description provided for @tourProgress.
  ///
  /// In vi, this message translates to:
  /// **'Bước {step}/{steps} · Nhóm {group}/{groups}'**
  String tourProgress(Object step, Object steps, Object group, Object groups);

  /// No description provided for @tourMissing.
  ///
  /// In vi, this message translates to:
  /// **'Phần này chưa hiện trên màn hình của bạn (có thể do chưa có dữ liệu).'**
  String get tourMissing;

  /// No description provided for @tourSettingsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn sử dụng'**
  String get tourSettingsTitle;

  /// No description provided for @tourSettingsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại hướng dẫn trên màn hình, bật/tắt tự mở'**
  String get tourSettingsSubtitle;

  /// No description provided for @tourRoleAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị viên'**
  String get tourRoleAdmin;

  /// No description provided for @tourRoleCustomer.
  ///
  /// In vi, this message translates to:
  /// **'Khách hàng'**
  String get tourRoleCustomer;

  /// No description provided for @tourRoleLockerTech.
  ///
  /// In vi, this message translates to:
  /// **'KTV tủ'**
  String get tourRoleLockerTech;

  /// No description provided for @tourRoleDroneTech.
  ///
  /// In vi, this message translates to:
  /// **'KTV drone'**
  String get tourRoleDroneTech;

  /// No description provided for @tourOpenManual.
  ///
  /// In vi, this message translates to:
  /// **'Mở trang HDSD'**
  String get tourOpenManual;

  /// No description provided for @tourManualView.
  ///
  /// In vi, this message translates to:
  /// **'Xem HDSD'**
  String get tourManualView;

  /// No description provided for @tourManualTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn sử dụng (HDSD)'**
  String get tourManualTitle;

  /// No description provided for @tourManualSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi khu chức năng: một câu tóm tắt, ảnh chụp màn hình thật có khoanh đỏ và đánh số, mỗi số một dòng giải thích.'**
  String get tourManualSubtitle;

  /// No description provided for @tourManualOnWeb.
  ///
  /// In vi, this message translates to:
  /// **'Trên web quản trị'**
  String get tourManualOnWeb;

  /// No description provided for @tourManualOnApp.
  ///
  /// In vi, this message translates to:
  /// **'Trên app'**
  String get tourManualOnApp;

  /// No description provided for @tourManualRunOnScreen.
  ///
  /// In vi, this message translates to:
  /// **'Xem trên màn hình'**
  String get tourManualRunOnScreen;

  /// No description provided for @tourManualNoImage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ảnh minh hoạ cho phần này.'**
  String get tourManualNoImage;

  /// No description provided for @tourManualOnKiosk.
  ///
  /// In vi, this message translates to:
  /// **'Tại tủ (kiosk)'**
  String get tourManualOnKiosk;

  /// No description provided for @crOrderToReport.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng cần báo cáo'**
  String get crOrderToReport;

  /// No description provided for @crLockerOfOrder.
  ///
  /// In vi, this message translates to:
  /// **'Tủ của đơn hàng'**
  String get crLockerOfOrder;

  /// No description provided for @crFixedByOrder.
  ///
  /// In vi, this message translates to:
  /// **'Cố định theo đơn'**
  String get crFixedByOrder;

  /// No description provided for @crBoxOfOrder.
  ///
  /// In vi, this message translates to:
  /// **'Ô của đơn hàng'**
  String get crBoxOfOrder;

  /// No description provided for @crBoxInUseByOrder.
  ///
  /// In vi, this message translates to:
  /// **'Ô đang được sử dụng bởi đơn hàng này'**
  String get crBoxInUseByOrder;

  /// No description provided for @galleryCapturedAt.
  ///
  /// In vi, this message translates to:
  /// **'Chụp lúc'**
  String get galleryCapturedAt;

  /// No description provided for @galleryUploadedAt.
  ///
  /// In vi, this message translates to:
  /// **'Tải lên lúc'**
  String get galleryUploadedAt;

  /// No description provided for @qrTestOpenSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi lệnh mở ô'**
  String get qrTestOpenSent;

  /// No description provided for @qrTestOpenRejected.
  ///
  /// In vi, this message translates to:
  /// **'Tủ không nhận lệnh mở ô'**
  String get qrTestOpenRejected;

  /// No description provided for @txNetWithCount.
  ///
  /// In vi, this message translates to:
  /// **'{amount} ({count} GD)'**
  String txNetWithCount(String amount, int count);

  /// No description provided for @roleSwitchTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi vai trò'**
  String get roleSwitchTitle;

  /// No description provided for @roleSwitchSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng: {role}'**
  String roleSwitchSubtitle(String role);

  /// No description provided for @rolePickerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn vai trò'**
  String get rolePickerTitle;

  /// No description provided for @rolePickerMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này có nhiều vai trò. Chọn vai trò để tiếp tục — đổi lại bất cứ lúc nào trong Hồ sơ.'**
  String get rolePickerMessage;

  /// No description provided for @roleCurrentBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng'**
  String get roleCurrentBadge;

  /// No description provided for @roleNameCustomer.
  ///
  /// In vi, this message translates to:
  /// **'Khách hàng'**
  String get roleNameCustomer;

  /// No description provided for @roleNameLockerTech.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên tủ'**
  String get roleNameLockerTech;

  /// No description provided for @roleNameDroneTech.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên drone'**
  String get roleNameDroneTech;

  /// No description provided for @roleNameAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị viên'**
  String get roleNameAdmin;

  /// No description provided for @roleDescCustomer.
  ///
  /// In vi, this message translates to:
  /// **'Gửi hàng, thuê ô, nhận hàng và theo dõi đơn.'**
  String get roleDescCustomer;

  /// No description provided for @roleDescLockerTech.
  ///
  /// In vi, this message translates to:
  /// **'Bảo trì ô tủ, thiết bị IoT và xử lý phiếu sự cố tại tủ.'**
  String get roleDescLockerTech;

  /// No description provided for @roleDescDroneTech.
  ///
  /// In vi, this message translates to:
  /// **'Điều phối, bảo trì drone và xử lý phiếu sự cố drone.'**
  String get roleDescDroneTech;

  /// No description provided for @roleDescAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị hệ thống trên web admin.'**
  String get roleDescAdmin;

  /// No description provided for @roleSwitched.
  ///
  /// In vi, this message translates to:
  /// **'Đã chuyển sang vai trò {role}'**
  String roleSwitched(String role);

  /// No description provided for @bankAutofill.
  ///
  /// In vi, this message translates to:
  /// **'Tự điền số tài khoản, số tiền, nội dung'**
  String get bankAutofill;

  /// No description provided for @techHomeRoleBadge.
  ///
  /// In vi, this message translates to:
  /// **'KTV Tủ'**
  String get techHomeRoleBadge;

  /// No description provided for @dtRoleBadge.
  ///
  /// In vi, this message translates to:
  /// **'KTV Drone'**
  String get dtRoleBadge;

  /// No description provided for @techHomeCellTypeXl.
  ///
  /// In vi, this message translates to:
  /// **'Ô lớn'**
  String get techHomeCellTypeXl;

  /// No description provided for @techHomeMaintenanceNote.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung ghi nhận bảo trì:'**
  String get techHomeMaintenanceNote;

  /// No description provided for @techUiDroneOneTime.
  ///
  /// In vi, this message translates to:
  /// **'Bảo trì 1 lần'**
  String get techUiDroneOneTime;

  /// No description provided for @techUiDroneOneTimePlan.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu bảo trì Drone (1 lần)'**
  String get techUiDroneOneTimePlan;

  /// No description provided for @techUiDroneOneTimeNote.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu bảo trì Drone thực hiện 1 lần; kết quả kiểm tra được lưu vào hồ sơ vận hành.'**
  String get techUiDroneOneTimeNote;

  /// No description provided for @ordCodeHandedOverNote.
  ///
  /// In vi, this message translates to:
  /// **'Mã mở tủ đã được bàn giao cho người nhận qua email. Bạn chỉ có thể xem chi tiết, gia hạn giữ hàng hoặc gửi lại email — không thể tự mở ô.'**
  String get ordCodeHandedOverNote;

  /// No description provided for @ordRentalExtendPaidNote.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã thanh toán: bạn trả phần gia hạn ngay sau bước này, trả xong hạn thuê mới được dời.'**
  String get ordRentalExtendPaidNote;

  /// No description provided for @bankRetryBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tự điền ở {app}?'**
  String bankRetryBannerTitle(String app);

  /// No description provided for @bankRetryBannerDesc.
  ///
  /// In vi, this message translates to:
  /// **'Nếu mạng chậm hoặc {app} yêu cầu FaceID/vân tay/mật khẩu lúc mới mở, hãy đăng nhập xong rồi bấm mở lại hoặc quét mã QR đã lưu.'**
  String bankRetryBannerDesc(String app);

  /// No description provided for @bankReopenApp.
  ///
  /// In vi, this message translates to:
  /// **'Mở lại {app}'**
  String bankReopenApp(String app);

  /// No description provided for @bankSaveQrGuide.
  ///
  /// In vi, this message translates to:
  /// **'Lưu QR & hướng dẫn quét'**
  String get bankSaveQrGuide;

  /// No description provided for @pcTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm hàng tại nhà người gửi'**
  String get pcTitle;

  /// No description provided for @pcIntro.
  ///
  /// In vi, this message translates to:
  /// **'Làm lần lượt: cân kiện → (người gửi trả phụ phí nếu nặng hơn khai báo) → kiểm hàng → người giao ký → nhập mã lấy hàng.'**
  String get pcIntro;

  /// No description provided for @pcStepWeigh.
  ///
  /// In vi, this message translates to:
  /// **'1. Cân kiện'**
  String get pcStepWeigh;

  /// No description provided for @pcWeighHint.
  ///
  /// In vi, this message translates to:
  /// **'Đặt kiện lên cân, chụp ảnh thấy rõ kiện và số trên cân, rồi nhập số gram.'**
  String get pcWeighHint;

  /// No description provided for @pcWeightGrams.
  ///
  /// In vi, this message translates to:
  /// **'Số trên cân (gram)'**
  String get pcWeightGrams;

  /// No description provided for @pcWeightInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số gram lớn hơn 0'**
  String get pcWeightInvalid;

  /// No description provided for @pcScalePhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh kiện trên cân'**
  String get pcScalePhoto;

  /// No description provided for @pcRetakePhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chụp lại'**
  String get pcRetakePhoto;

  /// No description provided for @pcNeedScalePhoto.
  ///
  /// In vi, this message translates to:
  /// **'Cần ảnh kiện trên cân'**
  String get pcNeedScalePhoto;

  /// No description provided for @pcScaleUploadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được ảnh kiện trên cân. Thử lại.'**
  String get pcScaleUploadFailed;

  /// No description provided for @pcWeigh.
  ///
  /// In vi, this message translates to:
  /// **'Lưu số cân'**
  String get pcWeigh;

  /// No description provided for @pcWeighedDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu số cân'**
  String get pcWeighedDone;

  /// No description provided for @pcWeighed.
  ///
  /// In vi, this message translates to:
  /// **'Đã cân {weight} (khai báo {declared}) · lần {count}'**
  String pcWeighed(String weight, String declared, String count);

  /// No description provided for @pcWithinTolerance.
  ///
  /// In vi, this message translates to:
  /// **'Đúng khai báo — không phụ phí.'**
  String get pcWithinTolerance;

  /// No description provided for @pcSurchargeDue.
  ///
  /// In vi, this message translates to:
  /// **'Nặng hơn khai báo: phụ phí {amount}. Người gửi trả bằng QR trên app Lock.R của họ — màn này tự cập nhật khi đã trả.'**
  String pcSurchargeDue(String amount);

  /// No description provided for @pcSurchargePaid.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi đã trả phụ phí {amount}.'**
  String pcSurchargePaid(String amount);

  /// No description provided for @pcWaitingPayment.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ người gửi trả…'**
  String get pcWaitingPayment;

  /// No description provided for @pcSenderRemovesItems.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi bớt hàng — cân lại'**
  String get pcSenderRemovesItems;

  /// No description provided for @pcSenderDeclines.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi không đồng ý trả'**
  String get pcSenderDeclines;

  /// No description provided for @pcDeclineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi không đồng ý phụ phí?'**
  String get pcDeclineTitle;

  /// No description provided for @pcDeclineBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không nhận kiện. Đơn {code} đóng \"giao không hoàn tất\" và người gửi được hoàn toàn bộ tiền đã trả. Không hoàn tác được.'**
  String pcDeclineBody(String code);

  /// No description provided for @pcDeclineDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng đơn · người gửi được hoàn tiền'**
  String get pcDeclineDone;

  /// No description provided for @pcStepInspect.
  ///
  /// In vi, this message translates to:
  /// **'2. Kiểm hàng'**
  String get pcStepInspect;

  /// No description provided for @pcAnomaliesHint.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu điểm bất thường (nếu có):'**
  String get pcAnomaliesHint;

  /// No description provided for @pcAnomalyBoxDented.
  ///
  /// In vi, this message translates to:
  /// **'Hộp móp sẵn'**
  String get pcAnomalyBoxDented;

  /// No description provided for @pcAnomalyBoxTorn.
  ///
  /// In vi, this message translates to:
  /// **'Hộp rách sẵn'**
  String get pcAnomalyBoxTorn;

  /// No description provided for @pcAnomalyWet.
  ///
  /// In vi, this message translates to:
  /// **'Kiện bị ướt'**
  String get pcAnomalyWet;

  /// No description provided for @pcAnomalyPoorPackaging.
  ///
  /// In vi, this message translates to:
  /// **'Đóng gói sơ sài'**
  String get pcAnomalyPoorPackaging;

  /// No description provided for @pcAnomalyNotInspected.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi không cho kiểm hàng'**
  String get pcAnomalyNotInspected;

  /// No description provided for @pcAnomalyOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get pcAnomalyOther;

  /// No description provided for @pcNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú (bắt buộc khi chọn \"Khác\")'**
  String get pcNote;

  /// No description provided for @pcNeedNoteForOther.
  ///
  /// In vi, this message translates to:
  /// **'Ghi rõ điểm bất thường \"Khác\"'**
  String get pcNeedNoteForOther;

  /// No description provided for @pcStepSign.
  ///
  /// In vi, this message translates to:
  /// **'3. Người giao kiện ký xác nhận'**
  String get pcStepSign;

  /// No description provided for @pcSignerName.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên người ký'**
  String get pcSignerName;

  /// No description provided for @pcNeedSignerName.
  ///
  /// In vi, this message translates to:
  /// **'Nhập họ tên người ký'**
  String get pcNeedSignerName;

  /// No description provided for @pcSignHere.
  ///
  /// In vi, this message translates to:
  /// **'Người giao kiện ký vào khung dưới đây.'**
  String get pcSignHere;

  /// No description provided for @pcClearSignature.
  ///
  /// In vi, this message translates to:
  /// **'Ký lại'**
  String get pcClearSignature;

  /// No description provided for @pcNeedSignature.
  ///
  /// In vi, this message translates to:
  /// **'Cần chữ ký của người giao kiện'**
  String get pcNeedSignature;

  /// No description provided for @pcSignatureUploadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được chữ ký lên. Thử lại.'**
  String get pcSignatureUploadFailed;

  /// No description provided for @pcStepCode.
  ///
  /// In vi, this message translates to:
  /// **'4. Mã lấy hàng'**
  String get pcStepCode;

  /// No description provided for @pcFinishWeighFirst.
  ///
  /// In vi, this message translates to:
  /// **'Cân kiện và chờ người gửi trả phụ phí (nếu có) rồi mới nhận kiện.'**
  String get pcFinishWeighFirst;

  /// No description provided for @pcSummaryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm hàng lúc lấy'**
  String get pcSummaryTitle;

  /// No description provided for @pcSummaryWeight.
  ///
  /// In vi, this message translates to:
  /// **'Cân tại nhà: {weight} (khai báo {declared})'**
  String pcSummaryWeight(String weight, String declared);

  /// No description provided for @pcSummarySurcharge.
  ///
  /// In vi, this message translates to:
  /// **'Phụ phí cân lệch: {amount}'**
  String pcSummarySurcharge(String amount);

  /// No description provided for @pcSummarySigner.
  ///
  /// In vi, this message translates to:
  /// **'Người giao ký: {name}'**
  String pcSummarySigner(String name);

  /// No description provided for @pcSummaryAnomalies.
  ///
  /// In vi, this message translates to:
  /// **'Bất thường: {list}'**
  String pcSummaryAnomalies(String list);

  /// No description provided for @pcSummaryNoAnomalies.
  ///
  /// In vi, this message translates to:
  /// **'Không có điểm bất thường'**
  String get pcSummaryNoAnomalies;

  /// No description provided for @pcScalePhotoLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh trên cân'**
  String get pcScalePhotoLabel;

  /// No description provided for @pcSignatureLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chữ ký'**
  String get pcSignatureLabel;

  /// No description provided for @ddPickupSurchargeSender.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên đang ở chỗ bạn. Trả thêm {amount} để kỹ thuật viên nhận kiện, hoặc bớt hàng để cân lại. Không đồng ý thì đơn đóng và bạn được hoàn toàn bộ tiền đã trả.'**
  String ddPickupSurchargeSender(String amount);

  /// No description provided for @ddPickupSurchargeReceiver.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ người gửi trả thêm {amount} để kỹ thuật viên nhận kiện.'**
  String ddPickupSurchargeReceiver(String amount);

  /// No description provided for @ddPickupSurchargeOperator.
  ///
  /// In vi, this message translates to:
  /// **'Chờ người gửi trả thêm {amount} rồi mới nhận kiện.'**
  String ddPickupSurchargeOperator(String amount);

  /// No description provided for @dtDeclinePickupSurchargeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không đồng ý phụ phí?'**
  String get dtDeclinePickupSurchargeTitle;

  /// No description provided for @dtDeclinePickupSurchargeBody.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên sẽ không nhận kiện và đơn {code} đóng lại (giao không hoàn tất). Toàn bộ tiền bạn đã trả được ghi yêu cầu hoàn. Không hoàn tác được.'**
  String dtDeclinePickupSurchargeBody(String code);

  /// No description provided for @dtDeclinePickupSurchargeConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Không đồng ý, đóng đơn'**
  String get dtDeclinePickupSurchargeConfirm;

  /// No description provided for @dtDeclinePickupSurchargeDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng đơn. Tiền bạn đã trả sẽ được hoàn.'**
  String get dtDeclinePickupSurchargeDone;

  /// No description provided for @lcHomeCheck.
  ///
  /// In vi, this message translates to:
  /// **'Lúc lấy tại nhà: cân {weight}'**
  String lcHomeCheck(String weight);

  /// No description provided for @lcHomeAnomalies.
  ///
  /// In vi, this message translates to:
  /// **'Bất thường lúc lấy: {list}'**
  String lcHomeAnomalies(String list);

  /// No description provided for @lcHomeNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú lúc lấy: {note}'**
  String lcHomeNote(String note);

  /// No description provided for @lcMismatchPreview.
  ///
  /// In vi, this message translates to:
  /// **'Lệch {diff} so với lúc lấy (quá sai số {tolerance}) — sau khi nạp sẽ chờ admin duyệt mới được phóng.'**
  String lcMismatchPreview(String diff, String tolerance);

  /// No description provided for @lcLoadingPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh lúc gắn kiện lên drone'**
  String get lcLoadingPhoto;

  /// No description provided for @lcTakeLoadingPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh nạp kiện'**
  String get lcTakeLoadingPhoto;

  /// No description provided for @lcNeedLoadingPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Cần chụp ảnh lúc gắn kiện lên drone'**
  String get lcNeedLoadingPhoto;

  /// No description provided for @lcUploadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được ảnh nạp kiện. Thử lại.'**
  String get lcUploadFailed;

  /// No description provided for @lcOperatorNote.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý cho người vận hành (nếu có)'**
  String get lcOperatorNote;

  /// No description provided for @lcLoadedMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Đã nạp kiện{seal}. Cân ở trạm lệch so với lúc lấy — chờ admin duyệt mới được phóng.'**
  String lcLoadedMismatch(String seal);

  /// No description provided for @lcMismatchPending.
  ///
  /// In vi, this message translates to:
  /// **'Cân ở trạm lệch {diff} so với lúc lấy — chờ admin duyệt mới được phóng.'**
  String lcMismatchPending(String diff);

  /// No description provided for @lcMismatchApproved.
  ///
  /// In vi, this message translates to:
  /// **'Admin đã duyệt cân lệch {diff} — được phóng.'**
  String lcMismatchApproved(String diff);

  /// No description provided for @lcOperatorNoteLine.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý vận hành: {note}'**
  String lcOperatorNoteLine(String note);

  /// No description provided for @commonBackToEditForm.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại sửa'**
  String get commonBackToEditForm;

  /// No description provided for @sendBackToEditQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại sửa thông tin?'**
  String get sendBackToEditQuestion;

  /// No description provided for @sendBackToEditBody.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng chưa được thanh toán. Quay lại sửa thông tin sẽ hủy đơn tạm hiện tại để trả lại ô tủ trong vòng {minutes} phút chờ và giữ nguyên các thông tin bạn đã nhập.'**
  String sendBackToEditBody(Object minutes);

  /// No description provided for @rentBackToEditQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại sửa thông tin?'**
  String get rentBackToEditQuestion;

  /// No description provided for @rentBackToEditBody.
  ///
  /// In vi, this message translates to:
  /// **'Đơn thuê tủ chưa được thanh toán. Quay lại sửa thông tin sẽ hủy đơn tạm hiện tại để trả lại ô tủ trong vòng {minutes} phút chờ và giữ nguyên lựa chọn của bạn.'**
  String rentBackToEditBody(Object minutes);

  /// No description provided for @dbBackToEditUnpaid.
  ///
  /// In vi, this message translates to:
  /// **'Chưa hoàn tất thanh toán. Đơn tạm đã được hủy để bạn chỉnh sửa lại thông tin.'**
  String get dbBackToEditUnpaid;

  /// No description provided for @instCancelledReason.
  ///
  /// In vi, this message translates to:
  /// **'Admin đã huỷ hồ sơ: {reason}'**
  String instCancelledReason(Object reason);

  /// No description provided for @techCabToolsOpen.
  ///
  /// In vi, this message translates to:
  /// **'Điều khiển & nhật ký tủ'**
  String get techCabToolsOpen;

  /// No description provided for @techCabToolsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nắp về gốc, dừng nắp, mở thử ô; xem nhật ký điều khiển và IoT'**
  String get techCabToolsSubtitle;

  /// No description provided for @techCabToolsHint.
  ///
  /// In vi, this message translates to:
  /// **'Lệnh an toàn khi đang sửa tủ. Chỉnh thông số nắp và cấu hình phần cứng do quản trị viên làm trên web.'**
  String get techCabToolsHint;

  /// No description provided for @techCabSafeCommands.
  ///
  /// In vi, this message translates to:
  /// **'Lệnh an toàn'**
  String get techCabSafeCommands;

  /// No description provided for @techCabLidHome.
  ///
  /// In vi, this message translates to:
  /// **'Nắp về gốc'**
  String get techCabLidHome;

  /// No description provided for @techCabLidStop.
  ///
  /// In vi, this message translates to:
  /// **'Dừng nắp'**
  String get techCabLidStop;

  /// No description provided for @techCabTestOpen.
  ///
  /// In vi, this message translates to:
  /// **'Mở thử ô'**
  String get techCabTestOpen;

  /// No description provided for @techCabTestOpenBox.
  ///
  /// In vi, this message translates to:
  /// **'Mở thử ô {box}'**
  String techCabTestOpenBox(Object box);

  /// No description provided for @techCabLidHomeConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Đưa nắp trượt về vị trí gốc? Kiểm tra không có tay hay vật cản trên đường chạy của nắp.'**
  String get techCabLidHomeConfirm;

  /// No description provided for @techCabTestOpenConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Mở thử ô {box}? Ô đang giữ hàng của khách sẽ không mở.'**
  String techCabTestOpenConfirm(Object box);

  /// No description provided for @techCabPickBox.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ô để mở thử'**
  String get techCabPickBox;

  /// No description provided for @techCabNoFreeBox.
  ///
  /// In vi, this message translates to:
  /// **'Không có ô nào mở thử được (ô đang giữ hàng không mở thử).'**
  String get techCabNoFreeBox;

  /// No description provided for @techCabResultOk.
  ///
  /// In vi, this message translates to:
  /// **'Tủ đã nhận lệnh'**
  String get techCabResultOk;

  /// No description provided for @techCabResultTimeout.
  ///
  /// In vi, this message translates to:
  /// **'Tủ không phản hồi — kiểm tra nguồn và mạng của tủ'**
  String get techCabResultTimeout;

  /// No description provided for @techCabResultFailed.
  ///
  /// In vi, this message translates to:
  /// **'Tủ không thực hiện được lệnh: {message}'**
  String techCabResultFailed(Object message);

  /// No description provided for @techCabControlLogs.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký điều khiển'**
  String get techCabControlLogs;

  /// No description provided for @techCabAccessLogs.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký IoT'**
  String get techCabAccessLogs;

  /// No description provided for @techCabLogsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có nhật ký'**
  String get techCabLogsEmpty;

  /// No description provided for @techCabSourceCabinet.
  ///
  /// In vi, this message translates to:
  /// **'Tại tủ'**
  String get techCabSourceCabinet;

  /// No description provided for @techCabSourceRemote.
  ///
  /// In vi, this message translates to:
  /// **'Từ app / web'**
  String get techCabSourceRemote;

  /// No description provided for @techCabBoxLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ô {box}'**
  String techCabBoxLabel(Object box);

  /// No description provided for @techCabActBoxOpen.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô {box}'**
  String techCabActBoxOpen(Object box);

  /// No description provided for @techCabActBoxTest.
  ///
  /// In vi, this message translates to:
  /// **'Mở thử ô {box} bằng QR'**
  String techCabActBoxTest(Object box);

  /// No description provided for @techCabActLidOpen.
  ///
  /// In vi, this message translates to:
  /// **'Mở nắp'**
  String get techCabActLidOpen;

  /// No description provided for @techCabActLidClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng nắp'**
  String get techCabActLidClose;

  /// No description provided for @techCabActLidJog.
  ///
  /// In vi, this message translates to:
  /// **'Chạy nắp {revs} vòng'**
  String techCabActLidJog(Object revs);

  /// No description provided for @techCabActLidTune.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh thông số nắp'**
  String get techCabActLidTune;

  /// No description provided for @techCabCredHardware.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo phần cứng'**
  String get techCabCredHardware;

  /// No description provided for @techCabStatusOk.
  ///
  /// In vi, this message translates to:
  /// **'Thành công'**
  String get techCabStatusOk;

  /// No description provided for @techCabStatusTimeout.
  ///
  /// In vi, this message translates to:
  /// **'Không phản hồi'**
  String get techCabStatusTimeout;

  /// No description provided for @techCabStatusFailed.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi'**
  String get techCabStatusFailed;

  /// No description provided for @techCabErrForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không phụ trách tủ này và không giữ phiếu nào của tủ.'**
  String get techCabErrForbidden;

  /// No description provided for @techCabErrBoxInUse.
  ///
  /// In vi, this message translates to:
  /// **'Ô đang giữ hàng của đơn nên không mở thử. Cần lấy hàng ra thì dùng Mở khẩn cấp.'**
  String get techCabErrBoxInUse;

  /// No description provided for @dtFlightHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử chuyến bay'**
  String get dtFlightHistory;

  /// No description provided for @dtFlightHistoryOf.
  ///
  /// In vi, this message translates to:
  /// **'Các chuyến của {drone}, mới nhất trước'**
  String dtFlightHistoryOf(Object drone);

  /// No description provided for @dtFlightHistoryEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Drone này chưa bay chuyến nào'**
  String get dtFlightHistoryEmpty;

  /// No description provided for @dtFlightHandledByMe.
  ///
  /// In vi, this message translates to:
  /// **'Bạn phụ trách'**
  String get dtFlightHandledByMe;

  /// No description provided for @dtFlightHandledBy.
  ///
  /// In vi, this message translates to:
  /// **'KTV: {name}'**
  String dtFlightHandledBy(Object name);

  /// No description provided for @dtFlightLaunchedAt.
  ///
  /// In vi, this message translates to:
  /// **'Cất cánh {time}'**
  String dtFlightLaunchedAt(Object time);

  /// No description provided for @dtFlightEndedAt.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc {time}'**
  String dtFlightEndedAt(Object time);

  /// No description provided for @dtFlightBattery.
  ///
  /// In vi, this message translates to:
  /// **'Pin lúc cất cánh {percent}%'**
  String dtFlightBattery(Object percent);

  /// No description provided for @dtHistoryLoadMore.
  ///
  /// In vi, this message translates to:
  /// **'Xem thêm'**
  String get dtHistoryLoadMore;

  /// No description provided for @dtOrderHistory.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã xong'**
  String get dtOrderHistory;

  /// No description provided for @dtOrderHistoryHint.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hoàn tất, huỷ hoặc quá hạn mà bạn đã phụ trách, mới nhất trước'**
  String get dtOrderHistoryHint;

  /// No description provided for @dtOrderHistoryEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có đơn nào đã xong'**
  String get dtOrderHistoryEmpty;

  /// No description provided for @dtOrderHistoryUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật {time}'**
  String dtOrderHistoryUpdated(Object time);

  /// No description provided for @dtCommLogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký drone – tủ'**
  String get dtCommLogTitle;

  /// No description provided for @dtCommLogHint.
  ///
  /// In vi, this message translates to:
  /// **'Thông điệp giữa drone và tủ của đơn này, mới nhất trước. Bấm để xem.'**
  String get dtCommLogHint;

  /// No description provided for @dtCommLogEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông điệp nào giữa drone và tủ'**
  String get dtCommLogEmpty;

  /// No description provided for @dtCommLogCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} thông điệp'**
  String dtCommLogCount(Object count);

  /// No description provided for @dtStationPause.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng bay ở trạm này'**
  String get dtStationPause;

  /// No description provided for @dtStationPauseOffDuty.
  ///
  /// In vi, this message translates to:
  /// **'Vào ca để tạm dừng bay ở trạm'**
  String get dtStationPauseOffDuty;

  /// No description provided for @dtStationPauseTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng bay ở {station}?'**
  String dtStationPauseTitle(Object station);

  /// No description provided for @dtStationPauseBody.
  ///
  /// In vi, this message translates to:
  /// **'Drone sẽ không cất cánh hoặc hạ cánh ở trạm này nữa. Chỉ quản trị viên mở lại được; hệ thống báo ngay cho quản trị viên.'**
  String get dtStationPauseBody;

  /// No description provided for @dtStationPauseReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do'**
  String get dtStationPauseReason;

  /// No description provided for @dtStationPauseNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi rõ tình hình (bắt buộc)'**
  String get dtStationPauseNote;

  /// No description provided for @dtStationReasonWeather.
  ///
  /// In vi, this message translates to:
  /// **'Thời tiết xấu'**
  String get dtStationReasonWeather;

  /// No description provided for @dtStationReasonLandingPad.
  ///
  /// In vi, this message translates to:
  /// **'Bãi đáp không an toàn'**
  String get dtStationReasonLandingPad;

  /// No description provided for @dtStationReasonAirspace.
  ///
  /// In vi, this message translates to:
  /// **'Lệnh cấm bay khu vực'**
  String get dtStationReasonAirspace;

  /// No description provided for @dtStationReasonOperational.
  ///
  /// In vi, this message translates to:
  /// **'Lý do vận hành'**
  String get dtStationReasonOperational;

  /// No description provided for @dtStationReasonOther.
  ///
  /// In vi, this message translates to:
  /// **'Lý do khác'**
  String get dtStationReasonOther;

  /// No description provided for @dtStationPauseConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng bay'**
  String get dtStationPauseConfirm;

  /// No description provided for @dtStationPaused.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạm dừng bay ở trạm. Quản trị viên sẽ mở lại khi an toàn.'**
  String get dtStationPaused;

  /// No description provided for @dtStationErrOffDuty.
  ///
  /// In vi, this message translates to:
  /// **'Vào ca trước khi tạm dừng bay ở trạm.'**
  String get dtStationErrOffDuty;

  /// No description provided for @dtStationErrNotYours.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ tạm dừng được trạm của drone mình phụ trách hoặc trạm của chuyến mình đang chạy.'**
  String get dtStationErrNotYours;

  /// No description provided for @dtStationErrAlready.
  ///
  /// In vi, this message translates to:
  /// **'Trạm này đang tạm dừng bay rồi.'**
  String get dtStationErrAlready;

  /// No description provided for @dtStationErrNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi rõ vì sao cần dừng bay ở trạm.'**
  String get dtStationErrNote;

  /// No description provided for @dtErrDroneNotYours.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ KTV phụ trách drone này xem được lịch sử chuyến bay.'**
  String get dtErrDroneNotYours;

  /// No description provided for @dtErrReportRoutedToOther.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu này đã được điều phối riêng cho kỹ thuật viên khác.'**
  String get dtErrReportRoutedToOther;

  /// No description provided for @dtErrOffDutyClaim.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang ngoài ca trực. Vui lòng bật Vào ca trước khi nhận phiếu.'**
  String get dtErrOffDutyClaim;

  /// No description provided for @dtRdSystemReporter.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống'**
  String get dtRdSystemReporter;

  /// No description provided for @dtReportIncidentAction.
  ///
  /// In vi, this message translates to:
  /// **'Báo sự cố drone'**
  String get dtReportIncidentAction;

  /// No description provided for @dtReportIncidentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo sự cố drone'**
  String get dtReportIncidentTitle;

  /// No description provided for @dtReportIncidentIntro.
  ///
  /// In vi, this message translates to:
  /// **'Mở phiếu sự cố mới kèm ảnh hiện trường; drone sẽ chuyển sang Lỗi cho tới khi xử lý xong.'**
  String get dtReportIncidentIntro;

  /// No description provided for @dtReportIncidentSelectDrone.
  ///
  /// In vi, this message translates to:
  /// **'Chọn drone gặp sự cố'**
  String get dtReportIncidentSelectDrone;

  /// No description provided for @dtReportIncidentTitleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề sự cố'**
  String get dtReportIncidentTitleLabel;

  /// No description provided for @dtReportIncidentTitleHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Cánh quạt nứt, lỗi cảm biến độ cao...'**
  String get dtReportIncidentTitleHint;

  /// No description provided for @dtReportIncidentDescLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả chi tiết'**
  String get dtReportIncidentDescLabel;

  /// No description provided for @dtReportIncidentDescHint.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả hiện tượng, mức độ ảnh hưởng...'**
  String get dtReportIncidentDescHint;

  /// No description provided for @dtReportIncidentPhotosLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hiện trường (tuỳ chọn)'**
  String get dtReportIncidentPhotosLabel;

  /// No description provided for @dtReportIncidentNoDrone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có drone nào có thể báo sự cố lúc này (drone đang bay phải báo từ chuyến bay).'**
  String get dtReportIncidentNoDrone;

  /// No description provided for @dtReportIncidentTitleRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần nhập tiêu đề sự cố'**
  String get dtReportIncidentTitleRequired;

  /// No description provided for @dtReportIncidentDescRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần nhập mô tả sự cố'**
  String get dtReportIncidentDescRequired;

  /// No description provided for @dtReportIncidentCreated.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi báo cáo sự cố RPT-{id}'**
  String dtReportIncidentCreated(Object id);

  /// No description provided for @dtReportIncidentCreatedGeneric.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi báo cáo sự cố drone'**
  String get dtReportIncidentCreatedGeneric;

  /// No description provided for @processTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quy trình xử lý'**
  String get processTitle;

  /// No description provided for @processSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Sơ đồ xử lý từng tình huống: mỗi bước ai làm, ở màn hình nào, rẽ nhánh khi nào.'**
  String get processSubtitle;

  /// No description provided for @processMenuSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Sơ đồ xử lý từng tình huống theo vai trò của bạn'**
  String get processMenuSubtitle;

  /// No description provided for @processSearch.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tình huống…'**
  String get processSearch;

  /// No description provided for @processEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không có tình huống nào khớp.'**
  String get processEmpty;

  /// No description provided for @processLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được sơ đồ quy trình. Kiểm tra kết nối rồi thử lại.'**
  String get processLoadError;

  /// No description provided for @processCounts.
  ///
  /// In vi, this message translates to:
  /// **'{steps} bước · {decisions} điểm rẽ nhánh'**
  String processCounts(Object steps, Object decisions);

  /// No description provided for @processVersion.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản {version} · {date}'**
  String processVersion(Object version, Object date);

  /// No description provided for @processRoleOf.
  ///
  /// In vi, this message translates to:
  /// **'Quy trình xử lý · {role}'**
  String processRoleOf(Object role);

  /// No description provided for @processActorYou.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get processActorYou;

  /// No description provided for @processActorSystem.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống'**
  String get processActorSystem;

  /// No description provided for @processActorCustomer.
  ///
  /// In vi, this message translates to:
  /// **'Khách'**
  String get processActorCustomer;

  /// No description provided for @processActorAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Admin'**
  String get processActorAdmin;

  /// No description provided for @processActorLockerTech.
  ///
  /// In vi, this message translates to:
  /// **'KTV tủ'**
  String get processActorLockerTech;

  /// No description provided for @processActorDroneTech.
  ///
  /// In vi, this message translates to:
  /// **'KTV drone'**
  String get processActorDroneTech;

  /// No description provided for @processDecision.
  ///
  /// In vi, this message translates to:
  /// **'Quyết định'**
  String get processDecision;

  /// No description provided for @processTapHint.
  ///
  /// In vi, this message translates to:
  /// **'Chạm vào một bước để mở màn hình hoặc xem hướng dẫn từng bước.'**
  String get processTapHint;

  /// No description provided for @processRecommended.
  ///
  /// In vi, this message translates to:
  /// **'Khuyến nghị'**
  String get processRecommended;

  /// No description provided for @processEndsHere.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc'**
  String get processEndsHere;

  /// No description provided for @processEndsDone.
  ///
  /// In vi, this message translates to:
  /// **'Xong việc'**
  String get processEndsDone;

  /// No description provided for @processOpenScreen.
  ///
  /// In vi, this message translates to:
  /// **'Mở màn hình này'**
  String get processOpenScreen;

  /// No description provided for @processRunGuide.
  ///
  /// In vi, this message translates to:
  /// **'Xem hướng dẫn từng bước'**
  String get processRunGuide;

  /// No description provided for @processOpenManual.
  ///
  /// In vi, this message translates to:
  /// **'Xem HDSD'**
  String get processOpenManual;

  /// No description provided for @processOnWeb.
  ///
  /// In vi, this message translates to:
  /// **'Bước này làm trên web quản trị.'**
  String get processOnWeb;

  /// No description provided for @processSources.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn: tài liệu kho tri thức {files}.'**
  String processSources(Object files);

  /// No description provided for @processView.
  ///
  /// In vi, this message translates to:
  /// **'Xem quy trình xử lý'**
  String get processView;

  /// No description provided for @schedFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả ({count})'**
  String schedFilterAll(Object count);

  /// No description provided for @schedFilterOngoing.
  ///
  /// In vi, this message translates to:
  /// **'Đang hiệu lực ({count})'**
  String schedFilterOngoing(Object count);

  /// No description provided for @schedFilterUpcoming.
  ///
  /// In vi, this message translates to:
  /// **'Chưa bắt đầu ({count})'**
  String schedFilterUpcoming(Object count);

  /// No description provided for @schedFilterEnded.
  ///
  /// In vi, this message translates to:
  /// **'Đã kết thúc ({count})'**
  String schedFilterEnded(Object count);

  /// No description provided for @schedFilterSubstitute.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra thay ({count})'**
  String schedFilterSubstitute(Object count);

  /// No description provided for @schedFilterReassigned.
  ///
  /// In vi, this message translates to:
  /// **'Đã chuyển KTV ({count})'**
  String schedFilterReassigned(Object count);

  /// No description provided for @schedOtherTechnician.
  ///
  /// In vi, this message translates to:
  /// **'KTV khác'**
  String get schedOtherTechnician;

  /// No description provided for @schedReassignedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã phân công KTV khác'**
  String get schedReassignedLabel;

  /// No description provided for @schedSubstituteDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã kiểm tra thay'**
  String get schedSubstituteDone;

  /// No description provided for @schedSubstituteOnce.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra thay 1 lần'**
  String get schedSubstituteOnce;

  /// No description provided for @schedSubstitutedAway.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ này đã giao KTV khác'**
  String get schedSubstitutedAway;

  /// No description provided for @schedLifecycleOngoing.
  ///
  /// In vi, this message translates to:
  /// **'Đang hiệu lực'**
  String get schedLifecycleOngoing;

  /// No description provided for @schedLifecycleEnded.
  ///
  /// In vi, this message translates to:
  /// **'Đã kết thúc'**
  String get schedLifecycleEnded;

  /// No description provided for @schedDeletedBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá lịch'**
  String get schedDeletedBadge;

  /// No description provided for @schedDeletedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Lịch đã bị QTV xoá lúc {time}, không còn nhắc kiểm tra.'**
  String schedDeletedNotice(Object time);

  /// No description provided for @schedDeletedNoticeNoTime.
  ///
  /// In vi, this message translates to:
  /// **'Lịch đã bị QTV xoá, không còn nhắc kiểm tra.'**
  String get schedDeletedNoticeNoTime;

  /// No description provided for @schedDeletedReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do: {reason}'**
  String schedDeletedReason(Object reason);

  /// No description provided for @schedLifecycleUpcoming.
  ///
  /// In vi, this message translates to:
  /// **'Chưa bắt đầu'**
  String get schedLifecycleUpcoming;

  /// No description provided for @schedEndDate.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc: {date}'**
  String schedEndDate(Object date);

  /// No description provided for @schedLastDoneByYou.
  ///
  /// In vi, this message translates to:
  /// **'Lần gần nhất bạn làm: {date}'**
  String schedLastDoneByYou(Object date);

  /// No description provided for @schedLastInspectedByYou.
  ///
  /// In vi, this message translates to:
  /// **'Lần gần nhất bạn kiểm tra: {date}'**
  String schedLastInspectedByYou(Object date);

  /// No description provided for @schedSubstituteDoneAt.
  ///
  /// In vi, this message translates to:
  /// **'Bạn kiểm tra thay: {date}'**
  String schedSubstituteDoneAt(Object date);

  /// No description provided for @schedLastDone.
  ///
  /// In vi, this message translates to:
  /// **'Lần gần nhất: {date}'**
  String schedLastDone(Object date);

  /// No description provided for @schedAwaitingAdminConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Chờ QTV xác nhận'**
  String get schedAwaitingAdminConfirm;

  /// No description provided for @schedReassignedTo.
  ///
  /// In vi, this message translates to:
  /// **'Đã phân công cho {name} · Bạn chỉ xem được lịch sử bạn đã làm'**
  String schedReassignedTo(Object name);

  /// No description provided for @schedViewHistory.
  ///
  /// In vi, this message translates to:
  /// **'Xem lịch sử'**
  String get schedViewHistory;

  /// No description provided for @schedReassignedBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã chuyển KTV'**
  String get schedReassignedBadge;

  /// No description provided for @schedHandleReport.
  ///
  /// In vi, this message translates to:
  /// **'Xử lý phiếu RPT-{id}'**
  String schedHandleReport(Object id);

  /// No description provided for @schedOtherTechThisPeriod.
  ///
  /// In vi, this message translates to:
  /// **'KTV khác làm kỳ này'**
  String get schedOtherTechThisPeriod;

  /// No description provided for @schedAwaitingAdminRecord.
  ///
  /// In vi, this message translates to:
  /// **'Chờ QTV ghi nhận'**
  String get schedAwaitingAdminRecord;

  /// No description provided for @schedNotDue.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đến hạn'**
  String get schedNotDue;

  /// No description provided for @schedDueSchedules.
  ///
  /// In vi, this message translates to:
  /// **'Lịch bảo trì định kỳ đến hạn ({count})'**
  String schedDueSchedules(Object count);

  /// No description provided for @schedLockerNumber.
  ///
  /// In vi, this message translates to:
  /// **'Tủ #{id}'**
  String schedLockerNumber(Object id);

  /// No description provided for @schedAssignedToYou.
  ///
  /// In vi, this message translates to:
  /// **'Lịch được phân công cho bạn ({count})'**
  String schedAssignedToYou(Object count);

  /// No description provided for @schedAllKiosks.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả tủ Kiosk ({count})'**
  String schedAllKiosks(Object count);

  /// No description provided for @schedEmptyOngoing.
  ///
  /// In vi, this message translates to:
  /// **'Không có lịch nào đang hiệu lực'**
  String get schedEmptyOngoing;

  /// No description provided for @schedEmptyUpcoming.
  ///
  /// In vi, this message translates to:
  /// **'Không có lịch nào chưa bắt đầu'**
  String get schedEmptyUpcoming;

  /// No description provided for @schedEmptyEnded.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch nào đã kết thúc'**
  String get schedEmptyEnded;

  /// No description provided for @schedEmptyReassigned.
  ///
  /// In vi, this message translates to:
  /// **'Không có lịch nào đã chuyển sang KTV khác'**
  String get schedEmptyReassigned;

  /// No description provided for @schedEmptySubstitute.
  ///
  /// In vi, this message translates to:
  /// **'Không có kỳ nào được giao kiểm tra thay'**
  String get schedEmptySubstitute;

  /// No description provided for @schedAssignedToOther.
  ///
  /// In vi, this message translates to:
  /// **'Lịch đã được phân công cho KTV khác ({name})'**
  String schedAssignedToOther(Object name);

  /// No description provided for @schedPeriodGivenTo.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ quá hạn này đã được Admin giao cho {name}'**
  String schedPeriodGivenTo(Object name);

  /// No description provided for @schedSubstituteDoneNext.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã kiểm tra thay kỳ được giao — các kỳ sau do {name} phụ trách'**
  String schedSubstituteDoneNext(Object name);

  /// No description provided for @schedAssignedToOtherTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch đã được phân công cho KTV khác'**
  String get schedAssignedToOtherTitle;

  /// No description provided for @schedPlanOwnedBy.
  ///
  /// In vi, this message translates to:
  /// **'Kế hoạch này hiện do {name} phụ trách. Bạn chỉ xem được lịch sử các lần kiểm tra do chính bạn đã thực hiện trước đây.'**
  String schedPlanOwnedBy(Object name);

  /// No description provided for @schedAwaitingAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Chờ quản trị viên ghi nhận'**
  String get schedAwaitingAdmin;

  /// No description provided for @schedStartDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày bắt đầu:'**
  String get schedStartDateLabel;

  /// No description provided for @schedEndDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày kết thúc:'**
  String get schedEndDateLabel;

  /// No description provided for @schedPeriodDueLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hạn kỳ kiểm tra:'**
  String get schedPeriodDueLabel;

  /// No description provided for @schedNoRepeat.
  ///
  /// In vi, this message translates to:
  /// **'Không lặp thêm'**
  String get schedNoRepeat;

  /// No description provided for @schedAssignedToName.
  ///
  /// In vi, this message translates to:
  /// **'Đã phân công cho: {name}'**
  String schedAssignedToName(Object name);

  /// No description provided for @schedYourLastInspectionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lần kiểm tra gần nhất của bạn:'**
  String get schedYourLastInspectionLabel;

  /// No description provided for @schedLastInspectionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lần gần nhất:'**
  String get schedLastInspectionLabel;

  /// No description provided for @schedYourHistoryCount.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử bạn đã kiểm tra ({count} lần)'**
  String schedYourHistoryCount(Object count);

  /// No description provided for @schedYourHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử bạn đã kiểm tra'**
  String get schedYourHistory;

  /// No description provided for @schedTimes.
  ///
  /// In vi, this message translates to:
  /// **'{count} lần'**
  String schedTimes(Object count);

  /// No description provided for @schedAssignedOnlyYourHistory.
  ///
  /// In vi, this message translates to:
  /// **'Đã phân công cho {name} — chỉ xem lịch sử của bạn'**
  String schedAssignedOnlyYourHistory(Object name);

  /// No description provided for @schedRecordedAwaitingAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận kiểm tra — Chờ quản trị viên xác nhận'**
  String get schedRecordedAwaitingAdmin;

  /// No description provided for @schedPlanEnded.
  ///
  /// In vi, this message translates to:
  /// **'Kế hoạch kiểm tra đã kết thúc'**
  String get schedPlanEnded;

  /// No description provided for @schedNotDueUntil.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đến hạn kiểm tra ({date})'**
  String schedNotDueUntil(Object date);

  /// No description provided for @schedLatestRound.
  ///
  /// In vi, this message translates to:
  /// **'Lần gần nhất (#{n})'**
  String schedLatestRound(Object n);

  /// No description provided for @schedRound.
  ///
  /// In vi, this message translates to:
  /// **'Lần #{n}'**
  String schedRound(Object n);

  /// No description provided for @schedSubstituteTechnician.
  ///
  /// In vi, this message translates to:
  /// **'KTV thay thế'**
  String get schedSubstituteTechnician;

  /// No description provided for @schedRelatedTicketResolved.
  ///
  /// In vi, this message translates to:
  /// **'Đã xử lý xong phiếu sự cố liên quan'**
  String get schedRelatedTicketResolved;

  /// No description provided for @schedRemediatedAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời điểm khắc phục: {time}'**
  String schedRemediatedAt(Object time);

  /// No description provided for @schedReasonText.
  ///
  /// In vi, this message translates to:
  /// **'Lý do: {reason}'**
  String schedReasonText(Object reason);

  /// No description provided for @schedReportResolved.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu sự cố RPT-{id} (Đã xử lý)'**
  String schedReportResolved(Object id);

  /// No description provided for @schedViewReport.
  ///
  /// In vi, this message translates to:
  /// **'Xem phiếu sự cố RPT-{id}'**
  String schedViewReport(Object id);

  /// No description provided for @schedResolveBeforeReview.
  ///
  /// In vi, this message translates to:
  /// **'Cần xử lý xong phiếu sự cố RPT-{id} trước khi quản trị viên ghi nhận kết quả cuối cùng.'**
  String schedResolveBeforeReview(Object id);

  /// No description provided for @schedNotRecordedByAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả chưa được ghi nhận từ quản trị viên.'**
  String get schedNotRecordedByAdmin;

  /// No description provided for @schedAdministrator.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị viên'**
  String get schedAdministrator;

  /// No description provided for @schedReviewedByAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị viên đã nghiệm thu'**
  String get schedReviewedByAdmin;

  /// No description provided for @schedConfirmedBy.
  ///
  /// In vi, this message translates to:
  /// **'Người xác nhận: {name} · {time}'**
  String schedConfirmedBy(Object name, Object time);

  /// No description provided for @schedAdminNote.
  ///
  /// In vi, this message translates to:
  /// **'Nhận xét QTV: \"{note}\"'**
  String schedAdminNote(Object note);

  /// No description provided for @schedAdminPhotos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh quản trị viên nghiệm thu'**
  String get schedAdminPhotos;

  /// No description provided for @counterPickupAwaitingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đồ sắp được mang về quầy'**
  String get counterPickupAwaitingTitle;

  /// No description provided for @counterPickupAwaitingBody.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã quá hạn lấy hàng nên không lấy tại tủ được nữa. Kỹ thuật viên phụ trách tủ đã được giao lấy đồ ra và mang về quầy bên dưới. Bạn sẽ nhận thông báo (app và email) khi đồ tới quầy — chưa cần tới ngay.'**
  String get counterPickupAwaitingBody;

  /// No description provided for @counterPickupInTransitTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đồ đang được mang về quầy'**
  String get counterPickupInTransitTitle;

  /// No description provided for @counterPickupInTransitBody.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên đã lấy đồ ra khỏi tủ và đang mang về quầy. Bạn sẽ nhận thông báo khi quầy đã nhận đồ.'**
  String get counterPickupInTransitBody;

  /// No description provided for @counterPickupReadyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đồ đã ở quầy, mời bạn tới nhận'**
  String get counterPickupReadyTitle;

  /// No description provided for @counterPickupReadyBody.
  ///
  /// In vi, this message translates to:
  /// **'Tới quầy bên dưới, đọc 4 số cuối điện thoại đã đăng ký để nhân viên đối chiếu. Nhân viên chụp ảnh lúc trao đồ rồi hoàn tất đơn.'**
  String get counterPickupReadyBody;

  /// No description provided for @counterPickupOrderLine.
  ///
  /// In vi, this message translates to:
  /// **'Đơn {code}'**
  String counterPickupOrderLine(Object code);

  /// No description provided for @counterPickupPlaceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quầy nhận đồ'**
  String get counterPickupPlaceLabel;

  /// No description provided for @counterPickupPlaceUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Quầy cửa hàng của tủ'**
  String get counterPickupPlaceUnknown;

  /// No description provided for @counterPickupDirections.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đường'**
  String get counterPickupDirections;

  /// No description provided for @counterPickupCall.
  ///
  /// In vi, this message translates to:
  /// **'Gọi {phone}'**
  String counterPickupCall(Object phone);

  /// No description provided for @counterPickupBring.
  ///
  /// In vi, this message translates to:
  /// **'Mang theo điện thoại đã đăng ký. Số tiền còn thiếu (nếu có) thanh toán trong app hoặc tại quầy.'**
  String get counterPickupBring;

  /// No description provided for @counterPickupPay.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán {amount}'**
  String counterPickupPay(Object amount);

  /// No description provided for @storageRetrievalAddPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chụp đồ đã lấy ra'**
  String get storageRetrievalAddPhoto;

  /// No description provided for @storageRetrievalPhotoHint.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc ít nhất 1 ảnh đồ vừa lấy ra khỏi ô.'**
  String get storageRetrievalPhotoHint;

  /// No description provided for @storageRetrievalPhotoRequired.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ít nhất 1 ảnh đồ đã lấy ra trước khi xác nhận.'**
  String get storageRetrievalPhotoRequired;

  /// No description provided for @storageRetrievalNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú (tuỳ chọn)'**
  String get storageRetrievalNote;

  /// No description provided for @storageRetrievalDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã lấy hàng'**
  String get storageRetrievalDone;

  /// No description provided for @storageRetrievalDoneSnack.
  ///
  /// In vi, this message translates to:
  /// **'Đã cho vào kho. Admin sẽ xác nhận lưu kho rồi báo khách.'**
  String get storageRetrievalDoneSnack;

  /// No description provided for @storageRetrievalMissingHint.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô mà không thấy đồ: đừng bấm \"Đã lấy hàng\" — báo hỏng ô và báo quản trị viên.'**
  String get storageRetrievalMissingHint;

  /// No description provided for @storageStepRetrieve.
  ///
  /// In vi, this message translates to:
  /// **'Lấy hàng ra khỏi ô'**
  String get storageStepRetrieve;

  /// No description provided for @storageStepDeliver.
  ///
  /// In vi, this message translates to:
  /// **'Mang về kho tại quầy'**
  String get storageStepDeliver;

  /// No description provided for @storageCodeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP mở ô (nhập trên màn hình tủ)'**
  String get storageCodeLabel;

  /// No description provided for @storageCodeCopy.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép mã'**
  String get storageCodeCopy;

  /// No description provided for @storageCodeExpired.
  ///
  /// In vi, this message translates to:
  /// **'Mã đã hết hạn hoặc chưa có'**
  String get storageCodeExpired;

  /// No description provided for @storageCodeExpiresAt.
  ///
  /// In vi, this message translates to:
  /// **'Hết hạn lúc {time}'**
  String storageCodeExpiresAt(Object time);

  /// No description provided for @storageCodeHint.
  ///
  /// In vi, this message translates to:
  /// **'Trên màn hình tủ chọn \"Mở tủ / Nhận đồ\", nhập mã để mở đúng ô của đơn.'**
  String get storageCodeHint;

  /// No description provided for @storageCodeRenew.
  ///
  /// In vi, this message translates to:
  /// **'Cấp mã mới'**
  String get storageCodeRenew;

  /// No description provided for @storageDeliveryAddPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chụp đồ đã cho vào kho'**
  String get storageDeliveryAddPhoto;

  /// No description provided for @storageDeliveryPhotoHint.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc ít nhất 1 ảnh đồ đã nằm trong kho.'**
  String get storageDeliveryPhotoHint;

  /// No description provided for @storageDeliveryPhotoRequired.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ít nhất 1 ảnh đồ đã cho vào kho trước khi xác nhận.'**
  String get storageDeliveryPhotoRequired;

  /// No description provided for @storageDeliveryDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã cho vào kho'**
  String get storageDeliveryDone;

  /// No description provided for @storageTransferButton.
  ///
  /// In vi, this message translates to:
  /// **'Xin chuyển giao'**
  String get storageTransferButton;

  /// No description provided for @storageTransferTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xin chuyển giao việc'**
  String get storageTransferTitle;

  /// No description provided for @storageTransferReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do (nghỉ, bận…)'**
  String get storageTransferReason;

  /// No description provided for @storageTransferSend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi yêu cầu'**
  String get storageTransferSend;

  /// No description provided for @storageRecordTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ phiếu mang đồ quá hạn về kho'**
  String get storageRecordTitle;

  /// No description provided for @storageTaskContent.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung công việc:'**
  String get storageTaskContent;

  /// No description provided for @storageOpenFlow.
  ///
  /// In vi, this message translates to:
  /// **'Lấy đồ & mang về kho'**
  String get storageOpenFlow;

  /// No description provided for @storageActionRetrieve.
  ///
  /// In vi, this message translates to:
  /// **'Lấy đồ'**
  String get storageActionRetrieve;

  /// No description provided for @storageActionDeliver.
  ///
  /// In vi, this message translates to:
  /// **'Cho vào kho'**
  String get storageActionDeliver;

  /// No description provided for @storageTransferPending.
  ///
  /// In vi, this message translates to:
  /// **'Đã xin chuyển giao ({reason}). Chờ admin giao KTV khác — trong lúc chờ, việc vẫn tính hạn cho bạn.'**
  String storageTransferPending(Object reason);

  /// No description provided for @techDroneReturnsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Drone đang bay về trạm của bạn ({count})'**
  String techDroneReturnsTitle(int count);

  /// No description provided for @techDroneReturnsHint.
  ///
  /// In vi, this message translates to:
  /// **'Khi drone đáp ở bãi đáp của tủ, đọc mức pin trên drone rồi bấm \"Drone đã về trạm\". KTV drone đã phóng chuyến cũng xác nhận được — ai bấm trước thì chuyến được ghi nhận.'**
  String get techDroneReturnsHint;

  /// No description provided for @techDroneReturnDrone.
  ///
  /// In vi, this message translates to:
  /// **'Drone {drone} · đơn {order}'**
  String techDroneReturnDrone(Object drone, Object order);

  /// No description provided for @techDroneReturnLaunchedBy.
  ///
  /// In vi, this message translates to:
  /// **'KTV drone phóng chuyến: {name}'**
  String techDroneReturnLaunchedBy(Object name);

  /// No description provided for @ddCounterTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đồ đã chuyển về quầy'**
  String get ddCounterTitle;

  /// No description provided for @ddCounterReceiver.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã quá hạn lấy tại tủ nên kỹ thuật viên mang đồ về quầy cửa hàng của tủ. Lock.R sẽ báo khi đồ đã tới quầy; khi tới nhận, mang theo điện thoại có số đã ghi trên đơn để nhân viên đối chiếu.'**
  String get ddCounterReceiver;

  /// No description provided for @ordNewBoxOpenedAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian mở ô mới bỏ đồ'**
  String get ordNewBoxOpenedAt;

  /// No description provided for @techHomeForceOpenNewBoxBtn.
  ///
  /// In vi, this message translates to:
  /// **'Mở khẩn cấp ô mới'**
  String get techHomeForceOpenNewBoxBtn;

  /// No description provided for @techHomeForceOpenNewBoxCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô mới {box} để bỏ đồ'**
  String techHomeForceOpenNewBoxCardTitle(Object box);

  /// No description provided for @techHomeForceOpenNewBoxCardHint.
  ///
  /// In vi, this message translates to:
  /// **'Mở khẩn cấp ô mới để bỏ đồ của khách vào trước khi xác nhận điều chuyển.'**
  String get techHomeForceOpenNewBoxCardHint;

  /// No description provided for @techHomeForceOpenNewBoxOpened.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở ô mới {box}'**
  String techHomeForceOpenNewBoxOpened(Object box);

  /// No description provided for @techHomeForceOpenNewBoxTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mở khẩn cấp ô mới {box}'**
  String techHomeForceOpenNewBoxTitle(Object box);

  /// No description provided for @techHomeForceOpenNewBoxHintWithTicket.
  ///
  /// In vi, this message translates to:
  /// **'Ô mới được mở bằng lệnh Master để bỏ đồ điều chuyển. Lý do, ghi chú và ảnh được lưu vào nhật ký phiếu RPT-{id}.'**
  String techHomeForceOpenNewBoxHintWithTicket(Object id);

  /// No description provided for @techHomeForceOpenNewBoxHint.
  ///
  /// In vi, this message translates to:
  /// **'Ô mới được mở bằng lệnh Master để bỏ đồ điều chuyển và ghi vào nhật ký truy cập.'**
  String get techHomeForceOpenNewBoxHint;

  /// No description provided for @techHomeForceOpenReasonRelocate.
  ///
  /// In vi, this message translates to:
  /// **'Mở ô mới để bỏ hàng điều chuyển'**
  String get techHomeForceOpenReasonRelocate;

  /// No description provided for @tagEmergencyOpen.
  ///
  /// In vi, this message translates to:
  /// **'[MỞ KHẨN CẤP]'**
  String get tagEmergencyOpen;

  /// No description provided for @tagEmergencyOpenNewBox.
  ///
  /// In vi, this message translates to:
  /// **'[MỞ KHẨN CẤP Ô MỚI]'**
  String get tagEmergencyOpenNewBox;

  /// No description provided for @techRecErrTargetBoxSame.
  ///
  /// In vi, this message translates to:
  /// **'Ô đích phải khác ô gặp sự cố.'**
  String get techRecErrTargetBoxSame;

  /// No description provided for @techRecErrForceOpenBoxMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu chỉ cho mở ô đã báo — ô khác hãy mở ở Kiểm tra tủ.'**
  String get techRecErrForceOpenBoxMismatch;

  /// No description provided for @recvPayOvertimeAndOpen.
  ///
  /// In vi, this message translates to:
  /// **'Trả phí quá hạn ({amount}) & mở ô'**
  String recvPayOvertimeAndOpen(Object amount);

  /// No description provided for @recvOverdueFeeDue.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã quá hạn lấy — trả phí quá hạn {amount} để mở ô.'**
  String recvOverdueFeeDue(Object amount);

  /// No description provided for @recvPayOvertimeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trả phí quá hạn'**
  String get recvPayOvertimeTitle;

  /// No description provided for @recvPayOvertimeBody.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã quá hạn lấy hàng nên mã tạm không mở được ô. Trả {amount} bằng VietQR, xong app mở ô cho bạn. Phí tính tới lúc trả; sau {minutes} phút chưa lấy thì phí tính tiếp.'**
  String recvPayOvertimeBody(Object amount, Object minutes);

  /// No description provided for @recvOvertimePaidOpening.
  ///
  /// In vi, this message translates to:
  /// **'Đã trả phí quá hạn — mở ô để lấy hàng.'**
  String get recvOvertimePaidOpening;

  /// No description provided for @ordPayOvertimeForReceiver.
  ///
  /// In vi, this message translates to:
  /// **'Trả phí quá hạn thay người nhận ({amount})'**
  String ordPayOvertimeForReceiver(Object amount);

  /// No description provided for @ordPayForReceiverTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trả phí quá hạn thay người nhận'**
  String get ordPayForReceiverTitle;

  /// No description provided for @ordPayForReceiverBody.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận chưa lấy hàng nên mã tạm không mở được ô. Bạn trả {amount} bằng VietQR. Bạn không mở ô — người nhận được báo và lấy hàng bằng mã cũ. Phí tính tới lúc trả; sau {minutes} phút người nhận chưa lấy thì phí tính tiếp.'**
  String ordPayForReceiverBody(Object amount, Object minutes);

  /// No description provided for @ordPaidForReceiver.
  ///
  /// In vi, this message translates to:
  /// **'Đã trả phí quá hạn — người nhận đã được báo để lấy hàng.'**
  String get ordPaidForReceiver;

  /// No description provided for @techRecMapTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bản đồ vị trí sự cố'**
  String get techRecMapTitle;

  /// No description provided for @techRecMapPinDrop.
  ///
  /// In vi, this message translates to:
  /// **'Điểm rơi'**
  String get techRecMapPinDrop;

  /// No description provided for @techRecMapPinStall.
  ///
  /// In vi, this message translates to:
  /// **'Drone dừng'**
  String get techRecMapPinStall;

  /// No description provided for @techRecMapPinYou.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get techRecMapPinYou;

  /// No description provided for @techRecMapPinRecovered.
  ///
  /// In vi, this message translates to:
  /// **'Điểm tìm thấy'**
  String get techRecMapPinRecovered;

  /// No description provided for @techRecMapPinStation.
  ///
  /// In vi, this message translates to:
  /// **'Trạm nhận'**
  String get techRecMapPinStation;

  /// No description provided for @techRecMapFit.
  ///
  /// In vi, this message translates to:
  /// **'Xem toàn cảnh'**
  String get techRecMapFit;

  /// No description provided for @techRecMapLiveRoute.
  ///
  /// In vi, this message translates to:
  /// **'Đường đi tới sự cố'**
  String get techRecMapLiveRoute;

  /// No description provided for @techRecMapHint.
  ///
  /// In vi, this message translates to:
  /// **'Chụm hai ngón để phóng to · Bấm nút bên dưới để dẫn đường chi tiết'**
  String get techRecMapHint;

  /// No description provided for @techRecMapEta.
  ///
  /// In vi, this message translates to:
  /// **'{distance} · ~{minutes} phút'**
  String techRecMapEta(Object distance, Object minutes);

  /// No description provided for @recvStorageStageAwaiting.
  ///
  /// In vi, this message translates to:
  /// **'Chờ mang về quầy'**
  String get recvStorageStageAwaiting;

  /// No description provided for @recvStorageStageInTransit.
  ///
  /// In vi, this message translates to:
  /// **'Đang mang về quầy'**
  String get recvStorageStageInTransit;

  /// No description provided for @recvStorageStageAtCounter.
  ///
  /// In vi, this message translates to:
  /// **'Chờ nhận tại quầy'**
  String get recvStorageStageAtCounter;

  /// No description provided for @recvNotReceivedYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nhận hàng'**
  String get recvNotReceivedYet;

  /// No description provided for @recvCancelledShort.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã huỷ'**
  String get recvCancelledShort;

  /// No description provided for @recvStorageCardAwaiting.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn lấy tại tủ nên hàng được chuyển về quầy. Bạn sẽ được báo khi hàng tới quầy.'**
  String get recvStorageCardAwaiting;

  /// No description provided for @recvStorageCardInTransit.
  ///
  /// In vi, this message translates to:
  /// **'Hàng đang được mang về quầy. Bạn sẽ được báo khi quầy nhận hàng.'**
  String get recvStorageCardInTransit;

  /// No description provided for @recvStorageCardAtCounter.
  ///
  /// In vi, this message translates to:
  /// **'Hàng đã ở quầy. Tới quầy, đọc 4 số cuối điện thoại người nhận để nhận hàng.'**
  String get recvStorageCardAtCounter;

  /// No description provided for @recvStorageCardFeeUnpaid.
  ///
  /// In vi, this message translates to:
  /// **'Phí lưu kho chưa thanh toán — bạn tự trả được trên app, không cần chờ người gửi.'**
  String get recvStorageCardFeeUnpaid;

  /// No description provided for @recvStorageFeeDue.
  ///
  /// In vi, this message translates to:
  /// **'Còn {amount} phí lưu kho chưa thanh toán. Bạn trả ngay trên app (không cần chờ người gửi) hoặc trả tại quầy khi nhận hàng.'**
  String recvStorageFeeDue(Object amount);

  /// No description provided for @recvStorageFeePaid.
  ///
  /// In vi, this message translates to:
  /// **'Phí lưu kho đã thanh toán đủ — tới quầy chỉ cần nhận hàng.'**
  String get recvStorageFeePaid;

  /// No description provided for @recvStorageBring.
  ///
  /// In vi, this message translates to:
  /// **'Khi tới quầy, đọc 4 số cuối số điện thoại người nhận trên đơn ({last4}) để nhân viên đối chiếu và trao hàng.'**
  String recvStorageBring(Object last4);

  /// No description provided for @recvStorageBringNoPhone.
  ///
  /// In vi, this message translates to:
  /// **'Khi tới quầy, đọc 4 số cuối số điện thoại người nhận trên đơn để nhân viên đối chiếu và trao hàng.'**
  String get recvStorageBringNoPhone;

  /// No description provided for @recvStorageViewCounter.
  ///
  /// In vi, this message translates to:
  /// **'Xem quầy & chỉ đường'**
  String get recvStorageViewCounter;

  /// No description provided for @recvPayStorageFee.
  ///
  /// In vi, this message translates to:
  /// **'Trả phí lưu kho {amount}'**
  String recvPayStorageFee(Object amount);

  /// No description provided for @recvPayStorageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trả phí lưu kho?'**
  String get recvPayStorageTitle;

  /// No description provided for @recvPayStorageBody.
  ///
  /// In vi, this message translates to:
  /// **'Hàng đã quá hạn lấy tại tủ nên được chuyển về quầy. Bạn chuyển {amount} bằng VietQR thay người gửi; xong, người gửi được báo là phí đã trả và bạn tới quầy chỉ cần đọc 4 số cuối điện thoại để nhận hàng.'**
  String recvPayStorageBody(Object amount);

  /// No description provided for @recvStorageFeeDesc.
  ///
  /// In vi, this message translates to:
  /// **'Phí lưu kho'**
  String get recvStorageFeeDesc;

  /// No description provided for @recvStoragePaidToast.
  ///
  /// In vi, this message translates to:
  /// **'Đã thanh toán phí lưu kho. Mời bạn tới quầy nhận hàng khi hàng đã ở quầy.'**
  String get recvStoragePaidToast;

  /// No description provided for @recvStorageCounterBring.
  ///
  /// In vi, this message translates to:
  /// **'Mang theo điện thoại; nhân viên hỏi 4 số cuối số điện thoại người nhận trên đơn. Phí còn thiếu (nếu có) trả trên app hoặc tại quầy.'**
  String get recvStorageCounterBring;

  /// No description provided for @dicKindDrop.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố rơi kiện'**
  String get dicKindDrop;

  /// No description provided for @dicKindStall.
  ///
  /// In vi, this message translates to:
  /// **'Drone dừng bất thường'**
  String get dicKindStall;

  /// No description provided for @dicViewTicket.
  ///
  /// In vi, this message translates to:
  /// **'Xem phiếu'**
  String get dicViewTicket;

  /// No description provided for @dicSheetSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu sự cố giao hàng drone'**
  String get dicSheetSubtitle;

  /// No description provided for @dicReportedAt.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận lúc {time}'**
  String dicReportedAt(Object time);

  /// No description provided for @dicTech.
  ///
  /// In vi, this message translates to:
  /// **'KTV: {name}'**
  String dicTech(Object name);

  /// No description provided for @dicStYourTurn.
  ///
  /// In vi, this message translates to:
  /// **'Chờ bạn phản hồi'**
  String get dicStYourTurn;

  /// No description provided for @dicDetailsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết thu hồi & phương án'**
  String get dicDetailsTitle;

  /// No description provided for @dicOpenFull.
  ///
  /// In vi, this message translates to:
  /// **'Xem phiếu sự cố đầy đủ'**
  String get dicOpenFull;

  /// No description provided for @mrFilterDrone.
  ///
  /// In vi, this message translates to:
  /// **'Drone'**
  String get mrFilterDrone;

  /// No description provided for @dicTitleReported.
  ///
  /// In vi, this message translates to:
  /// **'Kiện của bạn bị rơi khi giao bằng drone'**
  String get dicTitleReported;

  /// No description provided for @dicTitleStalled.
  ///
  /// In vi, this message translates to:
  /// **'Drone giao đơn của bạn dừng bất thường'**
  String get dicTitleStalled;

  /// No description provided for @dicSubDispatching.
  ///
  /// In vi, this message translates to:
  /// **'Lock.R đã ghi nhận và đang điều kỹ thuật viên gần nhất tới hiện trường.'**
  String get dicSubDispatching;

  /// No description provided for @dicTitleSearching.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên đang đi tìm kiện'**
  String get dicTitleSearching;

  /// No description provided for @dicSubSearching.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên đã nhận việc và đang tới vị trí kiện rơi.'**
  String get dicSubSearching;

  /// No description provided for @dicSubSearchingNamed.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên {name} đã nhận việc và đang tới vị trí kiện rơi.'**
  String dicSubSearchingNamed(Object name);

  /// No description provided for @dicTitleVerifying.
  ///
  /// In vi, this message translates to:
  /// **'Đang xác minh kết quả tìm kiện'**
  String get dicTitleVerifying;

  /// No description provided for @dicSubVerifying.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên đã gửi kết quả, Lock.R đang kiểm tra ảnh và tình trạng kiện.'**
  String get dicSubVerifying;

  /// No description provided for @dicTitleFound.
  ///
  /// In vi, this message translates to:
  /// **'Đã tìm thấy kiện của bạn'**
  String get dicTitleFound;

  /// No description provided for @dicSubFound.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đã được thu hồi an toàn. Lock.R sẽ gửi phương án giao lại cho bạn.'**
  String get dicSubFound;

  /// No description provided for @dicSubFoundAt.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đã được thu hồi và gửi tại {station}. Lock.R sẽ gửi phương án giao lại cho bạn.'**
  String dicSubFoundAt(Object station);

  /// No description provided for @dicTitleNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tìm thấy kiện của bạn'**
  String get dicTitleNotFound;

  /// No description provided for @dicSubNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên không tìm thấy kiện tại hiện trường. Lock.R sẽ gửi phương án bồi thường cho bạn.'**
  String get dicSubNotFound;

  /// No description provided for @dicTitleProposal.
  ///
  /// In vi, this message translates to:
  /// **'Lock.R đã gửi phương án xử lý'**
  String get dicTitleProposal;

  /// No description provided for @dicSubProposalSender.
  ///
  /// In vi, this message translates to:
  /// **'Xem phương án bên dưới rồi chọn Đồng ý hoặc Yêu cầu xem xét.'**
  String get dicSubProposalSender;

  /// No description provided for @dicSubProposalReceiver.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ người gửi đơn đồng ý phương án.'**
  String get dicSubProposalReceiver;

  /// No description provided for @dicTitleReview.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem xét lại phương án'**
  String get dicTitleReview;

  /// No description provided for @dicSubReview.
  ///
  /// In vi, this message translates to:
  /// **'Lock.R đã nhận yêu cầu xem xét và sẽ gửi phương án mới.'**
  String get dicSubReview;

  /// No description provided for @dicTitleResolving.
  ///
  /// In vi, this message translates to:
  /// **'Đang thực hiện phương án'**
  String get dicTitleResolving;

  /// No description provided for @dicSubResolving.
  ///
  /// In vi, this message translates to:
  /// **'Phương án đã được đồng ý, Lock.R đang thực hiện.'**
  String get dicSubResolving;

  /// No description provided for @dicTitleRedelivering.
  ///
  /// In vi, this message translates to:
  /// **'Đơn của bạn đang được giao lại {code}'**
  String dicTitleRedelivering(Object code);

  /// No description provided for @dicSubRedelivering.
  ///
  /// In vi, this message translates to:
  /// **'Kiện đã được thu hồi và đang giao lại bằng đơn mới, bạn không mất thêm phí.'**
  String get dicSubRedelivering;

  /// No description provided for @dicTitleRedeliveryArrived.
  ///
  /// In vi, this message translates to:
  /// **'Đơn giao lại {code} đã tới tủ'**
  String dicTitleRedeliveryArrived(Object code);

  /// No description provided for @dicSubRedeliveryArrived.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận có thể tới tủ lấy hàng bằng mã của đơn giao lại.'**
  String get dicSubRedeliveryArrived;

  /// No description provided for @dicTitleRedelivered.
  ///
  /// In vi, this message translates to:
  /// **'Đơn của bạn đã được giao lại xong {code}'**
  String dicTitleRedelivered(Object code);

  /// No description provided for @dicSubRedelivered.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố đã khép lại sau khi giao lại thành công.'**
  String get dicSubRedelivered;

  /// No description provided for @dicSubRedeliveredOpen.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận đã lấy hàng của đơn giao lại.'**
  String get dicSubRedeliveredOpen;

  /// No description provided for @dicSubRedeliveredWithMoney.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố đã khép lại sau khi giao lại thành công, kèm bồi thường {amount}.'**
  String dicSubRedeliveredWithMoney(Object amount);

  /// No description provided for @dicTitleCompensating.
  ///
  /// In vi, this message translates to:
  /// **'Đang chi trả bồi thường'**
  String get dicTitleCompensating;

  /// No description provided for @dicSubCompensating.
  ///
  /// In vi, this message translates to:
  /// **'Lock.R đang chuyển {amount} về tài khoản ngân hàng của người gửi.'**
  String dicSubCompensating(Object amount);

  /// No description provided for @dicSubCompensatingNoAmount.
  ///
  /// In vi, this message translates to:
  /// **'Lock.R đang chuyển tiền bồi thường về tài khoản ngân hàng của người gửi.'**
  String get dicSubCompensatingNoAmount;

  /// No description provided for @dicSubCompensationFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển khoản chưa thành công. Hãy kiểm tra tài khoản ngân hàng nhận tiền, Lock.R sẽ chuyển lại.'**
  String get dicSubCompensationFailed;

  /// No description provided for @dicTitleCompensated.
  ///
  /// In vi, this message translates to:
  /// **'Đã bồi thường {amount}'**
  String dicTitleCompensated(Object amount);

  /// No description provided for @dicTitleCompensatedNoAmount.
  ///
  /// In vi, this message translates to:
  /// **'Đã bồi thường'**
  String get dicTitleCompensatedNoAmount;

  /// No description provided for @dicSubCompensated.
  ///
  /// In vi, this message translates to:
  /// **'Tiền bồi thường đã chuyển về tài khoản của người gửi. Sự cố đã khép lại.'**
  String get dicSubCompensated;

  /// No description provided for @dicTitleResolved.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố đã được xử lý'**
  String get dicTitleResolved;

  /// No description provided for @dicSubResolved.
  ///
  /// In vi, this message translates to:
  /// **'Lock.R đã khép phiếu sự cố này.'**
  String get dicSubResolved;

  /// No description provided for @dicTitleRedeliveryOf.
  ///
  /// In vi, this message translates to:
  /// **'Đơn giao lại cho sự cố {code}'**
  String dicTitleRedeliveryOf(Object code);

  /// No description provided for @dicSubRedeliveryOf.
  ///
  /// In vi, this message translates to:
  /// **'Thay thế đơn {oldCode} bị sự cố, miễn phí cho bạn.'**
  String dicSubRedeliveryOf(Object oldCode);

  /// No description provided for @dicSubRedeliveryOfDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao xong thay cho đơn {oldCode}.'**
  String dicSubRedeliveryOfDone(Object oldCode);

  /// No description provided for @dicRelatedOrders.
  ///
  /// In vi, this message translates to:
  /// **'Đơn hàng liên quan'**
  String get dicRelatedOrders;

  /// No description provided for @dicOriginalOrder.
  ///
  /// In vi, this message translates to:
  /// **'Đơn gặp sự cố'**
  String get dicOriginalOrder;

  /// No description provided for @dicRedeliveryOrder.
  ///
  /// In vi, this message translates to:
  /// **'Đơn giao lại'**
  String get dicRedeliveryOrder;

  /// No description provided for @dicOriginalReplaced.
  ///
  /// In vi, this message translates to:
  /// **'Đã được thay bằng đơn giao lại {code}'**
  String dicOriginalReplaced(Object code);

  /// No description provided for @dicOriginalClosed.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố của đơn đã khép lại'**
  String get dicOriginalClosed;

  /// No description provided for @dicOriginalInIncident.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý sự cố'**
  String get dicOriginalInIncident;

  /// No description provided for @dicRedeliveryDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao xong'**
  String get dicRedeliveryDone;

  /// No description provided for @dicRedeliveryCanceled.
  ///
  /// In vi, this message translates to:
  /// **'Đơn giao lại đã huỷ'**
  String get dicRedeliveryCanceled;

  /// No description provided for @dicRedeliveryArrivedShort.
  ///
  /// In vi, this message translates to:
  /// **'Đã tới tủ, chờ lấy hàng'**
  String get dicRedeliveryArrivedShort;

  /// No description provided for @dicRedeliveryOnTheWay.
  ///
  /// In vi, this message translates to:
  /// **'Đang giao'**
  String get dicRedeliveryOnTheWay;

  /// No description provided for @dicThisOrder.
  ///
  /// In vi, this message translates to:
  /// **'Đơn này'**
  String get dicThisOrder;

  /// No description provided for @dicViewOrder.
  ///
  /// In vi, this message translates to:
  /// **'Xem đơn'**
  String get dicViewOrder;

  /// No description provided for @dicTrack.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi'**
  String get dicTrack;

  /// No description provided for @dicLogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký xử lý ({count})'**
  String dicLogTitle(Object count);

  /// No description provided for @dicStepReported.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận rơi kiện'**
  String get dicStepReported;

  /// No description provided for @dicStepDetected.
  ///
  /// In vi, this message translates to:
  /// **'Phát hiện drone dừng bất thường'**
  String get dicStepDetected;

  /// No description provided for @dicStepTech.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên đi tìm kiện'**
  String get dicStepTech;

  /// No description provided for @dicStepTechNamed.
  ///
  /// In vi, this message translates to:
  /// **'KTV {name} nhận việc'**
  String dicStepTechNamed(Object name);

  /// No description provided for @dicStepTechSearching.
  ///
  /// In vi, this message translates to:
  /// **'KTV {name} đang tìm kiện'**
  String dicStepTechSearching(Object name);

  /// No description provided for @dicStepTechOffered.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi việc tới các KTV gần nhất'**
  String get dicStepTechOffered;

  /// No description provided for @dicStepTechAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Đã có kỹ thuật viên nhận việc'**
  String get dicStepTechAssigned;

  /// No description provided for @dicStepTechWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Đang tìm kỹ thuật viên gần nhất'**
  String get dicStepTechWaiting;

  /// No description provided for @dicStepResult.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả tìm kiện'**
  String get dicStepResult;

  /// No description provided for @dicStepFound.
  ///
  /// In vi, this message translates to:
  /// **'Đã tìm thấy · {state}'**
  String dicStepFound(Object state);

  /// No description provided for @dicStepNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy kiện'**
  String get dicStepNotFound;

  /// No description provided for @dicStepResultWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Chờ kỹ thuật viên báo kết quả'**
  String get dicStepResultWaiting;

  /// No description provided for @dicStepProposal.
  ///
  /// In vi, this message translates to:
  /// **'Phương án xử lý'**
  String get dicStepProposal;

  /// No description provided for @dicStepProposalNone.
  ///
  /// In vi, this message translates to:
  /// **'Không cần phương án'**
  String get dicStepProposalNone;

  /// No description provided for @dicStepProposalWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Lock.R sẽ gửi phương án sau khi có kết quả'**
  String get dicStepProposalWaiting;

  /// No description provided for @dicStepDone.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất'**
  String get dicStepDone;

  /// No description provided for @dicStepDoneWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Chờ thực hiện phương án'**
  String get dicStepDoneWaiting;

  /// No description provided for @techRecDroneDirectNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn là KTV Drone — giữ kiện trực tiếp tại trạm gần nhất, không cần mở ô tủ. Khi Admin chọn giao lại và khách xác nhận, đơn giao lại sẽ tự động chuyển cho bạn tại trạm này.'**
  String get techRecDroneDirectNote;

  /// No description provided for @techRecDroneConfirmStation.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã mang kiện tới trạm {station}'**
  String techRecDroneConfirmStation(Object station);

  /// No description provided for @techRecDroneConfirmNearest.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã mang kiện tới trạm gần nhất'**
  String get techRecDroneConfirmNearest;

  /// No description provided for @techRecDroneArrivedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã mang kiện tới trạm {station}?'**
  String techRecDroneArrivedTitle(Object station);

  /// No description provided for @techRecDroneArrivedNearestTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã mang kiện tới trạm gần nhất?'**
  String get techRecDroneArrivedNearestTitle;

  /// No description provided for @techRecDroneArrivedBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn giữ kiện trực tiếp tại trạm {station} (không cần gửi vào ô tủ). Khi Admin chọn phương án giao lại và khách đồng ý, đơn giao lại sẽ tự động chuyển cho bạn để nạp lên drone và bay giao.'**
  String techRecDroneArrivedBody(Object station);

  /// No description provided for @techRecDroneArrivedNearestBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn giữ kiện trực tiếp tại trạm gần nhất (không cần gửi vào ô tủ). Khi Admin chọn phương án giao lại và khách đồng ý, đơn giao lại sẽ tự động chuyển cho bạn để nạp lên drone và bay giao.'**
  String get techRecDroneArrivedNearestBody;

  /// No description provided for @techRecDroneArrivedConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Đã tới trạm'**
  String get techRecDroneArrivedConfirm;

  /// No description provided for @techRecDroneArrivedDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận mang kiện tới trạm {station}. Chờ Admin & khách xác nhận phương án giao lại.'**
  String techRecDroneArrivedDone(Object station);

  /// No description provided for @techRecDroneArrivedNearestDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận mang kiện tới trạm gần nhất. Chờ Admin & khách xác nhận phương án giao lại.'**
  String get techRecDroneArrivedNearestDone;

  /// No description provided for @techRecDroneClosedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã tới trạm — sẵn sàng giao lại'**
  String get techRecDroneClosedTitle;

  /// No description provided for @techRecDroneClosedBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã mang kiện tới trạm {station} (không cần giữ ô tủ). Khi Admin chọn hình thức giao lại kiện và khách đồng ý, đơn giao lại sẽ tự động giao cho bạn tại trạm này.'**
  String techRecDroneClosedBody(Object station);

  /// No description provided for @techRecDroneClosedNearestBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã mang kiện tới trạm gần nhất (không cần giữ ô tủ). Khi Admin chọn hình thức giao lại kiện và khách đồng ý, đơn giao lại sẽ tự động giao cho bạn.'**
  String get techRecDroneClosedNearestBody;

  /// No description provided for @techRecDroneClosedRedeliveryReady.
  ///
  /// In vi, this message translates to:
  /// **'Đơn giao lại #{orderId} đã được tạo và giao cho bạn tại trạm {station}. Mở danh sách đơn drone để chọn drone, nạp hàng và phóng.'**
  String techRecDroneClosedRedeliveryReady(Object orderId, Object station);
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
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
