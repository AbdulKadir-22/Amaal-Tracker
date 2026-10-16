import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:amaal_tracker/core/widgets/progress_quote_banner.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/report_detail_provider.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/report_period_provider.dart';
import 'package:amaal_tracker/features/reports/presentation/screens/report_detail_screen.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/completion_trend_chart.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/detail/report_detail_header.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/detail/report_detail_history_section.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/detail/report_detail_period_summary_card.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/detail/report_detail_progress_chart.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/detail/report_detail_stats_section.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/report_empty_state.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/report_loading_state.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/reports_date_navigator.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/reports_period_selector.dart';

class _FakeHomeNotifier extends StateNotifier<HomeState>
    implements HomeNotifier {
  _FakeHomeNotifier()
      : super(const HomeState(hijriDate: '', gregorianDate: ''));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeReportPeriodNotifier extends StateNotifier<ReportPeriodState>
    implements ReportPeriodNotifier {
  final DateTime _today;

  _FakeReportPeriodNotifier(super.initialState, {required DateTime today})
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

class _FakeReportDetailNotifier extends StateNotifier<ReportDetailState>
    implements ReportDetailNotifier {
  int retryCalls = 0;
  int loadCalls = 0;

  _FakeReportDetailNotifier(super.initialState, {required this.type});

  @override
  final IbadahType type;

  @override
  Future<void> retry() async {
    retryCalls++;
  }

  @override
  Future<void> loadForRange(ReportDateRange range) async {
    loadCalls++;
  }

  void updateState(ReportDetailState newState) {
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
  final fixedDailyRange = ReportDateRange.forPeriod(
    ReportPeriod.daily,
    fixedToday,
  );
  final fixedWeeklyRange = ReportDateRange.forPeriod(
    ReportPeriod.weekly,
    fixedToday,
  );

  List<IbadahDailyPoint> createSampleSeries(int count, {int completed = 4, int target = 5}) {
    return List.generate(count, (index) {
      final date = fixedToday.subtract(Duration(days: count - 1 - index));
      return IbadahDailyPoint(
        date: date,
        completed: completed,
        target: target,
        percent: target > 0 ? (completed / target * 100.0) : 0.0,
      );
    });
  }

  Widget createWidgetUnderTest({
    required IbadahType type,
    required _FakeReportDetailNotifier detailNotifier,
    required _FakeReportPeriodNotifier periodNotifier,
    Size surfaceSize = const Size(390, 844),
    double textScaleFactor = 1.0,
  }) {
    return ProviderScope(
      overrides: [
        homeStateProvider.overrideWith((ref) => _FakeHomeNotifier()),
        reportPeriodProvider.overrideWith((ref) => periodNotifier),
        reportDetailProvider(type).overrideWith((ref) => detailNotifier),
      ],
      child: MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: surfaceSize,
            textScaler: TextScaler.linear(textScaleFactor),
          ),
          child: ReportDetailScreen(type: type),
        ),
      ),
    );
  }

  group('ReportDetailScreen Presentation Tests', () {
    testWidgets('renders correctly for Salah with hero ring, 4 stat tiles, chips, and history', (tester) async {
      final series = createSampleSeries(7, completed: 4, target: 5);
      final detailNotifier = _FakeReportDetailNotifier(
        ReportDetailState(
          type: IbadahType.salah,
          range: fixedDailyRange,
          status: ReportDetailStatus.data,
          progress: const IbadahProgress(
            type: IbadahType.salah,
            completed: 4,
            target: 5,
            unit: IbadahUnit.prayers,
          ),
          series: series,
        ),
        type: IbadahType.salah,
      );

      final periodNotifier = _FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.daily,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          type: IbadahType.salah,
          detailNotifier: detailNotifier,
          periodNotifier: periodNotifier,
        ),
      );
      await tester.pumpAndSettle();

      // 1. Header
      expect(find.byType(ReportDetailHeader), findsOneWidget);
      expect(find.text('Salah Reports'), findsOneWidget);
      expect(find.text('Reports • 2 May 2025'), findsOneWidget);

      // 2. Period selector & Date navigator
      expect(find.byType(ReportsPeriodSelector), findsOneWidget);
      expect(find.byType(ReportsDateNavigator), findsOneWidget);

      // 3. Summary card
      expect(find.byType(ReportDetailPeriodSummaryCard), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ReportDetailPeriodSummaryCard),
          matching: find.text('80%'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(ReportDetailPeriodSummaryCard),
          matching: find.text('4 / 5'),
        ),
        findsOneWidget,
      );
      expect(find.text('prayers'), findsOneWidget);

      // 4. Stats section (Salah tiles)
      expect(find.byType(ReportDetailStatsSection), findsOneWidget);
      expect(find.text('Prayers Completed'), findsOneWidget);
      expect(find.text('Missed'), findsOneWidget);
      expect(find.text('Perfect Days'), findsOneWidget);
      expect(find.text('Best Day'), findsOneWidget);

      // 5. Daily Progress visualization (Salah chips: Fajr, Dhuhr, Asr, Maghrib, Isha)
      expect(find.byType(ReportDetailProgressChart), findsOneWidget);
      expect(find.text('Fajr'), findsOneWidget);
      expect(find.text('Dhuhr'), findsOneWidget);
      expect(find.text('Asr'), findsOneWidget);
      expect(find.text('Maghrib'), findsOneWidget);
      expect(find.text('Isha'), findsOneWidget);

      // 6. History section
      expect(find.byType(ReportDetailHistorySection), findsOneWidget);
      expect(find.text('Activity History'), findsOneWidget);

      // 7. Motivational banner
      expect(find.byType(ProgressQuoteBanner), findsOneWidget);
    });

    testWidgets('renders Quran report with pages unit and specific stat tiles', (tester) async {
      final series = createSampleSeries(7, completed: 12, target: 20);
      final detailNotifier = _FakeReportDetailNotifier(
        ReportDetailState(
          type: IbadahType.quran,
          range: fixedDailyRange,
          status: ReportDetailStatus.data,
          progress: const IbadahProgress(
            type: IbadahType.quran,
            completed: 12,
            target: 20,
            unit: IbadahUnit.pages,
          ),
          series: series,
        ),
        type: IbadahType.quran,
      );

      final periodNotifier = _FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.daily,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          type: IbadahType.quran,
          detailNotifier: detailNotifier,
          periodNotifier: periodNotifier,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Quran Reports'), findsOneWidget);
      expect(find.text('Pages Read'), findsOneWidget);
      expect(find.text('Days Goal Met'), findsOneWidget);
      expect(find.text('Daily Average'), findsOneWidget);
      expect(find.text('Best Day'), findsOneWidget);
      expect(find.text('12 / 20'), findsOneWidget);
      expect(find.text('pages'), findsOneWidget);
    });

    testWidgets('renders Dhikr report with count unit and specific stat tiles', (tester) async {
      final series = createSampleSeries(7, completed: 320, target: 500);
      final detailNotifier = _FakeReportDetailNotifier(
        ReportDetailState(
          type: IbadahType.dhikr,
          range: fixedDailyRange,
          status: ReportDetailStatus.data,
          progress: const IbadahProgress(
            type: IbadahType.dhikr,
            completed: 320,
            target: 500,
            unit: IbadahUnit.count,
          ),
          series: series,
        ),
        type: IbadahType.dhikr,
      );

      final periodNotifier = _FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.daily,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          type: IbadahType.dhikr,
          detailNotifier: detailNotifier,
          periodNotifier: periodNotifier,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dhikr Reports'), findsOneWidget);
      expect(find.text('Total Count'), findsOneWidget);
      expect(find.text('320 / 500'), findsOneWidget);
      expect(find.text('count'), findsOneWidget);
    });

    testWidgets('renders Habits report with habitsCompleted and perfectDays tiles', (tester) async {
      final series = createSampleSeries(7, completed: 3, target: 4);
      final detailNotifier = _FakeReportDetailNotifier(
        ReportDetailState(
          type: IbadahType.habits,
          range: fixedDailyRange,
          status: ReportDetailStatus.data,
          progress: const IbadahProgress(
            type: IbadahType.habits,
            completed: 3,
            target: 4,
            unit: IbadahUnit.habits,
          ),
          series: series,
        ),
        type: IbadahType.habits,
      );

      final periodNotifier = _FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.daily,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          type: IbadahType.habits,
          detailNotifier: detailNotifier,
          periodNotifier: periodNotifier,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Habits Reports'), findsOneWidget);
      expect(find.text('Habits Completed'), findsOneWidget);
      expect(find.text('Perfect Days'), findsOneWidget);
      expect(find.text('Active Days'), findsOneWidget);
    });

    testWidgets('renders Duas without goal gracefully with noGoal banner and no 0% misleading ring', (tester) async {
      final detailNotifier = _FakeReportDetailNotifier(
        ReportDetailState(
          type: IbadahType.duas,
          range: fixedDailyRange,
          status: ReportDetailStatus.data,
          progress: const IbadahProgress(
            type: IbadahType.duas,
            completed: 3,
            target: 0,
            unit: IbadahUnit.duas,
          ),
          series: [
            IbadahDailyPoint(
              date: fixedToday,
              completed: 3,
              target: 0,
              percent: 0.0,
            ),
          ],
        ),
        type: IbadahType.duas,
      );

      final periodNotifier = _FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.daily,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          type: IbadahType.duas,
          detailNotifier: detailNotifier,
          periodNotifier: periodNotifier,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Duas Reports'), findsOneWidget);
      // Does not show a misleading "0%" ring in summary card
      expect(
        find.descendant(
          of: find.byType(ReportDetailPeriodSummaryCard),
          matching: find.text('0%'),
        ),
        findsNothing,
      );
      expect(find.text('No goal'), findsWidgets);
      expect(find.text('No target goal defined for this category'), findsOneWidget);
      expect(find.text('3'), findsWidgets);
    });

    testWidgets('over-achievement preserves raw numbers and clamps without crashing', (tester) async {
      final detailNotifier = _FakeReportDetailNotifier(
        ReportDetailState(
          type: IbadahType.dhikr,
          range: fixedDailyRange,
          status: ReportDetailStatus.data,
          progress: const IbadahProgress(
            type: IbadahType.dhikr,
            completed: 600,
            target: 500,
            unit: IbadahUnit.count,
          ),
          series: [
            IbadahDailyPoint(
              date: fixedToday,
              completed: 600,
              target: 500,
              percent: 120.0,
            ),
          ],
        ),
        type: IbadahType.dhikr,
      );

      final periodNotifier = _FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.daily,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          type: IbadahType.dhikr,
          detailNotifier: detailNotifier,
          periodNotifier: periodNotifier,
        ),
      );
      await tester.pumpAndSettle();

      // Displays clamped 100% in ring and raw 600 / 500 in ratio
      expect(
        find.descendant(
          of: find.byType(ReportDetailPeriodSummaryCard),
          matching: find.text('100%'),
        ),
        findsOneWidget,
      );
      expect(find.text('600 / 500'), findsOneWidget);
    });

    testWidgets('renders CompletionTrendChart for weekly period', (tester) async {
      final series = createSampleSeries(7, completed: 5, target: 5);
      final detailNotifier = _FakeReportDetailNotifier(
        ReportDetailState(
          type: IbadahType.salah,
          range: fixedWeeklyRange,
          status: ReportDetailStatus.data,
          progress: const IbadahProgress(
            type: IbadahType.salah,
            completed: 35,
            target: 35,
            unit: IbadahUnit.prayers,
          ),
          series: series,
        ),
        type: IbadahType.salah,
      );

      final periodNotifier = _FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.weekly,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          type: IbadahType.salah,
          detailNotifier: detailNotifier,
          periodNotifier: periodNotifier,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CompletionTrendChart), findsOneWidget);
      expect(find.text('Activity Trend'), findsOneWidget);
    });

    testWidgets('renders empty state when status is empty', (tester) async {
      final detailNotifier = _FakeReportDetailNotifier(
        ReportDetailState(
          type: IbadahType.duas,
          range: fixedDailyRange,
          status: ReportDetailStatus.empty,
        ),
        type: IbadahType.duas,
      );

      final periodNotifier = _FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.daily,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          type: IbadahType.duas,
          detailNotifier: detailNotifier,
          periodNotifier: periodNotifier,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ReportEmptyState), findsOneWidget);
    });

    testWidgets('renders loading state when status is loading', (tester) async {
      final detailNotifier = _FakeReportDetailNotifier(
        ReportDetailState.initial(IbadahType.salah),
        type: IbadahType.salah,
      );

      final periodNotifier = _FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.daily,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          type: IbadahType.salah,
          detailNotifier: detailNotifier,
          periodNotifier: periodNotifier,
        ),
      );
      await tester.pump();

      expect(find.byType(ReportLoadingState), findsOneWidget);
    });

    testWidgets('renders error card and triggers retry on button tap', (tester) async {
      final detailNotifier = _FakeReportDetailNotifier(
        ReportDetailState(
          type: IbadahType.salah,
          range: fixedDailyRange,
          status: ReportDetailStatus.error,
          error: Exception('Network failure'),
        ),
        type: IbadahType.salah,
      );

      final periodNotifier = _FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.daily,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          type: IbadahType.salah,
          detailNotifier: detailNotifier,
          periodNotifier: periodNotifier,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unable to load reports'), findsOneWidget);
      final retryButton = find.text('Retry');
      expect(retryButton, findsOneWidget);

      await tester.tap(retryButton);
      await tester.pump();

      expect(detailNotifier.retryCalls, equals(1));
    });

    testWidgets('no overflow at narrow width (320dp) with large text scale (1.3x)', (tester) async {
      final series = createSampleSeries(7, completed: 4, target: 5);
      final detailNotifier = _FakeReportDetailNotifier(
        ReportDetailState(
          type: IbadahType.salah,
          range: fixedDailyRange,
          status: ReportDetailStatus.data,
          progress: const IbadahProgress(
            type: IbadahType.salah,
            completed: 4,
            target: 5,
            unit: IbadahUnit.prayers,
          ),
          series: series,
        ),
        type: IbadahType.salah,
      );

      final periodNotifier = _FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.daily,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          type: IbadahType.salah,
          detailNotifier: detailNotifier,
          periodNotifier: periodNotifier,
          surfaceSize: const Size(320, 700),
          textScaleFactor: 1.3,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Salah Reports'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('history list shows Show More button when entries exceed 7 and expands', (tester) async {
      // 10 entries
      final series = createSampleSeries(10, completed: 5, target: 5);
      final detailNotifier = _FakeReportDetailNotifier(
        ReportDetailState(
          type: IbadahType.salah,
          range: fixedWeeklyRange,
          status: ReportDetailStatus.data,
          progress: const IbadahProgress(
            type: IbadahType.salah,
            completed: 50,
            target: 50,
            unit: IbadahUnit.prayers,
          ),
          series: series,
        ),
        type: IbadahType.salah,
      );

      final periodNotifier = _FakeReportPeriodNotifier(
        ReportPeriodState.fromPeriodAndAnchor(
          period: ReportPeriod.weekly,
          anchor: fixedToday,
          today: fixedToday,
        ),
        today: fixedToday,
      );

      await tester.pumpWidget(
        createWidgetUnderTest(
          type: IbadahType.salah,
          detailNotifier: detailNotifier,
          periodNotifier: periodNotifier,
        ),
      );
      await tester.pumpAndSettle();

      final showMoreFinder = find.text('Show More');
      await tester.scrollUntilVisible(
        showMoreFinder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(showMoreFinder, findsOneWidget);

      await tester.tap(showMoreFinder);
      await tester.pumpAndSettle();

      expect(find.text('Show Less'), findsOneWidget);
    });
  });
}
