import 'package:go_router/go_router.dart';
import 'route_names.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/email_verification_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/password_reset_success_screen.dart';
import '../../features/auth/presentation/screens/choose_gender_screen.dart';
import '../../features/home/presentation/screens/home_placeholder_screen.dart';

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
        builder: (context, state) => const HomePlaceholderScreen(),
      ),
    ],
  );
}

