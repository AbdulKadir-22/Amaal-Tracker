import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amaal_tracker/core/widgets/progress_tab_bar.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:amaal_tracker/features/reports/domain/models/day_status.dart';
import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';
import 'package:amaal_tracker/features/reports/domain/models/overall_progress_summary.dart';
import 'package:amaal_tracker/features/reports/domain/models/overall_streak_result.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_date_range.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_summary.dart';
import 'package:amaal_tracker/features/reports/domain/models/total_ibadah_stats.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/overview_provider.dart';
import 'package:amaal_tracker/features/reports/presentation/screens/overview_screen.dart';

class _FakeHomeNotifier extends StateNotifier<HomeState> implements HomeNotifier {
  _FakeHomeNotifier()
      : super(const HomeState(hijriDate: '', gregorianDate: ''));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestOverviewNotifier extends StateNotifier<OverviewState>
    implements OverviewNotifier {
  _TestOverviewNotifier(super.initialState);

  @override
  Future<void> load() async {}

  @override
  Future<void> refresh() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final today = DateTime(2025, 5, 2); // Friday
  final todayRange = ReportDateRange.forPeriod(ReportPeriod.daily, today);

  final testSummary = OverallProgressSummary(
    streak: const OverallStreakResult(
      currentStreak: 12,
      longestStreak: 28,
    ),
    totals: const TotalIbadahStats(
      totalCompleted: 320,
      totalPrayers: 150,
      totalQuranPages: 70,
      totalDhikrCount: 60,
      totalHabits: 40,
    ),
    todaySummary: ReportSummary(
      range: todayRange,
      completed: 4,
      missed: 1,
      skipped: 0,
      pending: 1, // total = 6, completionPercent = (4/6) * 100 = 66.67% -> 67%
    ),
    thisWeekDays: [
      DayStatus(
        date: DateTime(2025, 4, 28), // Mon
        state: DayCompletionState.complete,
        completed: 5,
        total: 5,
      ),
      DayStatus(
        date: DateTime(2025, 4, 29), // Tue
        state: DayCompletionState.complete,
        completed: 5,
        total: 5,
      ),
      DayStatus(
        date: DateTime(2025, 4, 30), // Wed
        state: DayCompletionState.complete,
        completed: 5,
        total: 5,
      ),
      DayStatus(
        date: DateTime(2025, 5, 1), // Thu
        state: DayCompletionState.complete,
        completed: 5,
        total: 5,
      ),
      DayStatus(
        date: DateTime(2025, 5, 2), // Fri (today)
        state: DayCompletionState.complete,
        completed: 4,
        total: 6,
        isToday: true,
      ),
      DayStatus(
        date: DateTime(2025, 5, 3), // Sat
        state: DayCompletionState.partial,
        completed: 2,
        total: 5,
        completionPercent: 50.0,
      ),
      DayStatus(
        date: DateTime(2025, 5, 4), // Sun
        state: DayCompletionState.empty,
        completed: 0,
        total: 0,
      ),
    ],
    completedDaysThisWeek: 5,
    thisWeekIbadahProgress: const [
      IbadahProgress(
        type: IbadahType.salah,
        completed: 17,
        target: 20,
        unit: IbadahUnit.prayers,
      ), // 85%
      IbadahProgress(
        type: IbadahType.quran,
        completed: 12,
        target: 20,
        unit: IbadahUnit.pages,
      ), // 60%
      IbadahProgress(
        type: IbadahType.dhikr,
        completed: 360,
        target: 500,
        unit: IbadahUnit.count,
      ), // 72%
      IbadahProgress(
        type: IbadahType.habits,
        completed: 14,
        target: 20,
        unit: IbadahUnit.habits,
      ), // 70%
      IbadahProgress(
        type: IbadahType.duas,
        completed: 5,
        target: 5,
        unit: IbadahUnit.count,
      ), // Should NOT appear in Overview
    ],
  );

  Widget createWidget({
    OverviewState? initialState,
    double textScale = 1.0,
    double width = 390,
  }) {
    final state = initialState ??
        OverviewState(
          isLoading: false,
          summary: testSummary,
        );

    return ProviderScope(
      overrides: [
        homeStateProvider.overrideWith((ref) => _FakeHomeNotifier()),
        overviewProvider.overrideWith((ref) => _TestOverviewNotifier(state)),
      ],
      child: MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 844),
            textScaler: TextScaler.linear(textScale),
          ),
          child: const OverviewScreen(),
        ),
      ),
    );
  }

  group('OverviewScreen', () {
    testWidgets('renders all 3 cards, banner, and shared tab bar cleanly', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      expect(find.text('Progress'), findsWidgets);
      expect(find.text('Your journey, one step at a time.'), findsOneWidget);
      expect(find.byType(ProgressTabBar), findsOneWidget);

      // 1. Overall Progress Card
      expect(find.text('Overall Progress'), findsOneWidget);
      expect(find.text('67%'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('4 / 6'), findsOneWidget);
      expect(find.text("Today's Ibadah"), findsOneWidget);
      expect(find.text('12 Days'), findsOneWidget);
      expect(find.text('Current Streak'), findsOneWidget);
      expect(find.text('320'), findsOneWidget);
      expect(find.text('Total Ibadah'), findsOneWidget);

      // 2. This Week Card
      expect(find.text('This Week'), findsOneWidget);
      expect(find.text('5 of 7 days completed'), findsOneWidget);
      expect(find.text('Mon'), findsOneWidget);
      expect(find.text('Fri'), findsOneWidget);
      expect(find.text('Sun'), findsOneWidget);

      // 3. Ibadah Progress Card
      expect(find.text('Ibadah Progress'), findsOneWidget);
      expect(find.text('Salah'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);
      expect(find.text('Quran'), findsOneWidget);
      expect(find.text('60%'), findsOneWidget);
      expect(find.text('Dhikr'), findsOneWidget);
      expect(find.text('72%'), findsOneWidget);
      expect(find.text('Habits'), findsOneWidget);
      expect(find.text('70%'), findsOneWidget);

      // Ensure Duas is NOT in Overview
      expect(find.text('Dua'), findsNothing);
      expect(find.text('Duas'), findsNothing);

      // 4. Quote Banner
      expect(find.text('"Small steps lead to lasting change."'), findsOneWidget);
    });

    testWidgets('renders without overflow at narrow width (320dp) and text scale 1.3', (tester) async {
      await tester.pumpWidget(createWidget(width: 320, textScale: 1.3));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Overall Progress'), findsOneWidget);
    });

    testWidgets('handles brand new user with empty history without NaN or crashes', (tester) async {
      final emptySummary = OverallProgressSummary(
        streak: const OverallStreakResult(currentStreak: 0, longestStreak: 0),
        totals: const TotalIbadahStats(
          totalCompleted: 0,
          totalPrayers: 0,
          totalQuranPages: 0,
          totalDhikrCount: 0,
          totalHabits: 0,
        ),
        todaySummary: ReportSummary(
          range: todayRange,
          completed: 0,
          missed: 0,
          skipped: 0,
          pending: 0,
        ),
        thisWeekDays: List.generate(
          7,
          (i) => DayStatus(
            date: today.add(Duration(days: i)),
            state: DayCompletionState.empty,
          ),
        ),
        completedDaysThisWeek: 0,
        thisWeekIbadahProgress: const [],
      );

      await tester.pumpWidget(
        createWidget(
          initialState: OverviewState(
            isLoading: false,
            summary: emptySummary,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('0 / 0'), findsOneWidget);
      expect(find.text('0 Days'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
    });
  });
}
