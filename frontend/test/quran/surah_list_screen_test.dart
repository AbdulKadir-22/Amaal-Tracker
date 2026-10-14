import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:amaal_tracker/app/di/providers.dart';
import 'package:amaal_tracker/app/router/route_names.dart';
import 'package:amaal_tracker/constants/enums/app_language.dart';
import 'package:amaal_tracker/constants/enums/gender.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:amaal_tracker/features/quran/domain/entities/juz_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/surah_entity.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/surah_list_provider.dart';
import 'package:amaal_tracker/features/quran/presentation/screens/quran_reader_args.dart';
import 'package:amaal_tracker/features/quran/presentation/screens/surah_list_screen.dart';

class FakeHomeStateNotifier extends StateNotifier<HomeState>
    implements HomeNotifier {
  FakeHomeStateNotifier([HomeState? state])
      : super(
          state ??
              const HomeState(
                gender: Gender.male,
                isRamadanMode: false,
                isMenstrualModeActive: false,
              ),
        );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeSurahListNotifier extends StateNotifier<SurahListState>
    implements SurahListNotifier {
  bool loadCalled = false;

  FakeSurahListNotifier(super.initialState);

  @override
  Future<void> load() async {
    loadCalled = true;
  }

  @override
  void setViewMode(SurahListViewMode mode) {
    state = state.copyWith(viewMode: mode);
  }

  @override
  void search(String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) {
      state = state.copyWith(
        query: query,
        filteredSurahs: state.allSurahs,
      );
      return;
    }

    final filtered = state.allSurahs.where((s) {
      if (s.nameEnglish.toLowerCase().contains(trimmed)) return true;
      if (s.nameTransliteration.toLowerCase().contains(trimmed)) return true;
      if (s.id.toString() == trimmed) return true;
      return false;
    }).toList();

    state = state.copyWith(
      query: query,
      filteredSurahs: filtered,
    );
  }
}

