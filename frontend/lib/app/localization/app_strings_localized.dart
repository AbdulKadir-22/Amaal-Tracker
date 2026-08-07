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
  final String loginTitle;
  final String signupTitle;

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
    required this.loginTitle,
    required this.signupTitle,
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
      loginTitle: 'Log In to Amaal Tracker',
      signupTitle: 'Create Your Account',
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
      loginTitle: 'تسجيل الدخول إلى تتبع الأعمال',
      signupTitle: 'إنشاء حساب جديد',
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
      loginTitle: 'اعمال ٹریکر میں لاگ ان کریں',
      signupTitle: 'نیا اکاؤنٹ بنائیں',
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
      loginTitle: 'अमाल ट्रैकर में लॉगिन करें',
      signupTitle: 'अपना खाता बनाएं',
    ),
  };

  static LocalizedStrings of(AppLanguage language) {
    return values[language] ?? values[AppLanguage.english]!;
  }
}
