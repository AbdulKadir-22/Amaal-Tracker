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
  final String emailOrPhoneLabel;
  final String emailOrPhoneHint;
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

  // Validation & States
  final String invalidEmailOrPhone;
  final String invalidPassword;
  final String passwordMismatch;
  final String nameRequired;

  // Forgot Password Placeholder
  final String forgotPasswordTitle;
  final String forgotPasswordSub;
  final String sendResetLink;
  final String backToLogin;

  // Home Placeholder
  final String homePlaceholderTitle;
  final String homePlaceholderWelcome;
  final String logout;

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
    required this.emailOrPhoneLabel,
    required this.emailOrPhoneHint,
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
    required this.invalidEmailOrPhone,
    required this.invalidPassword,
    required this.passwordMismatch,
    required this.nameRequired,
    required this.forgotPasswordTitle,
    required this.forgotPasswordSub,
    required this.sendResetLink,
    required this.backToLogin,
    required this.homePlaceholderTitle,
    required this.homePlaceholderWelcome,
    required this.logout,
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
      emailOrPhoneLabel: 'Email or Phone Number',
      emailOrPhoneHint: 'Enter your email or phone number',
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
      invalidEmailOrPhone: 'Please enter a valid email or phone number',
      invalidPassword: 'Password must be at least 6 characters',
      passwordMismatch: 'Passwords do not match',
      nameRequired: 'Please enter your name',
      forgotPasswordTitle: 'Forgot Password',
      forgotPasswordSub: 'Enter your email to receive password reset instructions.',
      sendResetLink: 'Send Reset Link',
      backToLogin: 'Back to Login',
      homePlaceholderTitle: 'Home Dashboard',
      homePlaceholderWelcome: 'Welcome to Amaal Tracker!',
      logout: 'Log Out',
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
      emailOrPhoneLabel: 'البريد الإلكتروني أو رقم الهاتف',
      emailOrPhoneHint: 'أدخل البريد الإلكتروني أو رقم الهاتف',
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
      invalidEmailOrPhone: 'يرجى إدخال بريد إلكتروني أو رقم هاتف صحيح',
      invalidPassword: 'يجب أن لا تقل كلمة المرور عن 6 أحرف',
      passwordMismatch: 'كلمات المرور غير متطابقة',
      nameRequired: 'يرجى إدخال الاسم',
      forgotPasswordTitle: 'استعادة كلمة المرور',
      forgotPasswordSub: 'أدخل بريدك الإلكتروني لتلقي تعليمات إعادة الضبط.',
      sendResetLink: 'إرسال رابط الإعادة',
      backToLogin: 'العودة لتسجيل الدخول',
      homePlaceholderTitle: 'الشاشة الرئيسية',
      homePlaceholderWelcome: 'أهلاً بك في تتبع الأعمال!',
      logout: 'تسجيل الخروج',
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
      emailOrPhoneLabel: 'ای میل یا فون نمبر',
      emailOrPhoneHint: 'اپنا ای میل یا فون نمبر درج کریں',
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
      invalidEmailOrPhone: 'برائے مہربانی درست ای میل یا فون نمبر درج کریں',
      invalidPassword: 'پاس ورڈ کم از کم 6 حروف کا ہونا چاہیے',
      passwordMismatch: 'پاس ورڈ مختلف ہیں',
      nameRequired: 'برائے مہربانی اپنا نام درج کریں',
      forgotPasswordTitle: 'پاس ورڈ بھول گئے',
      forgotPasswordSub: 'ری سیٹ ہدایات حاصل کرنے کے لیے اپنا ای میل درج کریں۔',
      sendResetLink: 'ری سیٹ لنک بھیجیں',
      backToLogin: 'لاگ ان پر واپس جائیں',
      homePlaceholderTitle: 'ہوم ڈیش بورڈ',
      homePlaceholderWelcome: 'اعمال ٹریکر میں خوش آمدید!',
      logout: 'لاگ آؤٹ',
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
      emailOrPhoneLabel: 'ईमेल या फोन नंबर',
      emailOrPhoneHint: 'अपना ईमेल या फोन नंबर दर्ज करें',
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
      invalidEmailOrPhone: 'कृपया एक मान्य ईमेल या फोन नंबर दर्ज करें',
      invalidPassword: 'पासवर्ड कम से कम 6 अक्षरों का होना चाहिए',
      passwordMismatch: 'पासवर्ड मेल नहीं खाते',
      nameRequired: 'कृपया अपना नाम दर्ज करें',
      forgotPasswordTitle: 'पासवर्ड भूल गए',
      forgotPasswordSub: 'रीसेट निर्देश प्राप्त करने के लिए अपना ईमेल दर्ज करें।',
      sendResetLink: 'रीसेट लिंक भेजें',
      backToLogin: 'लॉगिन पर वापस जाएं',
      homePlaceholderTitle: 'होम डैशबोर्ड',
      homePlaceholderWelcome: 'अमाल ट्रैकर में आपका स्वागत है!',
      logout: 'लॉग आउट',
    ),
  };

  static LocalizedStrings of(AppLanguage language) {
    return values[language] ?? values[AppLanguage.english]!;
  }
}
