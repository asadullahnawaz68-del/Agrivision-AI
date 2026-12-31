// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppTextEn extends AppText {
  AppTextEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'AgriVision AI';

  @override
  String get tagline => 'Healthy crops, better harvest';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get continueButton => 'Continue';

  @override
  String get tryAgain => 'Try again';

  @override
  String get close => 'Close';

  @override
  String get cancel => 'Cancel';

  @override
  String get languageTitle => 'Choose your language';

  @override
  String get languageLater => 'You can change this later in Settings.';

  @override
  String get introCrops => 'Wheat. Rice. Cotton.';

  @override
  String get introWorld => 'Fields around the world';

  @override
  String get introLeaf => 'One photo of one leaf';

  @override
  String get introFound => 'The disease, found';

  @override
  String get onboarding1Title => 'Find crop diseases with one photo';

  @override
  String get onboarding1Detect =>
      'Photograph one leaf and get the name of the disease';

  @override
  String get onboarding1Severity => 'See how much of the leaf is affected';

  @override
  String get onboarding1Advice => 'Get treatment advice from verified sources';

  @override
  String get onboarding2Title => 'A clear photo gives a better answer';

  @override
  String get goodPhoto => 'Good photo';

  @override
  String get badPhoto => 'Bad photo';

  @override
  String get tipOneLeaf => 'One leaf only';

  @override
  String get tipDaylight => 'Take it in daylight';

  @override
  String get tipBackground => 'Plain background';

  @override
  String get tipFillFrame => 'Let the leaf fill the frame';

  @override
  String get onboarding3Title =>
      'Support for your decision, not a final diagnosis';

  @override
  String get onboarding3Text =>
      'AgriVision AI gives decision support, not a guaranteed diagnosis. For serious cases, contact your agriculture extension officer.';

  @override
  String get cropsNow => 'Crops you can scan now';

  @override
  String get getStarted => 'Get started';

  @override
  String get termsTitle => 'Terms and privacy';

  @override
  String get terms1Title => '1. What the app does';

  @override
  String get terms1Text =>
      'AgriVision AI suggests a likely disease from a leaf photo. It gives decision support and does not replace an expert.';

  @override
  String get terms2Title => '2. Your photos';

  @override
  String get terms2Text =>
      'When you are online, the photo is sent to our server for a second check. The server keeps it only if you have an account and allow sharing below. Location and other hidden details are removed from every photo.';

  @override
  String get terms3Title => '3. Your account';

  @override
  String get terms3Text =>
      'An account is optional. If you create one, we store your name, your phone number or email, your language, your results, and your district and crops if you add them. You can delete everything in your profile.';

  @override
  String get terms4Title => '4. Treatment advice';

  @override
  String get terms4Text =>
      'Always read the product label and follow the safety steps before spraying.';

  @override
  String get termsAcceptBox => 'I accept the terms of use and privacy policy';

  @override
  String get termsShareBox =>
      'Allow anonymous photos to improve the model (optional)';

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'Decline';

  @override
  String get declinedMessage =>
      'You cannot use the app without accepting the terms. You can read them again and accept at any time.';

  @override
  String get welcomeTitle => 'Welcome to AgriVision AI';

  @override
  String get welcomeText =>
      'Photograph a leaf, find the disease and learn what to do next.';

  @override
  String get signUp => 'Create account';

  @override
  String get logIn => 'Log in';

  @override
  String get continueAsGuest => 'Continue as guest';

  @override
  String get guestNote =>
      'Guests can scan, but history is saved only on this phone.';

  @override
  String get createAccount => 'Create account';

  @override
  String get phone => 'Phone';

  @override
  String get email => 'Email';

  @override
  String get fullName => 'Full name';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get phoneHelp => 'We will send a 6-digit code by SMS.';

  @override
  String get sendCode => 'Send code';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get showPassword => 'Show password';

  @override
  String get haveAccount => 'Already have an account? Log in';

  @override
  String get newHere => 'New here? Create an account';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get errorName => 'Write your name';

  @override
  String get errorPhone => 'Write a mobile number like 300 1234567';

  @override
  String get errorEmail => 'Write a valid email';

  @override
  String get errorPassword =>
      'Use at least 8 characters with a letter and a number';

  @override
  String get errorPasswordMatch => 'The passwords are not the same';

  @override
  String get errorPasswordEmpty => 'Write your password';

  @override
  String get otpTitle => 'Enter the 6-digit code';

  @override
  String get otpVerify => 'Verify';

  @override
  String get resendCode => 'Resend code';

  @override
  String get verifyEmailTitle => 'Check your inbox';

  @override
  String get verifyEmailOpened => 'I opened the link';

  @override
  String get resendEmail => 'Resend email';

  @override
  String get emailNotVerified =>
      'The link has not been opened yet. Open it, then try again.';

  @override
  String get sent => 'Sent';

  @override
  String get finishTitle => 'What is your name?';

  @override
  String get finishText => 'This is the last step to create your account.';

  @override
  String get recoveryTitle => 'Account recovery';

  @override
  String get recoveryText =>
      'Email users get a link to set a new password. Phone users get a 6-digit code.';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get resetSentTitle => 'Reset link sent';

  @override
  String get backToLogIn => 'Back to log in';

  @override
  String get errWrongCode => 'Wrong code, try again';

  @override
  String get errCodeExpired => 'This code has expired. Ask for a new one.';

  @override
  String get errCredentials => 'Incorrect email or password';

  @override
  String get errRegistered => 'This account exists, please log in';

  @override
  String get errPhoneUnknown => 'This phone number is not registered';

  @override
  String get errEmailUnknown => 'This email is not registered';

  @override
  String get errTooMany => 'Too many attempts. Wait a few minutes.';

  @override
  String get errNetwork => 'No internet connection. Check it and try again.';

  @override
  String get errDeactivated => 'This account is deactivated. Contact support.';

  @override
  String get errNotAvailable =>
      'This way of signing in is not available right now. Try the other one.';

  @override
  String get errNotConfigured =>
      'Accounts are not set up in this version. Continue as guest.';

  @override
  String get errUnknown => 'Something went wrong. Try again.';

  @override
  String get greeting => 'Assalam-o-Alaikum!';

  @override
  String get scanLeaf => 'Scan a leaf';

  @override
  String get scanLeafText => 'Take a photo, or choose one from your gallery.';

  @override
  String get openCamera => 'Open camera';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get guestBannerTitle => 'Create a free account to save your history';

  @override
  String get guestBannerText => 'Guest scans stay only on this phone.';

  @override
  String get supportedCrops => 'Supported crops';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get home => 'Home';

  @override
  String get myScans => 'My scans';

  @override
  String get settings => 'Settings';

  @override
  String get cameraWhyTitle => 'Let the app use your camera';

  @override
  String get cameraWhyText =>
      'AgriVision AI needs your camera to photograph leaves. The photo is used only to check the leaf.';

  @override
  String get cameraAllow => 'Allow camera';

  @override
  String get cameraBlocked =>
      'The camera is turned off for this app. Turn it on in the phone settings.';

  @override
  String get openPhoneSettings => 'Open phone settings';

  @override
  String get notNow => 'Not now';

  @override
  String get cameraError =>
      'The camera could not open. Choose a photo from your gallery instead.';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get gallery => 'Gallery';

  @override
  String get flash => 'Flash';

  @override
  String get previewTitle => 'Check your photo';

  @override
  String get retake => 'Retake';

  @override
  String get usePhoto => 'Use photo';

  @override
  String get chooseAnother => 'Choose another photo';

  @override
  String get photoTooSmall => 'This photo is too small. Choose another one.';

  @override
  String get photoUnsupported => 'Choose a JPEG or PNG photo.';

  @override
  String get photoCheckTitle => 'Photo check';

  @override
  String get blurryTitle => 'Photo is too blurry';

  @override
  String get blurryText =>
      'We cannot see the leaf clearly enough to give a safe answer.';

  @override
  String get blurryTip1 => 'Hold the phone steady with both hands';

  @override
  String get blurryTip2 => 'Tap the leaf to focus';

  @override
  String get blurryTip3 => 'Keep about 15 cm from the leaf';

  @override
  String get darkTitle => 'Photo is too dark';

  @override
  String get darkText => 'There is not enough light to see the leaf.';

  @override
  String get darkTip1 => 'Go outside or near a window';

  @override
  String get darkTip2 => 'Turn on the flash';

  @override
  String get darkTip3 => 'Keep your shadow off the leaf';

  @override
  String get brightTitle => 'Photo is too bright';

  @override
  String get brightText => 'The light hides the marks on the leaf.';

  @override
  String get brightTip1 => 'Move the leaf into the shade';

  @override
  String get brightTip2 => 'Turn off the flash';

  @override
  String get brightTip3 => 'Do not point the phone at the sun';

  @override
  String get notLeafTitle => 'This is not a supported leaf';

  @override
  String get notLeafText =>
      'Photograph one clear leaf from a crop in this list.';

  @override
  String get acceptedTitle => 'The photo is good';

  @override
  String get modelMissingTitle => 'The leaf check is not ready';

  @override
  String get modelMissingText =>
      'The photo is clear, but this version of the app does not have the leaf check model yet.';

  @override
  String get backHome => 'Back to home';

  @override
  String get noScans => 'Your scans will appear here.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsOnboarding => 'How the app works';

  @override
  String get guestAccount => 'Guest';

  @override
  String get logOut => 'Log out';

  @override
  String otpSentTo(String contact) {
    return 'Sent to $contact';
  }

  @override
  String resendIn(int seconds) {
    return 'Resend in $seconds s';
  }

  @override
  String verifyEmailText(String email) {
    return 'We sent a link to $email. Open it to finish. If you do not see it, look in the spam folder.';
  }

  @override
  String resetSentText(String email) {
    return 'Open the link we sent to $email and choose a new password.';
  }

  @override
  String greetingName(String name) {
    return 'Assalam-o-Alaikum, $name!';
  }

  @override
  String acceptedCrop(String crop, int percent) {
    return '$crop, $percent% sure';
  }

  @override
  String get errLastAdministrator =>
      'First make someone else an administrator.';

  @override
  String get whichCrop => 'Which crop is this?';

  @override
  String get whichCropText =>
      'This is optional. With a crop, the app looks only for the diseases of that crop.';

  @override
  String get detectCrop => 'Let the app detect the crop';

  @override
  String get cropLabel => 'Crop';

  @override
  String get photoGuide => 'Photo guide';

  @override
  String get guideGood => 'Take photos like these';

  @override
  String get guideBad => 'These cannot be analysed';

  @override
  String get guideBlurry => 'Blurry';

  @override
  String get guideDark => 'Too dark';

  @override
  String get guideBright => 'Too bright';

  @override
  String get guideMany => 'Many leaves';

  @override
  String get gotIt => 'Got it';

  @override
  String get cropAndRotate => 'Crop and rotate';

  @override
  String get cropHelp => 'Drag the corners until the leaf fills the frame.';

  @override
  String get rotateLeft => 'Rotate left';

  @override
  String get rotateRight => 'Rotate right';

  @override
  String get reset => 'Reset';

  @override
  String get done => 'Done';

  @override
  String get analysisTitle => 'Checking your leaf';

  @override
  String get stepPhoto => 'Checking the photo';

  @override
  String get stepDisease => 'Detecting the disease';

  @override
  String get stepSeverity => 'Checking online and estimating the severity';

  @override
  String get timeoutTitle => 'This is taking too long';

  @override
  String get timeoutText =>
      'The internet may be slow. Try again, or use the result of your phone.';

  @override
  String get timeoutPhoneText =>
      'The phone needed too long. Close other apps and try again.';

  @override
  String get showPhoneResult => 'Show the result of my phone';

  @override
  String get detectorMissing =>
      'This version of the app does not have the disease model yet. Your photo is saved.';

  @override
  String get resultTitle => 'Result';

  @override
  String get confidence => 'Confidence';

  @override
  String get uncertain => 'Uncertain';

  @override
  String get uncertainTitle => 'We are not sure';

  @override
  String get uncertainText =>
      'These are the three closest matches. Compare them with your leaf.';

  @override
  String get uncertainAdvice =>
      'Take a clearer photo, or ask an agriculture expert before you treat the crop.';

  @override
  String get disagreementTitle => 'The two checks gave different answers';

  @override
  String get disagreementText =>
      'Do not spray yet. Take a clearer photo, or ask an agriculture expert.';

  @override
  String get checkPhone => 'Check on your phone';

  @override
  String get checkOnline => 'Check online';

  @override
  String get crossChecked => 'Also confirmed by the online check';

  @override
  String get notCrossChecked => 'Checked on your phone only';

  @override
  String get healthyNoSigns => 'No signs of a disease were found.';

  @override
  String get healthyTip =>
      'Check your field every week, and scan again when you see spots or a new colour.';

  @override
  String get scanAnother => 'Scan another leaf';

  @override
  String get aboutDisease => 'About this disease';

  @override
  String get symptoms => 'Symptoms';

  @override
  String get cause => 'Cause';

  @override
  String get spread => 'How it spreads';

  @override
  String get sources => 'Source';

  @override
  String get noDescription =>
      'The description is not on this phone yet. Connect to the internet and open the app again.';

  @override
  String get showHeatMap => 'Show heat-map';

  @override
  String get heatMapText => 'Red areas had the most influence on the result.';

  @override
  String get heatMapError =>
      'The heat-map could not be made. Try again when you are online.';

  @override
  String get severityTitle => 'Affected part of the leaf';

  @override
  String get severityOffline =>
      'This is measured online. Scan again when you have internet.';

  @override
  String get severityNoLeaf =>
      'The leaf could not be measured. Take a photo of one whole leaf on a plain background.';

  @override
  String get severityCurl =>
      'This disease curls the leaf, so it is not measured in percent.';

  @override
  String get decisionSupport => 'Decision support only. Not a final diagnosis.';

  @override
  String get changeCrop => 'Choose another crop';

  @override
  String get profileTitle => 'Profile';

  @override
  String get district => 'District';

  @override
  String get chooseDistrict => 'Choose your district';

  @override
  String get districtHelp =>
      'Used only to count diseases in each area, without your name.';

  @override
  String get mainCrops => 'Crops you grow';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteTitle => 'Delete your account?';

  @override
  String get deleteText =>
      'This cannot be undone. These will be deleted from our server and from this phone:';

  @override
  String get deleteProfile => 'Your name, phone number or email, and profile';

  @override
  String get deleteScans => 'Your scans and their photos';

  @override
  String get deleteFeedback => 'Your feedback';

  @override
  String get deleteConfirm => 'I understand that this cannot be undone';

  @override
  String get keepAccount => 'Keep my account';

  @override
  String get accountDeleted => 'Your account was deleted';

  @override
  String healthyCrop(String crop) {
    return 'Healthy leaf: $crop';
  }

  @override
  String severityPercent(String value) {
    return '$value% of the leaf is affected';
  }

  @override
  String mismatchTitle(String crop) {
    return 'This does not look like $crop';
  }

  @override
  String mismatchText(String selected, String seen) {
    return 'You chose $selected, but the leaf looks like $seen.';
  }

  @override
  String useCrop(String crop) {
    return 'Check it as $crop';
  }

  @override
  String get diseasesTab => 'Diseases';

  @override
  String get scanTab => 'Scan';

  @override
  String get seeAll => 'See all';

  @override
  String get completeProfile => 'Complete your profile';

  @override
  String get completeProfileText => 'Add your district and the crops you grow.';

  @override
  String get diseaseGuide => 'Disease guide';

  @override
  String get diseaseGuideText => 'Learn the signs before a disease spreads.';

  @override
  String get recentScans => 'Recent scans';

  @override
  String get figureScans => 'Scans';

  @override
  String get figureMonth => 'This month';

  @override
  String get figureCrops => 'Crops';

  @override
  String get howScanTitle => 'Your first scan';

  @override
  String get howScan1 => 'Photograph one leaf in daylight';

  @override
  String get howScan2 => 'The app checks the photo and the crop';

  @override
  String get howScan3 => 'The scan is saved in My scans';

  @override
  String get noScansText =>
      'Photograph one leaf, and it is saved here with its date.';

  @override
  String get youGrow => 'You grow this';

  @override
  String get allCrops => 'All';

  @override
  String get examplePhoto => 'Example picture';

  @override
  String diseaseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count diseases',
      one: '1 disease',
    );
    return '$_temp0';
  }
}
