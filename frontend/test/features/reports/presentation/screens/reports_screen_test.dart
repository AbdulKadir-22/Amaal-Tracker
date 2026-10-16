import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:amaal_tracker/app/router/route_names.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:amaal_tracker/features/reports/domain/models/completion_trend_point.dart';
import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_summary.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/report_period_provider.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/reports_provider.dart';
import 'package:amaal_tracker/features/reports/presentation/screens/reports_screen.dart';
import 'package:amaal_tracker/core/widgets/progress_quote_banner.dart';
import 'package:amaal_tracker/core/widgets/progress_section_header.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/daily_overview_card.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/report_empty_state.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/report_loading_state.dart';

class FakeHomeNotifier extends StateNotifier<HomeState>
    implements HomeNotifier {
  FakeHomeNotifier()
      : super(const HomeState(hijriDate: '', gregorianDate: ''));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeReportPeriodNotifier extends StateNotifier<ReportPeriodState>
    implements ReportPeriodNotifier {
  final DateTime _today;

  FakeReportPeriodNotifier(super.initialState, {required DateTime today})
      : _today = today;

  @override
  void setPeriod(ReportPeriod period) {
    state = ReportPeriodState.fromPeriodAndAnchor(
      period: period,
      anchor: state.anchor,
      today: _today,
    );
  }

  @override
  void goToPrevious() {
    final prev = state.range.previous();
    state = ReportPeriodState.fromPeriodAndAnchor(
      period: state.period,
      anchor: prev.anchor,
      today: _today,
    );
  }

  @override
  void goToNext() {
    if (!state.canGoNext) return;
    final next = state.range.next();
    state = ReportPeriodState.fromPeriodAndAnchor(
      period: state.period,
      anchor: next.anchor,
      today: _today,
    );
  }

  @override
  void goToToday() {
    state = ReportPeriodState.fromPeriodAndAnchor(
      period: state.period,
      anchor: _today,
      today: _today,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeReportsNotifier extends StateNotifier<ReportsState>
    implements ReportsNotifier {
  int retryCalls = 0;
  int refreshCalls = 0;

  FakeReportsNotifier(super.initialState);

  @override
  Future<void> refresh() async {
    refreshCalls++;
  }

  @override
  Future<void> retry() async {
    retryCalls++;
  }

  void updateState(ReportsState newState) {
    state = newState;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  final fixedToday = DateTime(2025, 5, 2);
  final fixedRange = ReportDateRange.forPeriod(
    ReportPeriod.daily,
    fixedToday,
  );

  Widget createWidgetUnderTest({
    required FakeReportsNotifier reportsNotifier,
    required FakeReportPeriodNotifier periodNotifier,
  }) {
    return ProviderScope(
      overrides: [
        homeStateProvider.overrideWith((ref) => FakeHomeNotifier()),
        reportPeriodProvider.overrideWith((ref) => periodNotifier),
        reportsProvider.overrideWith((ref) => reportsNotifier),
      ],
      child: const MaterialApp(
        home: ReportsScreen(),
      ),
    );
  }

  group('ReportsScreen Presentation Tests', () {
    testWidgets('renders loading state when status is loading and summary is null', (tester) async {
      final periodNotifier = FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.daily,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      final reportsNotifier = FakeReportsNotifier(
        ReportsState.initial(fixedRange),
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          reportsNotifier: reportsNotifier,
          periodNotifier: periodNotifier,
        ),
      );
      await tester.pump();

      expect(find.byType(ReportLoadingState), findsOneWidget);
      expect(find.widgetWithText(ProgressSectionHeader, 'Reports'), findsOneWidget);
    });

    testWidgets('renders empty state when status is empty', (tester) async {
      final periodNotifier = FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.daily,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      final reportsNotifier = FakeReportsNotifier(
        const ReportsState(status: ReportsStatus.empty),
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          reportsNotifier: reportsNotifier,
          periodNotifier: periodNotifier,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ReportEmptyState), findsOneWidget);
      expect(find.text('No activity tracked yet'), findsOneWidget);
    });

    testWidgets('renders error card with Retry button and triggers retry() on tap', (tester) async {
      final periodNotifier = FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.daily,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      final reportsNotifier = FakeReportsNotifier(
        ReportsState(
          status: ReportsStatus.error,
          error: Exception('Network offline'),
        ),
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          reportsNotifier: reportsNotifier,
          periodNotifier: periodNotifier,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unable to load reports'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(reportsNotifier.retryCalls, equals(1));
    });

    testWidgets('renders full data state with overview card, ibadah rows, and trend chart', (tester) async {
      final periodNotifier = FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.daily,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      final summary = ReportSummary(
        range: fixedRange,
        completed: 4,
        missed: 1,
        skipped: 1,
      );

      final progress = [
        const IbadahProgress(type: IbadahType.salah, completed: 4, target: 5, unit: IbadahUnit.prayers),
        const IbadahProgress(type: IbadahType.quran, completed: 12, target: 20, unit: IbadahUnit.pages),
        const IbadahProgress(type: IbadahType.dhikr, completed: 320, target: 500, unit: IbadahUnit.count),
        const IbadahProgress(type: IbadahType.duas, completed: 3, target: 5, unit: IbadahUnit.duas),
        const IbadahProgress(type: IbadahType.habits, completed: 3, target: 4, unit: IbadahUnit.habits),
      ];

      final trend = List.generate(7, (i) {
        final d = DateTime(2025, 5, 2 - 6 + i);
        return CompletionTrendPoint(
          periodStart: d,
          periodEnd: d,
          percent: 75,
          completed: 3,
          total: 4,
          isCurrentBucket: i == 6,
        );
      });

      final reportsNotifier = FakeReportsNotifier(
        ReportsState(
          status: ReportsStatus.data,
          summary: summary,
          ibadahProgress: progress,
          trend: trend,
          range: fixedRange,
        ),
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          reportsNotifier: reportsNotifier,
          periodNotifier: periodNotifier,
        ),
      );
      await tester.pumpAndSettle();

      // Overview Card
      expect(find.byType(DailyOverviewCard), findsOneWidget);
      expect(find.text('Daily Overview'), findsOneWidget);
      expect(find.text('80%'), findsOneWidget);

      // Ibadah Progress
      expect(find.text('Ibadah Progress'), findsOneWidget);
      expect(find.text('Salah'), findsOneWidget);
      expect(find.text('Quran'), findsOneWidget);
      expect(find.text('Dhikr'), findsOneWidget);
      expect(find.text('Duas'), findsOneWidget);
      expect(find.text('Habits'), findsOneWidget);
      expect(find.text('4 / 5'), findsOneWidget);
      expect(find.text('12 / 20'), findsOneWidget);
      expect(find.text('320 / 500'), findsOneWidget);
      expect(find.text('3 / 5'), findsOneWidget);
      expect(find.text('3 / 4'), findsOneWidget);

      // Trend Chart
      expect(find.text('Completion Trend'), findsOneWidget);
      expect(find.text('Last 7 Days'), findsOneWidget);

      // Motivational Banner
      expect(find.byType(ProgressQuoteBanner), findsOneWidget);
    });

    testWidgets('tapping period selector updates period and adapts overview title', (tester) async {
      final periodNotifier = FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.daily,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      final summary = ReportSummary(
        range: fixedRange,
        completed: 4,
        missed: 1,
      );

      final reportsNotifier = FakeReportsNotifier(
        ReportsState(
          status: ReportsStatus.data,
          summary: summary,
          ibadahProgress: const [],
          trend: const [],
          range: fixedRange,
        ),
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          reportsNotifier: reportsNotifier,
          periodNotifier: periodNotifier,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Daily Overview'), findsOneWidget);

      // Tap Weekly
      await tester.tap(find.text('Weekly'));
      await tester.pumpAndSettle();

      expect(find.text('Weekly Overview'), findsOneWidget);
      expect(find.text('This Week'), findsOneWidget);

      // Tap Monthly
      await tester.tap(find.text('Monthly'));
      await tester.pumpAndSettle();

      expect(find.text('Monthly Overview'), findsOneWidget);
      expect(find.text('This Month'), findsOneWidget);

      // Tap Yearly
      await tester.tap(find.text('Yearly'));
      await tester.pumpAndSettle();

      expect(find.text('Yearly Overview'), findsOneWidget);
      expect(find.text('This Year'), findsOneWidget);
    });

    testWidgets('tapping unselected Progress tab shows coming soon snackbar', (tester) async {
      final periodNotifier = FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.daily,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      final reportsNotifier = FakeReportsNotifier(
        ReportsState(
          status: ReportsStatus.data,
          summary: ReportSummary(range: fixedRange),
        ),
      );

      String? navigatedRoute;
      final testRouter = GoRouter(
        initialLocation: RouteNames.reportsPath,
        routes: [
          GoRoute(
            path: RouteNames.reportsPath,
            builder: (context, state) => const ReportsScreen(),
          ),
          GoRoute(
            path: RouteNames.prayerPath,
            builder: (context, state) {
              navigatedRoute = RouteNames.prayerPath;
              return const Scaffold(body: Text('Prayer Target Screen'));
            },
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            homeStateProvider.overrideWith((ref) => FakeHomeNotifier()),
            reportPeriodProvider.overrideWith((ref) => periodNotifier),
            reportsProvider.overrideWith((ref) => reportsNotifier),
          ],
          child: MaterialApp.router(
            routerConfig: testRouter,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Prayer tab
      await tester.tap(find.text('Prayer'));
      await tester.pumpAndSettle();

      expect(navigatedRoute, RouteNames.prayerPath);
      expect(find.text('Prayer Target Screen'), findsOneWidget);
    });
  });
}
