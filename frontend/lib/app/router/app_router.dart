import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/choose_gender_screen.dart';
import '../../features/auth/presentation/screens/email_verification_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/password_reset_success_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/daily_habits/presentation/screens/daily_habits_placeholder_screen.dart';
import '../../features/home/presentation/screens/fasting_placeholder_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/home/presentation/screens/menstrual_mode_screen.dart';
import '../../features/home/presentation/screens/notifications_placeholder_screen.dart';
import '../../features/home/presentation/screens/qibla_placeholder_screen.dart';
import '../../features/home/presentation/screens/settings_placeholder_screen.dart';
import '../../features/nawafil/presentation/screens/nawafil_placeholder_screen.dart';
import '../../features/quran/presentation/screens/quran_placeholder_screen.dart';
import '../../features/salah/presentation/screens/salah_detail_placeholder_screen.dart';
import '../../features/salah/presentation/screens/salah_list_placeholder_screen.dart';
import '../../features/self_reflection/presentation/screens/self_reflection_placeholder_screen.dart';
import '../../features/zikr/presentation/screens/zikr_placeholder_screen.dart';
import 'route_names.dart';

abstract class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: RouteNames.splashPath,
    routes: [
      GoRoute(
        name: RouteNames.splash,
        path: RouteNames.splashPath,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        name: RouteNames.welcome,
        path: RouteNames.welcomePath,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        name: RouteNames.login,
        path: RouteNames.loginPath,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        name: RouteNames.signup,
        path: RouteNames.signupPath,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        name: RouteNames.verifyEmail,
        path: RouteNames.verifyEmailPath,
        builder: (context, state) {
          String email = 'abdulkadir@example.com';
          bool isPasswordReset = false;

          if (state.extra is Map<String, dynamic>) {
            final map = state.extra as Map<String, dynamic>;
            email = map['email'] as String? ?? email;
            isPasswordReset = map['isPasswordReset'] as bool? ?? false;
          } else if (state.extra is String) {
            email = state.extra as String;
          }

          return EmailVerificationScreen(
            email: email,
            isPasswordReset: isPasswordReset,
          );
        },
      ),
      GoRoute(
        name: RouteNames.forgotPassword,
        path: RouteNames.forgotPasswordPath,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        name: RouteNames.resetPassword,
        path: RouteNames.resetPasswordPath,
        builder: (context, state) {
          final email = state.extra as String? ?? 'abdulkadir@example.com';
          return ResetPasswordScreen(email: email);
        },
      ),
      GoRoute(
        name: RouteNames.resetPasswordSuccess,
        path: RouteNames.resetPasswordSuccessPath,
        builder: (context, state) => const PasswordResetSuccessScreen(),
      ),
      GoRoute(
        name: RouteNames.chooseGender,
        path: RouteNames.chooseGenderPath,
        builder: (context, state) => const ChooseGenderScreen(),
      ),
      GoRoute(
        name: RouteNames.home,
        path: RouteNames.homePath,
        builder: (context, state) => const HomeScreen(),
      ),

      // Phase 3 Routes
      GoRoute(
        name: RouteNames.settings,
        path: RouteNames.settingsPath,
        builder: (context, state) => const SettingsPlaceholderScreen(),
      ),
      GoRoute(
        name: RouteNames.qibla,
        path: RouteNames.qiblaPath,
        builder: (context, state) => const QiblaPlaceholderScreen(),
      ),
      GoRoute(
        name: RouteNames.notifications,
        path: RouteNames.notificationsPath,
        builder: (context, state) => const NotificationsPlaceholderScreen(),
      ),
      GoRoute(
        name: RouteNames.salah,
        path: RouteNames.salahPath,
        builder: (context, state) => const SalahListPlaceholderScreen(),
      ),
      GoRoute(
        name: RouteNames.salahDetail,
        path: RouteNames.salahDetailPath,
        builder: (context, state) {
          final salahName = state.pathParameters['salahName'] ?? 'Salah';
          return SalahDetailPlaceholderScreen(salahName: salahName);
        },
      ),
      GoRoute(
        name: RouteNames.quran,
        path: RouteNames.quranPath,
        builder: (context, state) => const QuranPlaceholderScreen(),
      ),
      GoRoute(
        name: RouteNames.zikr,
        path: RouteNames.zikrPath,
        builder: (context, state) => const ZikrPlaceholderScreen(),
      ),
      GoRoute(
        name: RouteNames.nawafil,
        path: RouteNames.nawafilPath,
        builder: (context, state) => const NawafilPlaceholderScreen(),
      ),
      GoRoute(
        name: RouteNames.dailyHabits,
        path: RouteNames.dailyHabitsPath,
        builder: (context, state) => const DailyHabitsPlaceholderScreen(),
      ),
      GoRoute(
        name: RouteNames.selfReflection,
        path: RouteNames.selfReflectionPath,
        builder: (context, state) => const SelfReflectionPlaceholderScreen(),
      ),
      GoRoute(
        name: RouteNames.fasting,
        path: RouteNames.fastingPath,
        builder: (context, state) => const FastingPlaceholderScreen(),
      ),
      GoRoute(
        name: RouteNames.menstrualMode,
        path: RouteNames.menstrualModePath,
        builder: (context, state) => const MenstrualModeScreen(),
      ),
    ],
  );
}
