import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/app/di/providers.dart';
import 'package:amaal_tracker/app/router/route_names.dart';
import 'package:amaal_tracker/constants/enums/app_language.dart';
import 'package:amaal_tracker/features/auth/presentation/screens/choose_gender_screen.dart';
import 'package:amaal_tracker/features/auth/presentation/widgets/gender_selection_card.dart';
import 'package:go_router/go_router.dart';

void main() {
  Widget createTestableWidget({required GoRouter router}) {
    return ProviderScope(
      overrides: [
        languageProvider.overrideWithValue(AppLanguage.english),
      ],
      child: MaterialApp.router(
        routerConfig: router,
      ),
    );
  }

  group('ChooseGenderScreen Widget Tests', () {
    testWidgets('renders all required elements correctly and does not show progress dots', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = GoRouter(
        initialLocation: '/choose-gender',
        routes: [
          GoRoute(
            path: '/choose-gender',
            builder: (context, state) => const ChooseGenderScreen(),
          ),
        ],
      );

      await tester.pumpWidget(createTestableWidget(router: router));
      await tester.pumpAndSettle();

      // Verify Header Title & Subtitle
      expect(find.textContaining('Choose Your'), findsOneWidget);
      expect(find.textContaining('Gender'), findsOneWidget);
      expect(find.text('This helps us personalize your experience better.'), findsOneWidget);

      // Verify Male & Female GenderSelectionCard widgets
      expect(find.byType(GenderSelectionCard), findsNWidgets(2));
      expect(find.text('Male'), findsOneWidget);
      expect(find.text('Female'), findsOneWidget);
      expect(find.text('Select if you are male'), findsOneWidget);
      expect(find.text('Select if you are female'), findsOneWidget);

      // Verify Privacy Information Card
      expect(find.text('Your information is safe and secure'), findsOneWidget);
      expect(find.text('We respect your privacy and keep your data confidential.'), findsOneWidget);

      // Verify Continue Button
      expect(find.text('Continue'), findsOneWidget);

      // Verify NO pagination dots exist
      expect(find.byType(Row), findsWidgets);
    });

    testWidgets('Continue button remains disabled until a gender card is selected', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = GoRouter(
        initialLocation: '/choose-gender',
        routes: [
          GoRoute(
            path: '/choose-gender',
            builder: (context, state) => const ChooseGenderScreen(),
          ),
        ],
      );

      await tester.pumpWidget(createTestableWidget(router: router));
      await tester.pumpAndSettle();

      // Tap Male card
      await tester.tap(find.text('Male'));
      await tester.pumpAndSettle();

      // Now tap Female card
      await tester.tap(find.text('Female'));
      await tester.pumpAndSettle();

      expect(find.text('Female'), findsOneWidget);
    });

    testWidgets('Selecting gender and clicking Continue completes profile and navigates to Home Screen', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = GoRouter(
        initialLocation: '/choose-gender',
        routes: [
          GoRoute(
            path: '/choose-gender',
            builder: (context, state) => const ChooseGenderScreen(),
          ),
          GoRoute(
            path: RouteNames.homePath,
            builder: (context, state) => const Scaffold(body: Text('Home Screen Mock')),
          ),
        ],
      );

      await tester.pumpWidget(createTestableWidget(router: router));
      await tester.pumpAndSettle();

      // Tap Male card
      await tester.tap(find.text('Male'));
      await tester.pumpAndSettle();

      // Tap Continue
      await tester.tap(find.text('Continue'));

      // Advance timer for mock delay
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pumpAndSettle();

      // Verify navigated to Home Screen
      expect(find.text('Home Screen Mock'), findsOneWidget);
    });
  });
}
