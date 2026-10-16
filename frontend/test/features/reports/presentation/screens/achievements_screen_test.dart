import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amaal_tracker/core/widgets/progress_tab_bar.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:amaal_tracker/features/reports/domain/models/achievements_data.dart';
import 'package:amaal_tracker/features/reports/domain/models/badge_category.dart';
import 'package:amaal_tracker/features/reports/domain/models/badge_definition.dart';
import 'package:amaal_tracker/features/reports/domain/models/badge_item.dart';
import 'package:amaal_tracker/features/reports/domain/models/milestone_item.dart';
import 'package:amaal_tracker/features/reports/domain/models/overall_streak_result.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/achievements_provider.dart';
import 'package:amaal_tracker/features/reports/presentation/screens/achievements_screen.dart';

class _FakeHomeNotifier extends StateNotifier<HomeState> implements HomeNotifier {
  _FakeHomeNotifier()
      : super(const HomeState(hijriDate: '', gregorianDate: ''));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testBadges = [
    const BadgeItem(
      definition: BadgeDefinition(
        id: 'streak_12',
        category: BadgeCategory.consistency,
        displayTitle: '12 Days',
        displayCategory: 'Streak',
        title: '12-Day Streak',
        description: 'Maintain devotion for 12 days.',
        icon: Icons.local_fire_department_rounded,
        metricType: BadgeMetricType.overallStreak,
        threshold: 12,
      ),
      isEarned: true,
      currentValue: 12,
      threshold: 12,
    ),
    const BadgeItem(
      definition: BadgeDefinition(
        id: 'quran_pages_50',
        category: BadgeCategory.quran,
        displayTitle: '50 Pages',
        displayCategory: 'Quran',
        title: 'Read 50 pages of Quran',
        description: 'Recite 50 pages of Quran.',
        icon: Icons.menu_book_rounded,
        metricType: BadgeMetricType.quranPages,
        threshold: 50,
      ),
      isEarned: true,
      currentValue: 50,
      threshold: 50,
    ),
    const BadgeItem(
      definition: BadgeDefinition(
        id: 'streak_30',
        category: BadgeCategory.consistency,
        displayTitle: '30 Days',
        displayCategory: 'Streak',
        title: '30-Day Streak',
        description: '30 days of devotion.',
        icon: Icons.local_fire_department_rounded,
        metricType: BadgeMetricType.overallStreak,
        threshold: 30,
      ),
      isEarned: false,
      currentValue: 12,
      threshold: 30,
    ),
  ];

  final testMilestones = [
    MilestoneItem(
      id: 'quran_pages_50',
      title: 'Read 50 pages of Quran',
      subtitle: '2 May 2025',
      icon: Icons.menu_book_rounded,
      isCompleted: true,
      currentValue: 50,
      targetValue: 50,
      completedAt: DateTime(2025, 5, 2),
      category: BadgeCategory.quran,
    ),
    const MilestoneItem(
      id: 'streak_30',
      title: 'Reach 30-day Streak',
      icon: Icons.local_fire_department_rounded,
      isCompleted: false,
      currentValue: 12,
      targetValue: 30,
      category: BadgeCategory.consistency,
    ),
  ];

  final testData = AchievementsData(
    streak: const OverallStreakResult(currentStreak: 12, longestStreak: 28),
    badges: testBadges,
    milestones: testMilestones,
    selectedCategory: BadgeCategory.all,
  );

  Widget createWidget({
    AchievementsState? state,
    double textScale = 1.0,
    Size size = const Size(390, 1200),
  }) {
    return ProviderScope(
      overrides: [
        homeStateProvider.overrideWith((ref) => _FakeHomeNotifier()),
        achievementsProvider.overrideWith(
          (ref) => _FakeAchievementsNotifier(
            state ?? AchievementsState(
              status: AchievementsStatus.data,
              data: testData,
            ),
          ),
        ),
      ],
      child: MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: const AchievementsScreen(),
        ),
      ),
    );
  }

  group('AchievementsScreen Widget Tests', () {
    testWidgets('renders header, streaks, badges and milestones correctly', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      // Header & Tab Bar
      expect(find.text('Achievements'), findsNWidgets(2));
      expect(find.byType(ProgressTabBar), findsOneWidget);

      // Streak card
      expect(find.text('Current Streak'), findsOneWidget);
      expect(find.text('12 Days'), findsNWidgets(2)); // in streak card + badge title
      expect(find.text('Longest Streak'), findsOneWidget);
      expect(find.text('28 Days'), findsOneWidget);

      // Badges
      expect(find.text('Badges'), findsOneWidget);
      expect(find.text('50 Pages'), findsOneWidget);
      expect(find.text('30 Days'), findsOneWidget);

      // Milestones
      expect(find.text('Milestones'), findsOneWidget);
      expect(find.text('Read 50 pages of Quran'), findsOneWidget);
      expect(find.text('Reach 30-day Streak'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
    });

    testWidgets('tapping a badge opens detail sheet', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      // Tap on '50 Pages' badge
      await tester.tap(find.text('50 Pages'));
      await tester.pumpAndSettle();

      // Modal bottom sheet should show requirement and close button
      expect(find.text('Recite 50 pages of Quran.'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);

      // Dismiss
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Close'), findsNothing);
    });

    testWidgets('tapping View All opens badge collection sheet', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      // Tap first 'View All' (Badges section)
      final viewAllButtons = find.text('View All');
      expect(viewAllButtons, findsNWidgets(2));

      await tester.tap(viewAllButtons.first);
      await tester.pumpAndSettle();

      expect(find.text('All Badges'), findsOneWidget);
    });

    testWidgets('renders cleanly without overflow at 320px width and text scale 1.3', (tester) async {
      await tester.pumpWidget(createWidget(
        size: const Size(320, 800),
        textScale: 1.3,
      ));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}

class _FakeAchievementsNotifier extends StateNotifier<AchievementsState>
    implements AchievementsNotifier {
  _FakeAchievementsNotifier(super.state);

  @override
  Future<void> load() async {}

  @override
  Future<void> refresh() async {}

  @override
  void setCategory(BadgeCategory category) {
    state = state.copyWith(
      data: state.data.copyWith(selectedCategory: category),
    );
  }
}
