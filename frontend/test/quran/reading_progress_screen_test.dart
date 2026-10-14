import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:amaal_tracker/app/di/providers.dart';
import 'package:amaal_tracker/constants/enums/app_language.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:amaal_tracker/features/quran/domain/entities/reading_progress_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/reading_session_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/surah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/models/quran_completion_result.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/reading_progress_provider.dart';
import 'package:amaal_tracker/features/quran/presentation/screens/reading_progress_screen.dart';
import 'package:amaal_tracker/features/quran/presentation/widgets/progress_continue_reading_card.dart';
import 'package:amaal_tracker/features/quran/presentation/widgets/progress_motivational_card.dart';
import 'package:amaal_tracker/features/quran/presentation/widgets/reading_progress_hero_card.dart';
import 'package:amaal_tracker/features/quran/presentation/widgets/recent_session_timeline_item.dart';
import 'package:amaal_tracker/features/quran/presentation/widgets/surah_progress_carousel.dart';

class FakeReadingProgressNotifier extends StateNotifier<ReadingProgressState>
    implements ReadingProgressNotifier {
  bool loadCalled = false;
  bool refreshCalled = false;

  FakeReadingProgressNotifier(super.initial);

  @override
  Future<void> load() async {
    loadCalled = true;
  }

  @override
  Future<void> refresh() async {
    refreshCalled = true;
  }

  @override
  void loadMoreSessions() {}

  @override
  void setTab(ProgressTab tab) {
    state = state.copyWith(selectedTab: tab);
  }
}

class FakeHomeStateNotifier extends StateNotifier<HomeState>
    implements HomeNotifier {
  FakeHomeStateNotifier()
      : super(const HomeState(hijriDate: '', gregorianDate: ''));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildTestableWidget({
    required ReadingProgressState state,
    FakeReadingProgressNotifier? notifier,
  }) {
    final fakeNotifier = notifier ?? FakeReadingProgressNotifier(state);

    return ProviderScope(
      overrides: [
        readingProgressNotifierProvider.overrideWith((ref) => fakeNotifier),
        homeStateProvider.overrideWith((ref) => FakeHomeStateNotifier()),
        languageProvider.overrideWith((ref) => AppLanguage.english),
      ],
      child: const MaterialApp(
        home: ReadingProgressScreen(),
      ),
    );
  }

  group('ReadingProgressScreen Widget Tests', () {
    testWidgets('renders loaded state with hero card, carousel, continue, and recent sessions', (tester) async {
      final sampleSession = ReadingSessionEntity(
        id: 'sess1',
        startedAt: DateTime.now().subtract(const Duration(hours: 2)),
        endedAt: DateTime.now().subtract(const Duration(hours: 1)),
        surahId: 2,
        startAyah: 1,
        endAyah: 25,
        ayahsRead: 25,
        durationSeconds: 1800,
      );

      const surahItem = SurahProgressItem(
        surahId: 2,
        surahNameEnglish: 'Al-Baqarah',
        surahNameArabic: 'البقرة',
        juz: 1,
        startPage: 2,
        endPage: 49,
        ayahsRead: 25,
        totalAyahs: 286,
        percentage: 0.087,
      );

      final state = ReadingProgressState(
        progress: ReadingProgressEntity(
          lastSurahId: 2,
          lastAyahNumber: 25,
          lastPage: 4,
          lastJuz: 1,
          totalAyahsRead: 25,
          updatedAt: DateTime.now(),
        ),
        completion: const QuranCompletionResult(
          overallPercentage: 0.24,
          uniqueAyahsRead: 87,
          totalAyahs: 6236,
          surahsReadCount: 12,
          totalSurahs: 114,
          juzCompletedCount: 1,
          totalJuz: 30,
          surahProgress: [surahItem],
        ),
        recentSessions: [sampleSession],
        surahs: const [
          SurahEntity(
            id: 2,
            nameArabic: 'البقرة',
            nameEnglish: 'The Cow',
            nameTransliteration: 'Al-Baqarah',
            ayahCount: 286,
            revelationType: 'Medinan',
            startPage: 2,
          ),
        ],
      );

      await tester.pumpWidget(buildTestableWidget(state: state));
      await tester.pumpAndSettle();

      expect(find.byType(ReadingProgressHeroCard), findsOneWidget);
      expect(find.byType(SurahProgressCarousel), findsOneWidget);
      expect(find.byType(ProgressContinueReadingCard), findsOneWidget);
      expect(find.byType(RecentSessionTimelineItem), findsOneWidget);
      expect(find.byType(ProgressMotivationalCard), findsOneWidget);

      expect(find.text('My Progress'), findsOneWidget);
      expect(find.text('Al-Baqarah'), findsWidgets);
    });
  });
}
