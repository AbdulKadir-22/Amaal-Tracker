import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/app/di/providers.dart';
import 'package:amaal_tracker/app/router/route_names.dart';
import 'package:amaal_tracker/constants/enums/app_language.dart';
import 'package:amaal_tracker/features/auth/presentation/screens/password_reset_success_screen.dart';
import 'package:go_router/go_router.dart';

void main() {
  Widget createTestableWidget({required String initialLocation, required GoRouter router}) {
    return ProviderScope(
      overrides: [
        languageProvider.overrideWithValue(AppLanguage.english),
      ],
      child: MaterialApp.router(
        routerConfig: router,
      ),
    );
  }

  group('PasswordResetSuccessScreen Widget Tests', () {
    testWidgets('renders all required elements and texts correctly', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = GoRouter(
        initialLocation: '/test',
        routes: [
          GoRoute(
            path: '/test',
            builder: (context, state) => const PasswordResetSuccessScreen(),
          ),
          GoRoute(
            path: RouteNames.loginPath,
            builder: (context, state) => const Scaffold(body: Text('Login Screen Mock')),
          ),
          GoRoute(
            path: RouteNames.welcomePath,
            builder: (context, state) => const Scaffold(body: Text('Welcome Screen Mock')),
          ),
        ],
      );

      await tester.pumpWidget(createTestableWidget(initialLocation: '/test', router: router));
      await tester.pumpAndSettle();

      // Verify title & subtitle
      expect(find.textContaining('Password Reset'), findsOneWidget);
      expect(find.text('Your password has been reset successfully.'), findsOneWidget);

      // Verify security card
      expect(find.text('Your account is secure'), findsOneWidget);
      expect(find.text('You can now login with your new password.'), findsOneWidget);

      // Verify buttons
      expect(find.text('Go to Login'), findsOneWidget);
      expect(find.text('Back to Home'), findsOneWidget);

      // Verify success check icon
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);

      // Verify contact support footer
      expect(find.textContaining('Need help?'), findsOneWidget);
      expect(find.text('Contact Support'), findsOneWidget);
    });

    testWidgets('navigates to login screen when "Go to Login" button is tapped', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = GoRouter(
        initialLocation: '/test',
        routes: [
          GoRoute(
            path: '/test',
            builder: (context, state) => const PasswordResetSuccessScreen(),
          ),
          GoRoute(
            path: RouteNames.loginPath,
            builder: (context, state) => const Scaffold(body: Text('Login Screen Mock')),
          ),
        ],
      );

      await tester.pumpWidget(createTestableWidget(initialLocation: '/test', router: router));
      await tester.pumpAndSettle();

      final loginBtn = find.text('Go to Login');
      expect(loginBtn, findsOneWidget);

      await tester.tap(loginBtn);
      await tester.pumpAndSettle();

      expect(find.text('Login Screen Mock'), findsOneWidget);
    });

    testWidgets('navigates to welcome screen when "Back to Home" button is tapped', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = GoRouter(
        initialLocation: '/test',
        routes: [
          GoRoute(
            path: '/test',
            builder: (context, state) => const PasswordResetSuccessScreen(),
          ),
          GoRoute(
            path: RouteNames.welcomePath,
            builder: (context, state) => const Scaffold(body: Text('Welcome Screen Mock')),
          ),
        ],
      );

      await tester.pumpWidget(createTestableWidget(initialLocation: '/test', router: router));
      await tester.pumpAndSettle();

      final homeBtn = find.text('Back to Home');
      expect(homeBtn, findsOneWidget);

      await tester.tap(homeBtn);
      await tester.pumpAndSettle();

      expect(find.text('Welcome Screen Mock'), findsOneWidget);
    });
  });
}