void main() {
  const dummySurah1 = SurahEntity(
    id: 1,
    nameArabic: 'الفاتحة',
    nameEnglish: 'The Opening',
    nameTransliteration: 'Al-Fatihah',
    revelationType: 'Meccan',
    ayahCount: 7,
    startPage: 1,
  );

  const dummySurah2 = SurahEntity(
    id: 2,
    nameArabic: 'البقرة',
    nameEnglish: 'The Cow',
    nameTransliteration: 'Al-Baqarah',
    revelationType: 'Medinan',
    ayahCount: 286,
    startPage: 2,
  );

  const dummyJuz1 = JuzEntity(
    id: 1,
    startSurahId: 1,
    startAyahNumber: 1,
    endSurahId: 2,
    endAyahNumber: 141,
    startPage: 1,
  );

  const dummyJuz2 = JuzEntity(
    id: 2,
    startSurahId: 2,
    startAyahNumber: 142,
    endSurahId: 2,
    endAyahNumber: 252,
    startPage: 22,
  );

  const loadedState = SurahListState(
    allSurahs: [dummySurah1, dummySurah2],
    filteredSurahs: [dummySurah1, dummySurah2],
    juzList: [dummyJuz1, dummyJuz2],
    isLoading: false,
    viewMode: SurahListViewMode.surah,
  );

  Widget createTestWidget({
    required FakeSurahListNotifier surahNotifier,
    GoRouter? router,
  }) {
    final appRouter = router ??
        GoRouter(
          initialLocation: '/quran/surahs',
          routes: [
            GoRoute(
              path: '/quran/surahs',
              builder: (context, state) => const SurahListScreen(),
            ),
            GoRoute(
              name: RouteNames.quranReader,
              path: '/quran/reader',
              builder: (context, state) {
                final args = state.extra as QuranReaderArgs?;
                return Scaffold(
                  body: Text(
                    'Reader Target: surah=${args?.surahId}, juz=${args?.juz}',
                  ),
                );
              },
            ),
          ],
        );

    return ProviderScope(
      overrides: [
        languageProvider.overrideWithValue(AppLanguage.english),
        homeStateProvider.overrideWith((ref) => FakeHomeStateNotifier()),
        surahListNotifierProvider.overrideWith((ref) => surahNotifier),
      ],
      child: MaterialApp.router(
        routerConfig: appRouter,
      ),
    );
  }

  group('SurahListScreen Widget Tests', () {
    testWidgets('renders loaded state with header, search bar and list items', (
      tester,
    ) async {
      final notifier = FakeSurahListNotifier(loadedState);

      await tester.pumpWidget(createTestWidget(surahNotifier: notifier));
      await tester.pumpAndSettle();

      // Verify Header
      expect(find.text('Surah List'), findsOneWidget);
      expect(find.text("Explore all Surahs of the Qur'an"), findsOneWidget);

      // Verify Search Bar and Controls
      expect(find.text('Search Surah...'), findsOneWidget);
      expect(find.text('All Surahs'), findsOneWidget);
      expect(find.text('2 Surahs'), findsOneWidget);

      // Verify Surah items
      expect(find.text('Al-Fatihah'), findsOneWidget);
      expect(find.text('Al-Baqarah'), findsOneWidget);
    });

    testWidgets('typing search query filters list correctly', (
      tester,
    ) async {
      final notifier = FakeSurahListNotifier(loadedState);

      await tester.pumpWidget(createTestWidget(surahNotifier: notifier));
      await tester.pumpAndSettle();

      // Enter query
      await tester.enterText(find.byType(TextField), 'Baqarah');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.text('Al-Baqarah'), findsOneWidget);
      expect(find.text('Al-Fatihah'), findsNothing);
    });

    testWidgets('searching for unmatched term displays empty state', (
      tester,
    ) async {
      final notifier = FakeSurahListNotifier(loadedState);

      await tester.pumpWidget(createTestWidget(surahNotifier: notifier));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'NonExistent');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.search_off_rounded), findsOneWidget);
      expect(find.textContaining('No Surahs found'), findsOneWidget);
    });

    testWidgets('error state shows error message and Retry button', (
      tester,
    ) async {
      final notifier = FakeSurahListNotifier(
        const SurahListState(
          allSurahs: [],
          errorMessage: 'Database query failed',
        ),
      );

      await tester.pumpWidget(createTestWidget(surahNotifier: notifier));
      await tester.pumpAndSettle();

      expect(find.text('Database query failed'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(notifier.loadCalled, isTrue);
    });

    testWidgets('tapping a surah navigates to reader route with QuranReaderArgs', (
      tester,
    ) async {
      final notifier = FakeSurahListNotifier(loadedState);

      await tester.pumpWidget(createTestWidget(surahNotifier: notifier));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Al-Fatihah'));
      await tester.pumpAndSettle();

      expect(
        find.text('Reader Target: surah=1, juz=null'),
        findsOneWidget,
      );
    });

    testWidgets('toggling to Juz view shows juz items and tapping pushes reader route', (
      tester,
    ) async {
      final notifier = FakeSurahListNotifier(loadedState);

      await tester.pumpWidget(createTestWidget(surahNotifier: notifier));
      await tester.pumpAndSettle();

      // Tap on Juz tab pill
      expect(find.text('Juz'), findsWidgets);
      await tester.tap(find.text('Juz').first);
      await tester.pumpAndSettle();

      expect(find.text('All Juz'), findsOneWidget);
      expect(find.text('Juz 1'), findsOneWidget);

      // Tap on Juz 1
      await tester.tap(find.text('Juz 1'));
      await tester.pumpAndSettle();

      expect(
        find.text('Reader Target: surah=null, juz=1'),
        findsOneWidget,
      );
    });

    testWidgets('renders without overflow on small phone width (360px)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360 * 2, 740 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final notifier = FakeSurahListNotifier(loadedState);
      await tester.pumpWidget(createTestWidget(surahNotifier: notifier));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Al-Fatihah'), findsOneWidget);
    });

    testWidgets('renders without overflow on large phone width (412px) and text scale 1.3', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412 * 2.5, 915 * 2.5);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(() => tester.view.resetPhysicalSize());

      final notifier = FakeSurahListNotifier(loadedState);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: createTestWidget(surahNotifier: notifier),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Al-Fatihah'), findsOneWidget);
    });
  });
}
