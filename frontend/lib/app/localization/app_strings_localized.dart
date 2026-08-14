import '../../constants/enums/app_language.dart';

class LocalizedStrings {
  final String welcomeTitle;
  final String welcomeSubtitle;
  final String feature1Title;
  final String feature1Sub;
  final String feature2Title;
  final String feature2Sub;
  final String feature3Title;
  final String feature3Sub;
  final String getStarted;
  final String alreadyHaveAccount;
  final String privacyNotice;

  // Auth Strings
  final String welcomeBack;
  final String loginSubTitle;
  final String createYourAccount;
  final String signUpSubTitle;
  final String emailLabel;
  final String emailHint;
  final String nameLabel;
  final String nameHint;
  final String passwordLabel;
  final String passwordHint;
  final String confirmPasswordLabel;
  final String confirmPasswordHint;
  final String forgotPassword;
  final String loginButton;
  final String createAccountButton;
  final String orDivider;
  final String continueWithGoogle;
  final String privacyBoxTitle;
  final String privacyBoxSub;
  final String dontHaveAccount;
  final String signUp;
  final String alreadyHaveAccountLink;
  final String loginLink;

  // Email Verification Strings
  final String verifyYourEmail;
  final String verificationCodeSentTo;
  final String enterDigitCode;
  final String resendCodeIn;
  final String verifyAndContinue;
  final String didntReceiveEmail;
  final String resendCode;
  final String codeMustBe6Digits;
  final String invalidVerificationCode;
  final String verificationCodeResent;

  // Forgot & Reset Password Strings
  final String forgotPasswordTitle;
  final String forgotPasswordSub;
  final String passwordResetInfoCard;
  final String rememberYourPassword;
  final String sendResetLink;
  final String backToLogin;

  final String resetYourPassword;
  final String resetPasswordSub;
  final String newPasswordLabel;
  final String newPasswordHint;
  final String confirmNewPasswordLabel;
  final String confirmNewPasswordHint;
  final String passwordStrengthLabel;
  final String passwordStrengthWeak;
  final String passwordStrengthFair;
  final String passwordStrengthGood;
  final String passwordStrengthStrong;
  final String passwordsMatch;
  final String passwordsDoNotMatch;
  final String resetPasswordButton;
  final String signedOutFromDevicesInfo;
  final String needHelp;
  final String contactSupport;
  final String passwordResetSuccess;
  final String passwordResetSuccessTitle;
  final String passwordResetSuccessSub;
  final String accountIsSecureTitle;
  final String loginWithNewPasswordSub;
  final String goToLogin;
  final String backToHome;
  final String emailNotFound;

  // Validation & States
  final String invalidEmail;
  final String invalidPassword;
  final String passwordMismatch;
  final String nameRequired;

  // Home Placeholder
  final String homePlaceholderTitle;
  final String homePlaceholderWelcome;
  final String logout;

  // Gender Selection Strings
  final String chooseYourGenderTitlePrefix;
  final String chooseYourGenderTitleHighlight;
  final String chooseGenderSub;
  final String male;
  final String female;
  final String selectIfMale;
  final String selectIfFemale;
  final String continueButton;
  final String genderPrivacyTitle;
  final String genderPrivacySub;

  // Nav Bar Strings
  final String navHome;
  final String navNamaz;
  final String navDua;
  final String navProgress;
  final String navProfile;

  // Qibla Strings
  final String qiblaTitle;
  final String qiblaSubTitle;
  final String qiblaCardPrefix;
  final String qiblaCardSuffix;
  final String qiblaFacingStatus;
  final String yourLocation;
  final String currentLocationPlaceholder;
  final String tapToRefresh;
  final String accuracy;
  final String accuracyHigh;
  final String accuracyMedium;
  final String accuracyLow;
  final String locationPermissionDenied;
  final String sensorUnavailable;


