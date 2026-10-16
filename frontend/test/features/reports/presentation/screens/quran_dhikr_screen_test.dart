import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:amaal_tracker/app/di/providers.dart';
import 'package:amaal_tracker/app/router/route_names.dart';
import 'package:amaal_tracker/app/theme/app_colors.dart';
import 'package:amaal_tracker/core/time/day_rollover.dart';
import 'package:amaal_tracker/core/widgets/progress_quote_banner.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/reports_provider.dart'
    show reportsEnableListenersProvider;
import 'package:amaal_tracker/features/reports/domain/models/daily_dhikr_count.dart';
import 'package:amaal_tracker/features/reports/domain/models/dhikr_progress_summary.dart';
import 'package:amaal_tracker/features/reports/domain/models/quran_progress_summary.dart';
import 'package:amaal_tracker/features/reports/domain/models/recent_reading_day.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/domain/repositories/quran_dhikr_report_repository.dart';
import 'package:amaal_tracker/features/reports/presentation/screens/quran_dhikr_screen.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/quran_dhikr/dhikr_daily_count_chart.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/quran_dhikr/dhikr_progress_card.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/quran_dhikr/quran_dhikr_mode_toggle.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/quran_dhikr/quran_progress_card.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/quran_dhikr/quran_dhikr_stat_item.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/quran_dhikr/recent_reading_day_chip.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/quran_dhikr/recent_reading_strip.dart';

