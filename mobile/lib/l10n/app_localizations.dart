import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppText
/// returned by `AppText.of(context)`.
///
/// Applications need to include `AppText.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppText.localizationsDelegates,
///   supportedLocales: AppText.supportedLocales,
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
/// be consistent with the languages listed in the AppText.supportedLocales
/// property.
abstract class AppText {
  AppText(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppText of(BuildContext context) {
    return Localizations.of<AppText>(context, AppText)!;
  }

  static const LocalizationsDelegate<AppText> delegate = _AppTextDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'AgriVision AI'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Healthy crops, better harvest'**
  String get tagline;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languageTitle;

  /// No description provided for @languageLater.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings.'**
  String get languageLater;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Find crop diseases with one photo'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Detect.
  ///
  /// In en, this message translates to:
  /// **'Photograph one leaf and get the name of the disease'**
  String get onboarding1Detect;

  /// No description provided for @onboarding1Severity.
  ///
  /// In en, this message translates to:
  /// **'See how much of the leaf is affected'**
  String get onboarding1Severity;

  /// No description provided for @onboarding1Advice.
  ///
  /// In en, this message translates to:
  /// **'Get treatment advice from verified sources'**
  String get onboarding1Advice;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'A clear photo gives a better answer'**
  String get onboarding2Title;

  /// No description provided for @goodPhoto.
  ///
  /// In en, this message translates to:
  /// **'Good photo'**
  String get goodPhoto;

  /// No description provided for @badPhoto.
  ///
  /// In en, this message translates to:
  /// **'Bad photo'**
  String get badPhoto;

  /// No description provided for @tipOneLeaf.
  ///
  /// In en, this message translates to:
  /// **'One leaf only'**
  String get tipOneLeaf;

  /// No description provided for @tipDaylight.
  ///
  /// In en, this message translates to:
  /// **'Take it in daylight'**
  String get tipDaylight;

  /// No description provided for @tipBackground.
  ///
  /// In en, this message translates to:
  /// **'Plain background'**
  String get tipBackground;

  /// No description provided for @tipFillFrame.
  ///
  /// In en, this message translates to:
  /// **'Let the leaf fill the frame'**
  String get tipFillFrame;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Support for your decision, not a final diagnosis'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Text.
  ///
  /// In en, this message translates to:
  /// **'AgriVision AI gives decision support, not a guaranteed diagnosis. For serious cases, contact your agriculture extension officer.'**
  String get onboarding3Text;

  /// No description provided for @cropsNow.
  ///
  /// In en, this message translates to:
  /// **'Crops you can scan now'**
  String get cropsNow;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms and privacy'**
  String get termsTitle;

  /// No description provided for @terms1Title.
  ///
  /// In en, this message translates to:
  /// **'1. What the app does'**
  String get terms1Title;

  /// No description provided for @terms1Text.
  ///
  /// In en, this message translates to:
  /// **'AgriVision AI suggests a likely disease from a leaf photo. It gives decision support and does not replace an expert.'**
  String get terms1Text;

  /// No description provided for @terms2Title.
  ///
  /// In en, this message translates to:
  /// **'2. Your photos'**
  String get terms2Title;

  /// No description provided for @terms2Text.
  ///
  /// In en, this message translates to:
  /// **'Photos stay on your phone unless you choose to share them. Location and other hidden details are removed from every photo.'**
  String get terms2Text;

  /// No description provided for @terms3Title.
  ///
  /// In en, this message translates to:
  /// **'3. Your account'**
  String get terms3Title;

  /// No description provided for @terms3Text.
  ///
  /// In en, this message translates to:
  /// **'An account is optional. If you create one, we store your name, your phone number or email, and your language.'**
  String get terms3Text;

  /// No description provided for @terms4Title.
  ///
  /// In en, this message translates to:
  /// **'4. Treatment advice'**
  String get terms4Title;

  /// No description provided for @terms4Text.
  ///
  /// In en, this message translates to:
  /// **'Always read the product label and follow the safety steps before spraying.'**
  String get terms4Text;

  /// No description provided for @termsAcceptBox.
  ///
  /// In en, this message translates to:
  /// **'I accept the terms of use and privacy policy'**
  String get termsAcceptBox;

  /// No description provided for @termsShareBox.
  ///
  /// In en, this message translates to:
  /// **'Allow anonymous photos to improve the model (optional)'**
  String get termsShareBox;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @declinedMessage.
  ///
  /// In en, this message translates to:
  /// **'You cannot use the app without accepting the terms. You can read them again and accept at any time.'**
  String get declinedMessage;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to AgriVision AI'**
  String get welcomeTitle;

  /// No description provided for @welcomeText.
  ///
  /// In en, this message translates to:
  /// **'Photograph a leaf, find the disease and learn what to do next.'**
  String get welcomeText;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get continueAsGuest;

  /// No description provided for @guestNote.
  ///
  /// In en, this message translates to:
  /// **'Guests can scan, but history is saved only on this phone.'**
  String get guestNote;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @phoneHelp.
  ///
  /// In en, this message translates to:
  /// **'We will send a 6-digit code by SMS.'**
  String get phoneHelp;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log in'**
  String get haveAccount;

  /// No description provided for @newHere.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get newHere;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @errorName.
  ///
  /// In en, this message translates to:
  /// **'Write your name'**
  String get errorName;

  /// No description provided for @errorPhone.
  ///
  /// In en, this message translates to:
  /// **'Write a mobile number like 300 1234567'**
  String get errorPhone;

  /// No description provided for @errorEmail.
  ///
  /// In en, this message translates to:
  /// **'Write a valid email'**
  String get errorEmail;

  /// No description provided for @errorPassword.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters with a letter and a number'**
  String get errorPassword;

  /// No description provided for @errorPasswordMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords are not the same'**
  String get errorPasswordMatch;

  /// No description provided for @errorPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write your password'**
  String get errorPasswordEmpty;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get otpTitle;

  /// No description provided for @otpVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get otpVerify;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailOpened.
  ///
  /// In en, this message translates to:
  /// **'I opened the link'**
  String get verifyEmailOpened;

  /// No description provided for @resendEmail.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get resendEmail;

  /// No description provided for @emailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'The link has not been opened yet. Open it, then try again.'**
  String get emailNotVerified;

  /// No description provided for @sent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sent;

  /// No description provided for @finishTitle.
  ///
  /// In en, this message translates to:
  /// **'What is your name?'**
  String get finishTitle;

  /// No description provided for @finishText.
  ///
  /// In en, this message translates to:
  /// **'This is the last step to create your account.'**
  String get finishText;

  /// No description provided for @recoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Account recovery'**
  String get recoveryTitle;

  /// No description provided for @recoveryText.
  ///
  /// In en, this message translates to:
  /// **'Email users get a link to set a new password. Phone users get a 6-digit code.'**
  String get recoveryText;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLink;

  /// No description provided for @resetSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset link sent'**
  String get resetSentTitle;

  /// No description provided for @backToLogIn.
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get backToLogIn;

  /// No description provided for @errWrongCode.
  ///
  /// In en, this message translates to:
  /// **'Wrong code, try again'**
  String get errWrongCode;

  /// No description provided for @errCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Ask for a new one.'**
  String get errCodeExpired;

  /// No description provided for @errCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password'**
  String get errCredentials;

  /// No description provided for @errRegistered.
  ///
  /// In en, this message translates to:
  /// **'This account exists, please log in'**
  String get errRegistered;

  /// No description provided for @errPhoneUnknown.
  ///
  /// In en, this message translates to:
  /// **'This phone number is not registered'**
  String get errPhoneUnknown;

  /// No description provided for @errEmailUnknown.
  ///
  /// In en, this message translates to:
  /// **'This email is not registered'**
  String get errEmailUnknown;

  /// No description provided for @errTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes.'**
  String get errTooMany;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check it and try again.'**
  String get errNetwork;

  /// No description provided for @errDeactivated.
  ///
  /// In en, this message translates to:
  /// **'This account is deactivated. Contact support.'**
  String get errDeactivated;

  /// No description provided for @errNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Accounts are not set up in this version. Continue as guest.'**
  String get errNotConfigured;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errUnknown;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Assalam-o-Alaikum!'**
  String get greeting;

  /// No description provided for @scanLeaf.
  ///
  /// In en, this message translates to:
  /// **'Scan a leaf'**
  String get scanLeaf;

  /// No description provided for @scanLeafText.
  ///
  /// In en, this message translates to:
  /// **'Take a photo, or choose one from your gallery.'**
  String get scanLeafText;

  /// No description provided for @openCamera.
  ///
  /// In en, this message translates to:
  /// **'Open camera'**
  String get openCamera;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @guestBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a free account to save your history'**
  String get guestBannerTitle;

  /// No description provided for @guestBannerText.
  ///
  /// In en, this message translates to:
  /// **'Guest scans stay only on this phone.'**
  String get guestBannerText;

  /// No description provided for @supportedCrops.
  ///
  /// In en, this message translates to:
  /// **'Supported crops'**
  String get supportedCrops;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @myScans.
  ///
  /// In en, this message translates to:
  /// **'My scans'**
  String get myScans;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @cameraWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Let the app use your camera'**
  String get cameraWhyTitle;

  /// No description provided for @cameraWhyText.
  ///
  /// In en, this message translates to:
  /// **'AgriVision AI needs your camera to photograph leaves. Photos stay on your phone unless you choose to share them.'**
  String get cameraWhyText;

  /// No description provided for @cameraAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow camera'**
  String get cameraAllow;

  /// No description provided for @cameraBlocked.
  ///
  /// In en, this message translates to:
  /// **'The camera is turned off for this app. Turn it on in the phone settings.'**
  String get cameraBlocked;

  /// No description provided for @openPhoneSettings.
  ///
  /// In en, this message translates to:
  /// **'Open phone settings'**
  String get openPhoneSettings;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @cameraError.
  ///
  /// In en, this message translates to:
  /// **'The camera could not open. Choose a photo from your gallery instead.'**
  String get cameraError;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @flash.
  ///
  /// In en, this message translates to:
  /// **'Flash'**
  String get flash;

  /// No description provided for @previewTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your photo'**
  String get previewTitle;

  /// No description provided for @retake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retake;

  /// No description provided for @usePhoto.
  ///
  /// In en, this message translates to:
  /// **'Use photo'**
  String get usePhoto;

  /// No description provided for @chooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another photo'**
  String get chooseAnother;

  /// No description provided for @checkingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Checking the photo…'**
  String get checkingPhoto;

  /// No description provided for @photoTooSmall.
  ///
  /// In en, this message translates to:
  /// **'This photo is too small. Choose another one.'**
  String get photoTooSmall;

  /// No description provided for @photoUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Choose a JPEG or PNG photo.'**
  String get photoUnsupported;

  /// No description provided for @photoCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo check'**
  String get photoCheckTitle;

  /// No description provided for @blurryTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo is too blurry'**
  String get blurryTitle;

  /// No description provided for @blurryText.
  ///
  /// In en, this message translates to:
  /// **'We cannot see the leaf clearly enough to give a safe answer.'**
  String get blurryText;

  /// No description provided for @blurryTip1.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone steady with both hands'**
  String get blurryTip1;

  /// No description provided for @blurryTip2.
  ///
  /// In en, this message translates to:
  /// **'Tap the leaf to focus'**
  String get blurryTip2;

  /// No description provided for @blurryTip3.
  ///
  /// In en, this message translates to:
  /// **'Keep about 15 cm from the leaf'**
  String get blurryTip3;

  /// No description provided for @darkTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo is too dark'**
  String get darkTitle;

  /// No description provided for @darkText.
  ///
  /// In en, this message translates to:
  /// **'There is not enough light to see the leaf.'**
  String get darkText;

  /// No description provided for @darkTip1.
  ///
  /// In en, this message translates to:
  /// **'Go outside or near a window'**
  String get darkTip1;

  /// No description provided for @darkTip2.
  ///
  /// In en, this message translates to:
  /// **'Turn on the flash'**
  String get darkTip2;

  /// No description provided for @darkTip3.
  ///
  /// In en, this message translates to:
  /// **'Keep your shadow off the leaf'**
  String get darkTip3;

  /// No description provided for @brightTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo is too bright'**
  String get brightTitle;

  /// No description provided for @brightText.
  ///
  /// In en, this message translates to:
  /// **'The light hides the marks on the leaf.'**
  String get brightText;

  /// No description provided for @brightTip1.
  ///
  /// In en, this message translates to:
  /// **'Move the leaf into the shade'**
  String get brightTip1;

  /// No description provided for @brightTip2.
  ///
  /// In en, this message translates to:
  /// **'Turn off the flash'**
  String get brightTip2;

  /// No description provided for @brightTip3.
  ///
  /// In en, this message translates to:
  /// **'Do not point the phone at the sun'**
  String get brightTip3;

  /// No description provided for @notLeafTitle.
  ///
  /// In en, this message translates to:
  /// **'This is not a supported leaf'**
  String get notLeafTitle;

  /// No description provided for @notLeafText.
  ///
  /// In en, this message translates to:
  /// **'Photograph one clear leaf from a crop in this list.'**
  String get notLeafText;

  /// No description provided for @acceptedTitle.
  ///
  /// In en, this message translates to:
  /// **'The photo is good'**
  String get acceptedTitle;

  /// No description provided for @acceptedNext.
  ///
  /// In en, this message translates to:
  /// **'The photo is saved. Disease detection comes in the next version of the app.'**
  String get acceptedNext;

  /// No description provided for @modelMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'The leaf check is not ready'**
  String get modelMissingTitle;

  /// No description provided for @modelMissingText.
  ///
  /// In en, this message translates to:
  /// **'The photo is clear, but this version of the app does not have the leaf check model yet.'**
  String get modelMissingText;

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backHome;

  /// No description provided for @noScans.
  ///
  /// In en, this message translates to:
  /// **'Your scans will appear here.'**
  String get noScans;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsOnboarding.
  ///
  /// In en, this message translates to:
  /// **'How the app works'**
  String get settingsOnboarding;

  /// No description provided for @guestAccount.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guestAccount;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {contact}'**
  String otpSentTo(String contact);

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds} s'**
  String resendIn(int seconds);

  /// No description provided for @verifyEmailText.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to {email}. Open it to finish.'**
  String verifyEmailText(String email);

  /// No description provided for @resetSentText.
  ///
  /// In en, this message translates to:
  /// **'Open the link we sent to {email} and choose a new password.'**
  String resetSentText(String email);

  /// No description provided for @greetingName.
  ///
  /// In en, this message translates to:
  /// **'Assalam-o-Alaikum, {name}!'**
  String greetingName(String name);

  /// No description provided for @acceptedCrop.
  ///
  /// In en, this message translates to:
  /// **'{crop}, {percent}% sure'**
  String acceptedCrop(String crop, int percent);
}

class _AppTextDelegate extends LocalizationsDelegate<AppText> {
  const _AppTextDelegate();

  @override
  Future<AppText> load(Locale locale) {
    return SynchronousFuture<AppText>(lookupAppText(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppTextDelegate old) => false;
}

AppText lookupAppText(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppTextEn();
    case 'ur':
      return AppTextUr();
  }

  throw FlutterError(
    'AppText.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