  const LocalizedStrings({
    required this.welcomeTitle,
    required this.welcomeSubtitle,
    required this.feature1Title,
    required this.feature1Sub,
    required this.feature2Title,
    required this.feature2Sub,
    required this.feature3Title,
    required this.feature3Sub,
    required this.getStarted,
    required this.alreadyHaveAccount,
    required this.privacyNotice,
    required this.welcomeBack,
    required this.loginSubTitle,
    required this.createYourAccount,
    required this.signUpSubTitle,
    required this.emailLabel,
    required this.emailHint,
    required this.nameLabel,
    required this.nameHint,
    required this.passwordLabel,
    required this.passwordHint,
    required this.confirmPasswordLabel,
    required this.confirmPasswordHint,
    required this.forgotPassword,
    required this.loginButton,
    required this.createAccountButton,
    required this.orDivider,
    required this.continueWithGoogle,
    required this.privacyBoxTitle,
    required this.privacyBoxSub,
    required this.dontHaveAccount,
    required this.signUp,
    required this.alreadyHaveAccountLink,
    required this.loginLink,
    required this.verifyYourEmail,
    required this.verificationCodeSentTo,
    required this.enterDigitCode,
    required this.resendCodeIn,
    required this.verifyAndContinue,
    required this.didntReceiveEmail,
    required this.resendCode,
    required this.codeMustBe6Digits,
    required this.invalidVerificationCode,
    required this.verificationCodeResent,
    required this.forgotPasswordTitle,
    required this.forgotPasswordSub,
    required this.passwordResetInfoCard,
    required this.rememberYourPassword,
    required this.sendResetLink,
    required this.backToLogin,
    required this.resetYourPassword,
    required this.resetPasswordSub,
    required this.newPasswordLabel,
    required this.newPasswordHint,
    required this.confirmNewPasswordLabel,
    required this.confirmNewPasswordHint,
    required this.passwordStrengthLabel,
    required this.passwordStrengthWeak,
    required this.passwordStrengthFair,
    required this.passwordStrengthGood,
    required this.passwordStrengthStrong,
    required this.passwordsMatch,
    required this.passwordsDoNotMatch,
    required this.resetPasswordButton,
    required this.signedOutFromDevicesInfo,
    required this.needHelp,
    required this.contactSupport,
    required this.passwordResetSuccess,
    required this.passwordResetSuccessTitle,
    required this.passwordResetSuccessSub,
    required this.accountIsSecureTitle,
    required this.loginWithNewPasswordSub,
    required this.goToLogin,
    required this.backToHome,
    required this.emailNotFound,
    required this.invalidEmail,
    required this.invalidPassword,
    required this.passwordMismatch,
    required this.nameRequired,
    required this.homePlaceholderTitle,
    required this.homePlaceholderWelcome,
    required this.logout,
    required this.chooseYourGenderTitlePrefix,
    required this.chooseYourGenderTitleHighlight,
    required this.chooseGenderSub,
    required this.male,
    required this.female,
    required this.selectIfMale,
    required this.selectIfFemale,
    required this.continueButton,
    required this.genderPrivacyTitle,
    required this.genderPrivacySub,
    required this.navHome,
    required this.navNamaz,
    required this.navDua,
    required this.navProgress,
    required this.navProfile,
    required this.qiblaTitle,
    required this.qiblaSubTitle,
    required this.qiblaCardPrefix,
    required this.qiblaCardSuffix,
    required this.qiblaFacingStatus,
    required this.yourLocation,
    required this.currentLocationPlaceholder,
    required this.tapToRefresh,
    required this.accuracy,
    required this.accuracyHigh,
    required this.accuracyMedium,
    required this.accuracyLow,
    required this.locationPermissionDenied,
    required this.sensorUnavailable,
  });


