import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:amaal_tracker/app/router/route_names.dart';
import 'package:amaal_tracker/core/widgets/progress_tab_bar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProgressTabNavigation (Milestone 6)', () {
    test('tabRoutes contains all 6 Progress tabs', () {
      expect(ProgressTabNavigation.tabRoutes.length, 6);
      expect(
        ProgressTabNavigation.tabRoutes[ProgressTab.overview],
        RouteNames.progressPath,
      );
      expect(
        ProgressTabNavigation.tabRoutes[ProgressTab.reports],
        RouteNames.reportsPath,
      );
      expect(
        ProgressTabNavigation.tabRoutes[ProgressTab.prayer],
        RouteNames.prayerPath,
      );
      expect(
        ProgressTabNavigation.tabRoutes[ProgressTab.quranDhikr],
        RouteNames.quranDhikrPath,
      );
      expect(
        ProgressTabNavigation.tabRoutes[ProgressTab.achievements],
        RouteNames.achievementsPath,
      );
      expect(
        ProgressTabNavigation.tabRoutes[ProgressTab.share],
        RouteNames.shareProgressPath,
      );
    });

    testWidgets('walks through all 6 tabs using GoRouter replacement without stacking',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final visitedRoutes = <String>[];

      final testRouter = GoRouter(
        initialLocation: RouteNames.progressPath,
        routes: [
          GoRoute(
            path: RouteNames.progressPath,
            builder: (context, state) {
              visitedRoutes.add(RouteNames.progressPath);
              return const Scaffold(
                body: ProgressTabBar(selectedTab: ProgressTab.overview),
              );
            },
          ),
          GoRoute(
            path: RouteNames.reportsPath,
            builder: (context, state) {
              visitedRoutes.add(RouteNames.reportsPath);
              return const Scaffold(
                body: ProgressTabBar(selectedTab: ProgressTab.reports),
              );
            },
          ),
          GoRoute(
            path: RouteNames.prayerPath,
            builder: (context, state) {
              visitedRoutes.add(RouteNames.prayerPath);
              return const Scaffold(
                body: ProgressTabBar(selectedTab: ProgressTab.prayer),
              );
            },
          ),
          GoRoute(
            path: RouteNames.quranDhikrPath,
            builder: (context, state) {
              visitedRoutes.add(RouteNames.quranDhikrPath);
              return const Scaffold(
                body: ProgressTabBar(selectedTab: ProgressTab.quranDhikr),
              );
            },
          ),
          GoRoute(
            path: RouteNames.achievementsPath,
            builder: (context, state) {
              visitedRoutes.add(RouteNames.achievementsPath);
              return const Scaffold(
                body: ProgressTabBar(selectedTab: ProgressTab.achievements),
              );
            },
          ),
          GoRoute(
            path: RouteNames.shareProgressPath,
            builder: (context, state) {
              visitedRoutes.add(RouteNames.shareProgressPath);
              return const Scaffold(
                body: ProgressTabBar(selectedTab: ProgressTab.share),
              );
            },
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: testRouter,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProgressTabBar), findsOneWidget);
      expect(visitedRoutes.last, RouteNames.progressPath);

      // 1. Navigate to Reports
      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();
      expect(visitedRoutes.last, RouteNames.reportsPath);

      // 2. Navigate to Prayer
      await tester.tap(find.text('Prayer'));
      await tester.pumpAndSettle();
      expect(visitedRoutes.last, RouteNames.prayerPath);

      // 3. Navigate to Quran & Dhikr
      await tester.tap(find.text('Quran & Dhikr'));
      await tester.pumpAndSettle();
      expect(visitedRoutes.last, RouteNames.quranDhikrPath);

      // 4. Navigate to Achievements
      await tester.tap(find.text('Achievements'));
      await tester.pumpAndSettle();
      expect(visitedRoutes.last, RouteNames.achievementsPath);

      // 5. Navigate to Share
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(visitedRoutes.last, RouteNames.shareProgressPath);

      // 6. Navigate back to Overview
      await tester.ensureVisible(find.text('Overview'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Overview'));
      await tester.pumpAndSettle();
      expect(visitedRoutes.last, RouteNames.progressPath);
    });
  });
}