class _FakeHomeNotifier extends StateNotifier<HomeState>
    implements HomeNotifier {
  _FakeHomeNotifier()
      : super(const HomeState(hijriDate: '', gregorianDate: ''));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FixedDayRolloverNotifier extends DayRolloverNotifier {
  _FixedDayRolloverNotifier(DateTime initial) : super(clock: () => initial);
}

class _FakeQuranDhikrRepository implements QuranDhikrReportRepository {
  final DateTime today;

  _FakeQuranDhikrRepository({required this.today});

  @override
  Future<QuranProgressSummary> getQuranSummary({
    required ReportPeriod period,
    DateTime? referenceDate,
  }) async {
    return QuranProgressSummary(
      pagesRead: 120,
      pageTarget: 200,
      pagesToday: 5,
      currentStreak: 8,
      juzCompleted: 2,
      juzTotal: 30,
      recentDays: [
        RecentReadingDay.fromToday(
          date: DateTime(2025, 5, 5), // Mon (past, met)
          pages: 5,
          goalMet: true,
          today: today,
        ),
        RecentReadingDay.fromToday(
          date: DateTime(2025, 5, 6), // Tue (past, met)
          pages: 3,
          goalMet: true,
          today: today,
        ),
        RecentReadingDay.fromToday(
          date: DateTime(2025, 5, 7), // Wed (past, missed 0 pgs)
          pages: 0,
          goalMet: false,
          today: today,
        ),
        RecentReadingDay.fromToday(
          date: DateTime(2025, 5, 8), // Thu (past, met)
          pages: 4,
          goalMet: true,
          today: today,
        ),
        RecentReadingDay.fromToday(
          date: DateTime(2025, 5, 9), // Fri (past, met)
          pages: 5,
          goalMet: true,
          today: today,
        ),
        RecentReadingDay.fromToday(
          date: DateTime(2025, 5, 10), // Sat (Today, not yet read)
          pages: 0,
          goalMet: false,
          today: today,
        ),
        RecentReadingDay.fromToday(
          date: DateTime(2025, 5, 11), // Sun (Future)
          pages: 0,
          goalMet: false,
          today: today,
        ),
      ],
    );
  }

  @override
  Future<DhikrProgressSummary> getDhikrSummary({
    required ReportPeriod period,
    DateTime? referenceDate,
  }) async {
    return DhikrProgressSummary(
      countInPeriod: 720,
      countTarget: 1000,
      todayCount: 200,
      currentStreak: 12,
      totalCount: 5320,
      last7Days: [
        DailyDhikrCount(date: DateTime(2025, 5, 4), count: 250),
        DailyDhikrCount(date: DateTime(2025, 5, 5), count: 320),
        DailyDhikrCount(date: DateTime(2025, 5, 6), count: 180),
        DailyDhikrCount(date: DateTime(2025, 5, 7), count: 280),
        DailyDhikrCount(date: DateTime(2025, 5, 8), count: 300),
        DailyDhikrCount(date: DateTime(2025, 5, 9), count: 150),
        DailyDhikrCount(date: DateTime(2025, 5, 10), count: 220),
      ],
    );
  }
}

void main() {
  final fixedToday = DateTime(2025, 5, 10);

  Widget createWidgetUnderTest({
    _FakeQuranDhikrRepository? repo,
    double width = 390,
    double height = 844,
    double textScale = 1.0,
  }) {
    final effectiveRepo = repo ?? _FakeQuranDhikrRepository(today: fixedToday);

    return ProviderScope(
      overrides: [
        homeStateProvider.overrideWith((ref) => _FakeHomeNotifier()),
        dayRolloverProvider.overrideWith((ref) => _FixedDayRolloverNotifier(fixedToday)),
        reportsClockProvider.overrideWithValue(() => fixedToday),
        reportsEnableListenersProvider.overrideWithValue(false),
        quranDhikrReportRepositoryProvider.overrideWithValue(effectiveRepo),
      ],
      child: MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, height),
            textScaler: TextScaler.linear(textScale),
          ),
          child: const QuranDhikrScreen(),
        ),
      ),
    );
  }

  group('QuranDhikrScreen Presentation Widget Tests', () {
    testWidgets('renders Quran dashboard by default with ring, stats, and chips', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Header and Mode Toggle
      expect(find.text('Quran & Dhikr'), findsWidgets);
      expect(find.byType(QuranDhikrModeToggle), findsOneWidget);
      expect(find.text('Quran'), findsWidgets);
      expect(find.text('Dhikr'), findsWidgets);

      // Quran Progress card
      expect(find.byType(QuranProgressCard), findsOneWidget);
      expect(find.text('Quran Progress'), findsOneWidget);
      expect(find.text('60%'), findsOneWidget);
      expect(find.text('120 / 200'), findsOneWidget);
      expect(find.text('Pages Today'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('Current Streak'), findsOneWidget);
      expect(find.text('8 Days'), findsOneWidget);
      expect(find.text('Juz Completed'), findsOneWidget);
      expect(find.text('2 / 30'), findsOneWidget);

      // Recent Reading strip
      expect(find.byType(RecentReadingStrip), findsOneWidget);
      expect(find.text('Recent Reading'), findsOneWidget);
      expect(find.text('View All'), findsOneWidget);
      expect(find.byType(RecentReadingDayChip), findsNWidgets(7));

      // Motivational banner at bottom
      expect(find.byType(ProgressQuoteBanner), findsOneWidget);
      expect(
        find.text('"The more you remember Allah, the more peace you will find."'),
        findsOneWidget,
      );
    });

    testWidgets('mode toggle switches dashboard from Quran to Dhikr', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Initially in Quran mode
      expect(find.byType(QuranProgressCard), findsOneWidget);
      expect(find.byType(DhikrProgressCard), findsNothing);

      // Tap Dhikr segment in toggle
      await tester.tap(find.text('Dhikr').first);
      await tester.pumpAndSettle();

      // Now in Dhikr mode!
      expect(find.byType(QuranProgressCard), findsNothing);
      expect(find.byType(DhikrProgressCard), findsOneWidget);
      expect(find.text('Dhikr Progress'), findsOneWidget);
      expect(find.text('72%'), findsOneWidget);
      expect(find.text('720 / 1,000'), findsOneWidget);
      expect(find.text("Today's Count"), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(QuranDhikrStatItem),
          matching: find.text('200'),
        ),
        findsOneWidget,
      );
      expect(find.text('12 Days'), findsOneWidget);
      expect(find.text('Total Count'), findsOneWidget);
      expect(find.text('5,320'), findsOneWidget);

      // Dhikr daily count 7-day chart
      expect(find.byType(DhikrDailyCountChart), findsOneWidget);
      expect(find.text('Daily Count (Last 7 Days)'), findsOneWidget);
      expect(find.text('320'), findsOneWidget);
    });

    testWidgets('RecentReadingDayChip never shows red for today or future days', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Past day with 0 pages (Wednesday, index 2) has red background (0xFFFEEBEE)
      final wednesdayFinder = find.ancestor(
        of: find.text('Wed'),
        matching: find.byType(Container),
      ).first;
      final wednesdayContainer = tester.widget<Container>(wednesdayFinder);
      final wednesdayDeco = wednesdayContainer.decoration as BoxDecoration;
      expect(wednesdayDeco.color, AppColors.errorBg);

      // Today (Saturday, index 5) with 0 pages has neutral background (0xFFF5F7F5), NEVER red!
      final saturdayFinder = find.ancestor(
        of: find.text('Sat'),
        matching: find.byType(Container),
      ).first;
      final saturdayContainer = tester.widget<Container>(saturdayFinder);
      final saturdayDeco = saturdayContainer.decoration as BoxDecoration;
      expect(saturdayDeco.color, const Color(0xFFF5F7F5));

      // Future day (Sunday, index 6) has neutral background (0xFFF5F7F5), NEVER red!
      final sundayFinder = find.ancestor(
        of: find.text('Sun'),
        matching: find.byType(Container),
      ).first;
      final sundayContainer = tester.widget<Container>(sundayFinder);
      final sundayDeco = sundayContainer.decoration as BoxDecoration;
      expect(sundayDeco.color, const Color(0xFFF5F7F5));
    });

    testWidgets('responsive layout on narrow screen (320dp) with large text scale (1.3x) does not overflow', (tester) async {
      await tester.pumpWidget(
        createWidgetUnderTest(
          width: 320,
          height: 700,
          textScale: 1.3,
        ),
      );
      await tester.pumpAndSettle();

      // Verification: No overflow exception thrown!
      expect(tester.takeException(), isNull);
      expect(find.byType(QuranProgressCard), findsOneWidget);

      // Switch to Dhikr on narrow screen
      await tester.tap(find.text('Dhikr').first);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(DhikrProgressCard), findsOneWidget);
    });

    testWidgets('ProgressTabBar navigation uses central ProgressTabNavigation', (tester) async {
      // Setup GoRouter with test routes
      String? navigatedRoute;

      final testRouter = GoRouter(
        initialLocation: RouteNames.quranDhikrPath,
        routes: [
          GoRoute(
            path: RouteNames.quranDhikrPath,
            builder: (context, state) => const QuranDhikrScreen(),
          ),
          GoRoute(
            path: RouteNames.reportsPath,
            builder: (context, state) {
              navigatedRoute = RouteNames.reportsPath;
              return const Scaffold(body: Text('Reports Target Screen'));
            },
          ),
        ],
      );

      final fakeRepo = _FakeQuranDhikrRepository(today: fixedToday);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            homeStateProvider.overrideWith((ref) => _FakeHomeNotifier()),
            dayRolloverProvider.overrideWith((ref) => _FixedDayRolloverNotifier(fixedToday)),
            reportsClockProvider.overrideWithValue(() => fixedToday),
            quranDhikrReportRepositoryProvider.overrideWithValue(fakeRepo),
          ],
          child: MaterialApp.router(
            routerConfig: testRouter,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap "Reports" tab in ProgressTabBar
      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();

      // Route replacement navigated to ReportsPath without crashing
      expect(navigatedRoute, RouteNames.reportsPath);
      expect(find.text('Reports Target Screen'), findsOneWidget);
    });
  });
}