  static const Map<AppLanguage, LocalizedStrings> values = {
    AppLanguage.english: LocalizedStrings(
      welcomeTitle: 'Welcome to\nAmaal Tracker',
      welcomeSubtitle:
          'Track your ibadah, reflect on your journey\nand grow spiritually every single day.',
      feature1Title: 'Track Ibadah',
      feature1Sub: 'Build consistency in your worship',
      feature2Title: 'Read & Learn',
      feature2Sub: 'Quran, Health, Duas & more',
      feature3Title: 'Track Progress',
      feature3Sub: 'Track progress & become better everyday',
      getStarted: 'Get Started',
      alreadyHaveAccount: 'I Already Have an Account',
      privacyNotice: 'Your data is private and secure',
      welcomeBack: 'Welcome back',
      loginSubTitle: 'Login to continue your spiritual journey',
      createYourAccount: 'Create your account',
      signUpSubTitle: 'Join Amaal Tracker and start your spiritual journey today.',
      emailLabel: 'Email Address',
      emailHint: 'Enter your email address',
      nameLabel: 'Name',
      nameHint: 'Enter your name',
      passwordLabel: 'Password',
      passwordHint: 'Enter your password',
      confirmPasswordLabel: 'Confirm Password',
      confirmPasswordHint: 'Confirm your password',
      forgotPassword: 'Forgot Password?',
      loginButton: 'Login',
      createAccountButton: 'Create Account',
      orDivider: 'OR',
      continueWithGoogle: 'Continue with Google',
      privacyBoxTitle: 'Your data is private and secure',
      privacyBoxSub: 'We never share your information',
      dontHaveAccount: "Don't have an account?",
      signUp: 'Sign Up',
      alreadyHaveAccountLink: 'Already have an account?',
      loginLink: 'Login',
      verifyYourEmail: 'Verify your Email',
      verificationCodeSentTo: 'We have sent a 6-digit verification code to',
      enterDigitCode: 'Enter the 6-digit code',
      resendCodeIn: 'Resend code in',
      verifyAndContinue: 'Verify & Continue',
      didntReceiveEmail: "Didn't receive the email?",
      resendCode: 'Resend Code',
      codeMustBe6Digits: 'Please enter the complete 6-digit code',
      invalidVerificationCode: 'Invalid verification code. Please try again.',
      verificationCodeResent: 'Verification code sent successfully',
      forgotPasswordTitle: 'Forgot Password?',
      forgotPasswordSub:
          "No worries! Enter your email address and we'll send you a link to reset your password.",
      passwordResetInfoCard:
          "We'll send a password reset link to your registered email address.",
      rememberYourPassword: 'Remember your password?',
      sendResetLink: 'Send Reset Link',
      backToLogin: 'Back to Login',
      resetYourPassword: 'Reset Your Password',
      resetPasswordSub: 'Enter your new password below to reset your password.',
      newPasswordLabel: 'New Password',
      newPasswordHint: 'Enter your new password',
      confirmNewPasswordLabel: 'Confirm New Password',
      confirmNewPasswordHint: 'Re-enter your new password',
      passwordStrengthLabel: 'Password strength:',
      passwordStrengthWeak: 'Weak',
      passwordStrengthFair: 'Fair',
      passwordStrengthGood: 'Good',
      passwordStrengthStrong: 'Strong',
      passwordsMatch: 'Passwords match',
      passwordsDoNotMatch: 'Passwords do not match',
      resetPasswordButton: 'Reset Password',
      signedOutFromDevicesInfo:
          'You will be signed out from all devices after resetting your password.',
      needHelp: 'Need help?',
      contactSupport: 'Contact Support',
      passwordResetSuccess: 'Password reset successful!',
      passwordResetSuccessTitle: 'Password Reset\nSuccessful!',
      passwordResetSuccessSub: 'Your password has been reset successfully.',
      accountIsSecureTitle: 'Your account is secure',
      loginWithNewPasswordSub: 'You can now login with your new password.',
      goToLogin: 'Go to Login',
      backToHome: 'Back to Home',
      emailNotFound: 'Email address not found. Please check and try again.',
      invalidEmail: 'Please enter a valid email address',
      invalidPassword: 'Password must be at least 8 characters',
      passwordMismatch: 'Passwords do not match',
      nameRequired: 'Please enter your name',
      homePlaceholderTitle: 'Home Dashboard',
      homePlaceholderWelcome: 'Welcome to Amaal Tracker!',
      logout: 'Log Out',
      chooseYourGenderTitlePrefix: 'Choose Your ',
      chooseYourGenderTitleHighlight: 'Gender',
      chooseGenderSub: 'This helps us personalize your experience better.',
      male: 'Male',
      female: 'Female',
      selectIfMale: 'Select if you are male',
      selectIfFemale: 'Select if you are female',
      continueButton: 'Continue',
      genderPrivacyTitle: 'Your information is safe and secure',
      genderPrivacySub: 'We respect your privacy and keep your data confidential.',
      navHome: 'Home',
      navNamaz: 'Namaz',
      navDua: 'Dua',
      navProgress: 'Progress',
      navProfile: 'Profile',
      qiblaTitle: 'Qibla Direction',
      qiblaSubTitle: 'Find the direction of the Qibla from your location',
      qiblaCardPrefix: 'Qibla is',
      qiblaCardSuffix: 'from your location',
      qiblaFacingStatus: 'You are facing the Qibla direction',
      yourLocation: 'Your Location',
      currentLocationPlaceholder: 'Current Location',
      tapToRefresh: 'Tap to refresh',
      accuracy: 'Accuracy',
      accuracyHigh: 'High',
      accuracyMedium: 'Medium',
      accuracyLow: 'Low',
      locationPermissionDenied: 'Location permission is required to calculate Qibla direction.',
      sensorUnavailable: 'Compass sensor is not available on this device.',
    ),
    AppLanguage.arabic: LocalizedStrings(
      welcomeTitle: 'مرحباً بك في\nتتبع الأعمال',
      welcomeSubtitle:
          'تتبع عبادتك، وتأمل في رحلتك\nوانمُ روحياً كل يوم.',
      feature1Title: 'تتبع العبادات',
      feature1Sub: 'ابنِ الاستمرارية في عباداتك',
      feature2Title: 'اقرأ وتعلّم',
      feature2Sub: 'القرآن، الصحة، والأدعية',
      feature3Title: 'تتبع التقدم',
      feature3Sub: 'تتبع تقدمك وكن أفضل كل يوم',
      getStarted: 'ابدأ الآن',
      alreadyHaveAccount: 'لدي حساب بالفعل',
      privacyNotice: 'بياناتك خاصة وآمنة',
      welcomeBack: 'مرحباً بعودتك',
      loginSubTitle: 'سجل الدخول لمتابعة رحلتك الروحية',
      createYourAccount: 'أنشئ حسابك',
      signUpSubTitle: 'انضم إلى تتبع الأعمال وابدأ رحلتك الروحية اليوم.',
      emailLabel: 'البريد الإلكتروني',
      emailHint: 'أدخل بريدك الإلكتروني',
      nameLabel: 'الاسم',
      nameHint: 'أدخل اسمك',
      passwordLabel: 'كلمة المرور',
      passwordHint: 'أدخل كلمة المرور',
      confirmPasswordLabel: 'تأكيد كلمة المرور',
      confirmPasswordHint: 'تأكيد كلمة المرور الخاصة بك',
      forgotPassword: 'هل نسيت كلمة المرور؟',
      loginButton: 'تسجيل الدخول',
      createAccountButton: 'إنشاء حساب',
      orDivider: 'أو',
      continueWithGoogle: 'المتابعة باستخدام جوجل',
      privacyBoxTitle: 'بياناتك خاصة وآمنة',
      privacyBoxSub: 'نحن لا نشارك معلوماتك أبدًا',
      dontHaveAccount: 'ليس لديك حساب؟',
      signUp: 'إنشاء حساب',
      alreadyHaveAccountLink: 'لديك حساب بالفعل؟',
      loginLink: 'تسجيل الدخول',
      verifyYourEmail: 'تأكيد البريد الإلكتروني',
      verificationCodeSentTo: 'لقد أرسلنا رمز التحقق المكون من 6 أرقام إلى',
      enterDigitCode: 'أدخل الرمز المكون من 6 أرقام',
      resendCodeIn: 'إعادة إرسال الرمز خلال',
      verifyAndContinue: 'التحقق والمتابعة',
      didntReceiveEmail: 'لم تصلك الرسالة الإلكترونية؟',
      resendCode: 'إعادة إرسال الرمز',
      codeMustBe6Digits: 'يرجى إدخال الرمز المكون من 6 أرقام كاملاً',
      invalidVerificationCode: 'رمز التحقق غير صحيح. يرجى المحاولة مرة أخرى.',
      verificationCodeResent: 'تم إرسال رمز التحقق بنجاح',
      forgotPasswordTitle: 'هل نسيت كلمة المرور؟',
      forgotPasswordSub:
          'لا تقلق! أدخل بريدك الإلكتروني وسنرسل لك رابطاً لإعادة ضبط كلمة المرور.',
      passwordResetInfoCard:
          'سنرسل رابط إعادة ضبط كلمة المرور إلى بريدك الإلكتروني المسجل.',
      rememberYourPassword: 'تذكرت كلمة المرور؟',
      sendResetLink: 'إرسال رابط الإعادة',
      backToLogin: 'العودة لتسجيل الدخول',
      resetYourPassword: 'إعادة ضبط كلمة المرور',
      resetPasswordSub: 'أدخل كلمة المرور الجديدة أدناه لإعادة الضبط.',
      newPasswordLabel: 'كلمة المرور الجديدة',
      newPasswordHint: 'أدخل كلمة المرور الجديدة',
      confirmNewPasswordLabel: 'تأكيد كلمة المرور الجديدة',
      confirmNewPasswordHint: 'أعد إدخال كلمة المرور الجديدة',
      passwordStrengthLabel: 'قوة كلمة المرور:',
      passwordStrengthWeak: 'ضعيفة',
      passwordStrengthFair: 'مقبولة',
      passwordStrengthGood: 'جيدة',
      passwordStrengthStrong: 'قوية',
      passwordsMatch: 'كلمات المرور متطابقة',
      passwordsDoNotMatch: 'كلمات المرور غير متطابقة',
      resetPasswordButton: 'إعادة ضبط كلمة المرور',
      signedOutFromDevicesInfo:
          'سيتم تسجيل خروجك من جميع الأجهزة بعد إعادة ضبط كلمة المرور.',
      needHelp: 'تحتاج إلى مساعدة؟',
      contactSupport: 'الاتصال بالدعم',
      passwordResetSuccess: 'تم إعادة ضبط كلمة المرور بنجاح!',
      passwordResetSuccessTitle: 'تم إعادة ضبط كلمة المرور\nبنجاح!',
      passwordResetSuccessSub: 'تم إعادة ضبط كلمة المرور الخاصة بك بنجاح.',
      accountIsSecureTitle: 'حسابك آمن',
      loginWithNewPasswordSub: 'يمكنك الآن تسجيل الدخول باستخدام كلمة المرور الجديدة.',
      goToLogin: 'الانتقال إلى تسجيل الدخول',
      backToHome: 'العودة إلى الرئيسية',
      emailNotFound: 'البريد الإلكتروني غير موجود. يرجى التحقق والمحاولة مرة أخرى.',
      invalidEmail: 'يرجى إدخال بريد إلكتروني صحيح',
      invalidPassword: 'يجب أن لا تقل كلمة المرور عن 8 أحرف',
      passwordMismatch: 'كلمات المرور غير متطابقة',
      nameRequired: 'يرجى إدخال الاسم',
      homePlaceholderTitle: 'الشاشة الرئيسية',
      homePlaceholderWelcome: 'أهلاً بك في تتبع الأعمال!',
      logout: 'تسجيل الخروج',
      chooseYourGenderTitlePrefix: 'اختر ',
      chooseYourGenderTitleHighlight: 'جنسك',
      chooseGenderSub: 'هذا يساعدنا في تخصيص تجربتك بشكل أفضل.',
      male: 'ذكر',
      female: 'أنثى',
      selectIfMale: 'اختر إذا كنت ذكراً',
      selectIfFemale: 'اختر إذا كنت أنثى',
      continueButton: 'متابعة',
      genderPrivacyTitle: 'معلوماتك آمنة ومحمية',
      genderPrivacySub: 'نحن نحترم خصوصيتك ونحافظ على سرية بياناتك.',
      navHome: 'الرئيسية',
      navNamaz: 'الصلاة',
      navDua: 'الدعاء',
      navProgress: 'التقدم',
      navProfile: 'الملف الشخصي',
      qiblaTitle: 'اتجاه القبلة',
      qiblaSubTitle: 'ابحث عن اتجاه القبلة من موقعك',
      qiblaCardPrefix: 'القبلة تبعد',
      qiblaCardSuffix: 'من موقعك',
      qiblaFacingStatus: 'أنت تواجه اتجاه القبلة',
      yourLocation: 'موقعك',
      currentLocationPlaceholder: 'الموقع الحالي',
      tapToRefresh: 'انقر لتحديث الموقع',
      accuracy: 'الدقة',
      accuracyHigh: 'عالية',
      accuracyMedium: 'متوسطة',
      accuracyLow: 'منخفضة',
      locationPermissionDenied: 'إذن الموقع مطلوب لحساب اتجاه القبلة.',
      sensorUnavailable: 'مستشعر البوصلة غير متوفر على هذا الجهاز.',
    ),
    AppLanguage.urdu: LocalizedStrings(
      welcomeTitle: 'اعمال ٹریکر میں\nخوش آمدید',
      welcomeSubtitle:
          'اپنی عبادات کا ٹریک رکھیں، اپنے سفر پر غور کریں\nاور ہر دن روحانی طور پر ترقی کریں۔',
      feature1Title: 'عبادات کا ٹریک',
      feature1Sub: 'اپنی عبادت میں تسلسل بنائیں',
      feature2Title: 'پڑھیں اور سیکھیں',
      feature2Sub: 'قرآن، صحت، دعائیں اور مزید',
      feature3Title: 'ترقی کا ٹریک',
      feature3Sub: 'پیش رفت دیکھیں اور روز بہتر بنیں',
      getStarted: 'شروع کریں',
      alreadyHaveAccount: 'میرا پہلے سے اکاؤنٹ ہے',
      privacyNotice: 'آپ کا ڈیٹا نجی اور محفوظ ہے',
      welcomeBack: 'خوش آمدید',
      loginSubTitle: 'اپنے روحانی سفر کو جاری رکھنے کے لیے لاگ ان کریں',
      createYourAccount: 'اپنا اکاؤنٹ بنائیں',
      signUpSubTitle: 'اعمال ٹریکر میں شامل ہوں اور آج ہی اپنا روحانی سفر شروع کریں۔',
      emailLabel: 'ای میل ایڈریس',
      emailHint: 'اپنا ای میل ایڈریس درج کریں',
      nameLabel: 'نام',
      nameHint: 'اپنا نام درج کریں',
      passwordLabel: 'پاس ورڈ',
      passwordHint: 'اپنا پاس ورڈ درج کریں',
      confirmPasswordLabel: 'پاس ورڈ کی تصدیق کریں',
      confirmPasswordHint: 'اپنے پاس ورڈ کی تصدیق کریں',
      forgotPassword: 'پاس ورڈ بھول گئے؟',
      loginButton: 'لاگ ان کریں',
      createAccountButton: 'اکاؤنٹ بنائیں',
      orDivider: 'یا',
      continueWithGoogle: 'گوگل کے ساتھ جاری رکھیں',
      privacyBoxTitle: 'آپ کا ڈیٹا نجی اور محفوظ ہے',
      privacyBoxSub: 'ہم آپ کی معلومات کو کبھی شیئر نہیں کرتے',
      dontHaveAccount: 'اکاؤنٹ نہیں ہے؟',
      signUp: 'سائن اپ کریں',
      alreadyHaveAccountLink: 'پہلے سے اکاؤنٹ ہے؟',
      loginLink: 'لاگ ان کریں',
      verifyYourEmail: 'ای میل کی تصدیق کریں',
      verificationCodeSentTo: 'ہم نے 6 ہندسوں کا تصدیقی کوڈ بھیجا ہے',
      enterDigitCode: '6 ہندسوں کا کوڈ درج کریں',
      resendCodeIn: 'کوڈ دوبارہ بھیجیں',
      verifyAndContinue: 'تصدیق کریں اور جاری رکھیں',
      didntReceiveEmail: 'ای میل موصول نہیں ہوئی؟',
      resendCode: 'کوڈ دوبارہ بھیجیں',
      codeMustBe6Digits: 'برائے مہربانی مکمل 6 ہندسوں کا کوڈ درج کریں',
      invalidVerificationCode: 'تصدیقی کوڈ غلط ہے۔ دوبارہ کوشش کریں۔',
      verificationCodeResent: 'تصدیقی کوڈ کامیابی سے بھیج دیا گیا',
      forgotPasswordTitle: 'پاس ورڈ بھول گئے؟',
      forgotPasswordSub:
          'فکر نہ کریں! اپنا ای میل درج کریں اور ہم آپ کو پاس ورڈ ری سیٹ لنک بھیجیں گے۔',
      passwordResetInfoCard:
          'ہم آپ کے رجسٹرڈ ای میل ایڈریس پر پاس ورڈ ری سیٹ لنک بھیجیں گے۔',
      rememberYourPassword: 'پاس ورڈ یاد آ گیا؟',
      sendResetLink: 'ری سیٹ لنک بھیجیں',
      backToLogin: 'لاگ ان پر واپس جائیں',
      resetYourPassword: 'پاس ورڈ ری سیٹ کریں',
      resetPasswordSub: 'پاس ورڈ ری سیٹ کرنے کے لیے نیچے نیا پاس ورڈ درج کریں۔',
      newPasswordLabel: 'نیا پاس ورڈ',
      newPasswordHint: 'اپنا نیا پاس ورڈ درج کریں',
      confirmNewPasswordLabel: 'نئے پاس ورڈ کی تصدیق کریں',
      confirmNewPasswordHint: 'اپنا نیا پاس ورڈ دوبارہ درج کریں',
      passwordStrengthLabel: 'پاس ورڈ کی طاقت:',
      passwordStrengthWeak: 'کمزور',
      passwordStrengthFair: 'مناسب',
      passwordStrengthGood: 'اچھا',
      passwordStrengthStrong: 'مضبوط',
      passwordsMatch: 'پاس ورڈ مطابقت رکھتے ہیں',
      passwordsDoNotMatch: 'پاس ورڈ مطابقت نہیں رکھتے',
      resetPasswordButton: 'پاس ورڈ ری سیٹ کریں',
      signedOutFromDevicesInfo:
          'پاس ورڈ ری سیٹ کرنے کے بعد آپ کو تمام ڈیوائسز سے سائن آؤٹ کر دیا جائے گا۔',
      needHelp: 'مدد چاہیے؟',
      contactSupport: 'سپورٹ سے رابطہ کریں',
      passwordResetSuccess: 'پاس ورڈ کامیابی سے ری سیٹ ہو گیا!',
      passwordResetSuccessTitle: 'پاس ورڈ کامیابی سے\nری سیٹ ہو گیا!',
      passwordResetSuccessSub: 'آپ کا پاس ورڈ کامیابی سے ری سیٹ کر دیا گیا ہے۔',
      accountIsSecureTitle: 'آپ کا اکاؤنٹ محفوظ ہے',
      loginWithNewPasswordSub: 'اب آپ اپنے نئے پاس ورڈ کے ساتھ لاگ ان کر سکتے ہیں۔',
      goToLogin: 'لاگ ان پر جائیں',
      backToHome: 'ہوم پر واپس جائیں',
      emailNotFound: 'ای میل ایڈریس نہیں ملا۔ برائے مہربانی چیک کریں اور دوبارہ کوشش کریں۔',
      invalidEmail: 'برائے مہربانی درست ای میل ایڈریس درج کریں',
      invalidPassword: 'پاس ورڈ کم از کم 8 حروف کا ہونا چاہیے',
      passwordMismatch: 'پاس ورڈ مختلف ہیں',
      nameRequired: 'برائے مہربانی اپنا نام درج کریں',
      homePlaceholderTitle: 'ہوم ڈیش بورڈ',
      homePlaceholderWelcome: 'اعمال ٹریکر میں خوش آمدید!',
      logout: 'لاگ آؤٹ',
      chooseYourGenderTitlePrefix: 'اپنا جینڈر ',
      chooseYourGenderTitleHighlight: 'منتخب کریں',
      chooseGenderSub: 'یہ آپ کے تجربے کو بہتر بنانے میں ہماری مدد کرتا ہے۔',
      male: 'مرد',
      female: 'عورت',
      selectIfMale: 'اگر آپ مرد ہیں تو منتخب کریں',
      selectIfFemale: 'اگر آپ عورت ہیں تو منتخب کریں',
      continueButton: 'جاری رکھیں',
      genderPrivacyTitle: 'آپ کی معلومات محفوظ ہے',
      genderPrivacySub: 'ہم آپ کی پرائیویسی کا احترام کرتے ہیں اور آپ کا ڈیٹا راز میں رکھتے ہیں۔',
      navHome: 'ہوم',
      navNamaz: 'نماز',
      navDua: 'دعا',
      navProgress: 'ترقی',
      navProfile: 'پروفائل',
      qiblaTitle: 'قبلہ کی سمت',
      qiblaSubTitle: 'اپنے مقام سے قبلہ کی سمت معلوم کریں',
      qiblaCardPrefix: 'قبلہ',
      qiblaCardSuffix: 'کے فاصلے پر ہے',
      qiblaFacingStatus: 'آپ قبلہ کی سمت کا سامنا کر رہے ہیں',
      yourLocation: 'آپ کا مقام',
      currentLocationPlaceholder: 'موجودہ مقام',
      tapToRefresh: 'مقام کو دوبارہ تازہ کرنے کے لیے ٹیپ کریں',
      accuracy: 'درستگی',
      accuracyHigh: 'زیادہ',
      accuracyMedium: 'درمیانی',
      accuracyLow: 'کم',
      locationPermissionDenied: 'قبلہ کی سمت معلوم کرنے کے لیے مقام کی اجازت ضروری ہے۔',
      sensorUnavailable: 'اس ڈیوائس پر قطب نما سنسر دستیاب نہیں ہے۔',
    ),
    AppLanguage.hindi: LocalizedStrings(
      welcomeTitle: 'अमाल ट्रैकर में\nआपका स्वागत है',
      welcomeSubtitle:
          'अपनी इबादत का ध्यान रखें, अपनी यात्रा पर विचार करें\nऔर हर दिन आध्यात्मिक रूप से आगे बढ़ें।',
      feature1Title: 'इबादत ट्रैक करें',
      feature1Sub: 'अपनी पूजा में निरंतरता बनाएं',
      feature2Title: 'पढ़ें और सीखें',
      feature2Sub: 'कुरान, स्वास्थ्य, दुआएं और अधिक',
      feature3Title: 'प्रगति ट्रैक करें',
      feature3Sub: 'प्रगति देखें और हर दिन बेहतर बनें',
      getStarted: 'शुरू करें',
      alreadyHaveAccount: 'मेरा पहले से एक खाता है',
      privacyNotice: 'आपका डेटा निजी और सुरक्षित है',
      welcomeBack: 'वापसी पर आपका स्वागत है',
      loginSubTitle: 'अपनी आध्यात्मिक यात्रा जारी रखने के लिए लॉगिन करें',
      createYourAccount: 'अपना खाता बनाएं',
      signUpSubTitle: 'अमाल ट्रैकर से जुड़ें और आज ही अपनी आध्यात्मिक यात्रा शुरू करें।',
      emailLabel: 'ईमेल पता',
      emailHint: 'अपना ईमेल पता दर्ज करें',
      nameLabel: 'नाम',
      nameHint: 'अपना नाम दर्ज करें',
      passwordLabel: 'पासवर्ड',
      passwordHint: 'अपना पासवर्ड दर्ज करें',
      confirmPasswordLabel: 'पासवर्ड की पुष्टि करें',
      confirmPasswordHint: 'अपने पासवर्ड की पुष्टि करें',
      forgotPassword: 'पासवर्ड भूल गए?',
      loginButton: 'लॉगिन',
      createAccountButton: 'खाता बनाएं',
      orDivider: 'या',
      continueWithGoogle: 'गूगल के साथ जारी रखें',
      privacyBoxTitle: 'आपका डेटा निजी और सुरक्षित है',
      privacyBoxSub: 'हम आपकी जानकारी कभी साझा नहीं करते',
      dontHaveAccount: 'क्या आपके पास खाता नहीं है?',
      signUp: 'साइन अप',
      alreadyHaveAccountLink: 'पहले से ही एक खाता है?',
      loginLink: 'लॉगिन',
      verifyYourEmail: 'अपना ईमेल सत्यापित करें',
      verificationCodeSentTo: 'हमने 6 अंकों का सत्यापन कोड भेजा है',
      enterDigitCode: '6 अंकों का कोड दर्ज करें',
      resendCodeIn: 'कोड पुनः भेजें',
      verifyAndContinue: 'सत्यापित करें और आगे बढ़ें',
      didntReceiveEmail: 'ईमेल प्राप्त नहीं हुआ?',
      resendCode: 'कोड दोबारा भेजें',
      codeMustBe6Digits: 'कृपया पूरा 6 अंकों का कोड दर्ज करें',
      invalidVerificationCode: 'अमान्य सत्यापन कोड। कृपया पुनः प्रयास करें।',
      verificationCodeResent: 'सत्यापन कोड सफलतापूर्वक भेजा गया',
      forgotPasswordTitle: 'पासवर्ड भूल गए?',
      forgotPasswordSub:
          'चिंता न करें! अपना ईमेल पता दर्ज करें और हम आपको पासवर्ड रीसेट लिंक भेजेंगे।',
      passwordResetInfoCard:
          'हम आपके पंजीकृत ईमेल पते पर एक पासवर्ड रीसेट लिंक भेजेंगे।',
      rememberYourPassword: 'अपना पासवर्ड याद है?',
      sendResetLink: 'रीसेट लिंक भेजें',
      backToLogin: 'लॉगिन पर वापस जाएं',
      resetYourPassword: 'अपना पासवर्ड रीसेट करें',
      resetPasswordSub: 'अपना पासवर्ड रीसेट करने के लिए नीचे नया पासवर्ड दर्ज करें।',
      newPasswordLabel: 'नया पासवर्ड',
      newPasswordHint: 'अपना नया पासवर्ड दर्ज करें',
      confirmNewPasswordLabel: 'नया पासवर्ड पुष्टि करें',
      confirmNewPasswordHint: 'अपना नया पासवर्ड पुनः दर्ज करें',
      passwordStrengthLabel: 'पासवर्ड की ताकत:',
      passwordStrengthWeak: 'कमजोर',
      passwordStrengthFair: 'समान्य',
      passwordStrengthGood: 'अच्छा',
      passwordStrengthStrong: 'मजबूत',
      passwordsMatch: 'पासवर्ड मेल खाते हैं',
      passwordsDoNotMatch: 'पासवर्ड मेल नहीं खाते',
      resetPasswordButton: 'पासवर्ड रीसेट करें',
      signedOutFromDevicesInfo:
          'पासवर्ड रीसेट करने के बाद आप सभी उपकरणों से साइन आउट हो जाएंगे।',
      needHelp: 'सहायता चाहिए?',
      contactSupport: 'सहायता से संपर्क करें',
      passwordResetSuccess: 'पासवर्ड सफलतापूर्वक रीसेट हो गया!',
      passwordResetSuccessTitle: 'पासवर्ड सफलता पूर्वक\nरीसेट हो गया!',
      passwordResetSuccessSub: 'आपका पासवर्ड सफलता पूर्वक रीसेट कर दिया गया है।',
      accountIsSecureTitle: 'आपका खाता सुरक्षित है',
      loginWithNewPasswordSub: 'अब आप अपने नए पासवर्ड के साथ लॉगिन कर सकते हैं।',
      goToLogin: 'लॉगिन पर जाएं',
      backToHome: 'होम पर वापस जाएं',
      emailNotFound: 'ईमेल पता नहीं मिला। कृपया जांचें और पुनः प्रयास करें।',
      invalidEmail: 'कृपया एक मान्य ईमेल पता दर्ज करें',
      invalidPassword: 'पासवर्ड कम से कम 8 अक्षरों का होना चाहिए',
      passwordMismatch: 'पासवर्ड मेल नहीं खाते',
      nameRequired: 'कृपया अपना नाम दर्ज करें',
      homePlaceholderTitle: 'होम डैशबोर्ड',
      homePlaceholderWelcome: 'अमाल ट्रैकर में आपका स्वागत है!',
      logout: 'लॉग आउट',
      chooseYourGenderTitlePrefix: 'अपना लिंग ',
      chooseYourGenderTitleHighlight: 'चुनें',
      chooseGenderSub: 'यह आपके अनुभव को बेहतर बनाने में मदद करता है।',
      male: 'पुरुष',
      female: 'महिला',
      selectIfMale: 'यदि आप पुरुष हैं तो चुनें',
      selectIfFemale: 'यदि आप महिला हैं तो चुनें',
      continueButton: 'जारी रखें',
      genderPrivacyTitle: 'आपकी जानकारी सुरक्षित है',
      genderPrivacySub: 'हम आपकी गोपनीयता का सम्मान करते हैं और आपके डेटा को गोपनीय रखते हैं।',
      navHome: 'होम',
      navNamaz: 'नमाज़',
      navDua: 'दुआ',
      navProgress: 'प्रगति',
      navProfile: 'प्रोफ़ाइल',
      qiblaTitle: 'क़िबला दिशा',
      qiblaSubTitle: 'अपने स्थान से क़िबला की दिशा ज्ञात करें',
      qiblaCardPrefix: 'क़िबला',
      qiblaCardSuffix: 'पर है',
      qiblaFacingStatus: 'आप क़िबला दिशा की ओर हैं',
      yourLocation: 'आपका स्थान',
      currentLocationPlaceholder: 'वर्तमान स्थान',
      tapToRefresh: 'स्थान ताज़ा करने के लिए टैप करें',
      accuracy: 'सटीकता',
      accuracyHigh: 'उच्च',
      accuracyMedium: 'मध्यम',
      accuracyLow: 'कम',
      locationPermissionDenied: 'क़िबला दिशा की गणना के लिए स्थान अनुमति आवश्यक है।',
      sensorUnavailable: 'इस उपकरण पर कंपास सेंसर उपलब्ध नहीं है।',
    ),

  };

  static LocalizedStrings of(AppLanguage language) {
    return values[language] ?? values[AppLanguage.english]!;
  }
}
