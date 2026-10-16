import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amaal_tracker/core/widgets/progress_tab_bar.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/report_detail_provider.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/report_period_provider.dart';
import 'package:amaal_tracker/features/reports/presentation/screens/prayer_report_screen.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/detail/report_detail_history_section.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/detail/report_detail_period_summary_card.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/detail/report_detail_progress_chart.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/detail/report_detail_stats_section.dart';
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
  void goToPrevious() {}

  @override
  void goToNext() {}

  @override
  void goToToday() {}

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

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final today = DateTime(2025, 5, 2);
  final dailyRange = ReportDateRange.forPeriod(ReportPeriod.daily, today);

  const testProgress = IbadahProgress(
    type: IbadahType.salah,
    completed: 4,
    target: 5,
    unit: IbadahUnit.prayers,
  );

  Widget createWidget({
    ReportDetailState? detailState,
    _FakeReportDetailNotifier? detailNotifier,
  }) {
    final effectiveDetailState = detailState ??
        ReportDetailState(
          type: IbadahType.salah,
          range: dailyRange,
          status: ReportDetailStatus.data,
          progress: testProgress,
          series: [
            IbadahDailyPoint(
              date: today,
              completed: 4,
              target: 5,
              percent: 80.0,
            ),
          ],
        );

    final effectiveNotifier = detailNotifier ??
        _FakeReportDetailNotifier(
          effectiveDetailState,
          type: IbadahType.salah,
        );

    return ProviderScope(
      overrides: [
        homeStateProvider.overrideWith((ref) => _FakeHomeNotifier()),
        reportPeriodProvider.overrideWith(
          (ref) => _FakeReportPeriodNotifier(
            ReportPeriodState.fromPeriodAndAnchor(
              period: ReportPeriod.daily,
              anchor: today,
              today: today,
            ),
            today: today,
          ),
        ),
        reportDetailProvider(IbadahType.salah).overrideWith(
          (ref) => effectiveNotifier,
        ),
      ],
      child: const MaterialApp(
        home: PrayerReportScreen(),
      ),
    );
  }

  group('PrayerReportScreen (Milestone 5)', () {
    testWidgets('renders header, tab bar with Prayer selected, and all detail sections',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      // Header
      expect(find.text('Prayer'), findsWidgets);
      expect(
        find.text('Track your prayer consistency and spiritual dedication.'),
        findsOneWidget,
      );

      // ProgressTabBar with Prayer selected
      final tabBarFinder = find.byType(ProgressTabBar);
      expect(tabBarFinder, findsOneWidget);
      final tabBar = tester.widget<ProgressTabBar>(tabBarFinder);
      expect(tabBar.selectedTab, ProgressTab.prayer);

      // Period selector & date navigator
      expect(find.byType(ReportsPeriodSelector), findsOneWidget);
      expect(find.byType(ReportsDateNavigator), findsOneWidget);

      // Detail components
      expect(find.byType(ReportDetailPeriodSummaryCard), findsOneWidget);
      expect(find.byType(ReportDetailStatsSection), findsOneWidget);
      expect(find.byType(ReportDetailProgressChart), findsOneWidget);
      expect(find.byType(ReportDetailHistorySection), findsOneWidget);

      // Full Salah History link
      expect(find.text('Full Salah Log & History'), findsOneWidget);
      expect(find.text('Review all logged prayers and qadha'), findsOneWidget);
    });

    testWidgets('renders loading state when status is loading and progress is null',
        (tester) async {
      final loadingState = ReportDetailState(
        type: IbadahType.salah,
        range: dailyRange,
        status: ReportDetailStatus.loading,
      );

      await tester.pumpWidget(createWidget(detailState: loadingState));
      await tester.pump();

      expect(find.byType(ReportDetailPeriodSummaryCard), findsNothing);
    });

    testWidgets('renders error state and retries on button press',
        (tester) async {
      final errorState = ReportDetailState(
        type: IbadahType.salah,
        range: dailyRange,
        status: ReportDetailStatus.error,
        error: 'Failed to load',
      );
      final notifier = _FakeReportDetailNotifier(
        errorState,
        type: IbadahType.salah,
      );

      await tester.pumpWidget(createWidget(
        detailState: errorState,
        detailNotifier: notifier,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Unable to load reports'), findsOneWidget);
      final retryBtn = find.widgetWithText(ElevatedButton, 'Retry');
      expect(retryBtn, findsOneWidget);

      await tester.tap(retryBtn);
      await tester.pump();

      expect(notifier.retryCalls, 1);
    });
  });
}
