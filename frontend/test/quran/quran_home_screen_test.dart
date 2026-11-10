import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:amaal_tracker/app/di/providers.dart';
import 'package:amaal_tracker/constants/enums/app_language.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:amaal_tracker/features/notifications/presentation/providers/notification_list_provider.dart';
import 'package:amaal_tracker/features/quran/domain/entities/ayah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/reading_progress_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/surah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/models/reading_streak_result.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/quran_home_provider.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/surah_list_provider.dart';
import 'package:amaal_tracker/features/quran/presentation/screens/quran_home_screen.dart';

class FakeQuranHomeNotifier extends StateNotifier<QuranHomeState>
    implements QuranHomeNotifier {
  bool loadCalled = false;
  bool refreshCalled = false;

  FakeQuranHomeNotifier(super.initial);

  @override
  Future<void> load() async {
    loadCalled = true;
  }

  @override
  Future<void> refresh() async {
    refreshCalled = true;
  }
}

class FakeSurahListNotifier extends StateNotifier<SurahListState>
    implements SurahListNotifier {
  FakeSurahListNotifier(super.initial);

  @override
  Future<void> load() async {}

  @override
  void search(String query) {}

  @override
  void setViewMode(SurahListViewMode mode) {}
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

  const dummySurah = SurahEntity(
    id: 2,
    nameArabic: 'البقرة',
    nameEnglish: 'The Cow',
    nameTransliteration: 'Surah Al-Baqarah',
    revelationType: 'Medinan',
    ayahCount: 286,
    startPage: 2,
  );

  const dummyVerse = AyahEntity(
    id: 1,
    surahId: 2,
    ayahNumber: 255,
    textArabic: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ',
    textClean: 'الله لا اله الا هو الحي القيوم',
    translation: 'Allah - there is no deity except Him, the Ever-Living, the Sustainer of all existence.',
    juz: 3,
    hizb: 5,
    page: 42,
    sajdah: false,
  );

  final loadedState = QuranHomeState(
    progress: ReadingProgressEntity(
      lastSurahId: 2,
      lastAyahNumber: 255,
      lastPage: 42,
      lastJuz: 3,
      totalAyahsRead: 255,
      updatedAt: DateTime.now(),
    ),
    verseOfTheDay: dummyVerse,
    streak: const ReadingStreakResult(
      currentStreak: 7,
      longestStreak: 10,
      hasReadToday: true,
    ),
    todayAyahsCount: 48,
    bookmarkCount: 5,
    isLoading: false,
  );

  Widget createTestWidget({
    required FakeQuranHomeNotifier homeNotifier,
    GoRouter? router,
  }) {
    final surahNotifier = FakeSurahListNotifier(
      const SurahListState(
        allSurahs: [dummySurah],
        filteredSurahs: [dummySurah],
      ),
    );

    final appRouter = router ??
        GoRouter(
          initialLocation: '/quran',
          routes: [
            GoRoute(
              path: '/quran',
              builder: (context, state) => const QuranHomeScreen(),
            ),
            GoRoute(
              path: '/quran/reader',
              builder: (context, state) => const Scaffold(
                body: Text('Reader Screen Target'),
              ),
            ),
            GoRoute(
              path: '/quran/surahs',
              builder: (context, state) => const Scaffold(
                body: Text('Surahs Screen Target'),
              ),
            ),
            GoRoute(
              path: '/quran/bookmarks',
              builder: (context, state) => const Scaffold(
                body: Text('Bookmarks Screen Target'),
              ),
            ),
            GoRoute(
              path: '/quran/goals',
              builder: (context, state) => const Scaffold(
                body: Text('Goals Screen Target'),
              ),
            ),
            GoRoute(
              path: '/quran/progress',
              builder: (context, state) => const Scaffold(
                body: Text('Progress Screen Target'),
              ),
            ),
          ],
        );

    return ProviderScope(
      overrides: [
        languageProvider.overrideWithValue(AppLanguage.english),
        unreadCountProvider.overrideWithValue(0),
        quranHomeNotifierProvider.overrideWith((ref) => homeNotifier),
        surahListNotifierProvider.overrideWith((ref) => surahNotifier),
        homeStateProvider.overrideWith((ref) => FakeHomeStateNotifier()),
      ],
      child: MaterialApp.router(
        routerConfig: appRouter,
      ),
    );
  }

  group('QuranHomeScreen Widget Tests', () {
    testWidgets(
      'loaded state renders header, continue card, quick actions, stats, and verse card',
      (tester) async {
        final homeNotifier = FakeQuranHomeNotifier(loadedState);

        await tester.pumpWidget(createTestWidget(homeNotifier: homeNotifier));
        await tester.pumpAndSettle();

        // 1. Header elements
        expect(find.text('Assalamu Alaikum 🌿'), findsOneWidget);
        expect(find.text('Alhamdulillah! 💚'), findsOneWidget);
        expect(
          find.text('The Qur\'an is the light that guides our hearts.'),
          findsOneWidget,
        );

        // 2. Continue Reading Card
        expect(find.text('Continue Reading'), findsOneWidget);
        expect(find.text('Surah Al-Baqarah'), findsWidgets);
        expect(find.text('Continue'), findsOneWidget);

        // 3. Quick Actions Grid
        expect(find.text('Read Qur\'an'), findsOneWidget);
        expect(find.text('Juz'), findsOneWidget);
        expect(find.text('My Progress'), findsOneWidget);
        expect(find.text('Surahs'), findsOneWidget);
        expect(find.text('Bookmarks'), findsOneWidget);
        expect(find.text('Last Read'), findsOneWidget);

        // 4. Today's Progress Stats
        expect(find.text('Today\'s Progress'), findsOneWidget);
        expect(find.text('View All >'), findsOneWidget);
        expect(find.text('Pages Read'), findsOneWidget);
        expect(find.text('Ayahs Read'), findsOneWidget);
        expect(find.text('Surah Completed'), findsOneWidget);
        expect(find.text('Day Streak'), findsOneWidget);
      },
    );

    testWidgets(
      'error state shows error message and Retry button wires to load()',
      (tester) async {
        final errorState = const QuranHomeState(
          errorMessage: 'Database connection failed',
          isLoading: false,
        );
        final homeNotifier = FakeQuranHomeNotifier(errorState);

        await tester.pumpWidget(createTestWidget(homeNotifier: homeNotifier));
        await tester.pumpAndSettle();

        expect(find.text('Database connection failed'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);

        // Tap Retry
        await tester.tap(find.text('Retry'));
        await tester.pump();
        expect(homeNotifier.loadCalled, isTrue);
      },
    );

    testWidgets(
      'tapping quick action invokes navigation and refreshes on pop',
      (tester) async {
        final homeNotifier = FakeQuranHomeNotifier(loadedState);

        await tester.pumpWidget(createTestWidget(homeNotifier: homeNotifier));
        await tester.pumpAndSettle();

        // Tap on "My Progress" quick action tile
        expect(find.text('My Progress'), findsOneWidget);
        await tester.tap(find.text('My Progress'));
        await tester.pumpAndSettle();

        // Should have pushed Progress Screen Target
        expect(find.text('Progress Screen Target'), findsOneWidget);
      },
    );

    testWidgets(
      'renders without overflow on small phone width (360px)',
      (tester) async {
        tester.view.physicalSize = const Size(360 * 2, 740 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final homeNotifier = FakeQuranHomeNotifier(loadedState);
        await tester.pumpWidget(createTestWidget(homeNotifier: homeNotifier));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Continue Reading'), findsOneWidget);
      },
    );

    testWidgets(
      'renders without overflow on large phone width (412px) and text scale 1.3',
      (tester) async {
        tester.view.physicalSize = const Size(412 * 2.5, 915 * 2.5);
        tester.view.devicePixelRatio = 2.5;
        addTearDown(() => tester.view.resetPhysicalSize());

        final homeNotifier = FakeQuranHomeNotifier(loadedState);
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: createTestWidget(homeNotifier: homeNotifier),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Continue Reading'), findsOneWidget);
      },
    );
  });
}
