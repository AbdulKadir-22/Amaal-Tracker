import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:amaal_tracker/app/di/providers.dart';
import 'package:amaal_tracker/app/router/route_names.dart';
import 'package:amaal_tracker/constants/enums/app_language.dart';
import 'package:amaal_tracker/features/quran/domain/entities/ayah_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/juz_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/reading_progress_entity.dart';
import 'package:amaal_tracker/features/quran/domain/entities/surah_entity.dart';
import 'package:amaal_tracker/features/quran/presentation/screens/quran_home_screen.dart';
import 'package:amaal_tracker/features/quran/presentation/screens/quran_reader_args.dart';
import 'package:amaal_tracker/features/quran/presentation/screens/quran_reader_screen.dart';
import 'package:amaal_tracker/features/quran/presentation/screens/surah_list_screen.dart';
// MUSHAF-DISABLED: AyahCard & MushafPage imports unused while mode switching tests are commented out
// import 'package:amaal_tracker/features/quran/presentation/widgets/ayah_card.dart';
// import 'package:amaal_tracker/features/quran/presentation/widgets/mushaf_page.dart';

import 'package:amaal_tracker/constants/enums/gender.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/quran_home_provider.dart';
import 'package:amaal_tracker/features/quran/presentation/providers/surah_list_provider.dart';

import 'fake_quran_repository.dart';

class FakeHomeStateNotifier extends StateNotifier<HomeState>
    implements HomeNotifier {
  FakeHomeStateNotifier()
      : super(const HomeState(gender: Gender.male));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeQuranHomeNotifier extends StateNotifier<QuranHomeState>
    implements QuranHomeNotifier {
  FakeQuranHomeNotifier(super.initial);

  @override
  Future<void> load() async {}

  @override
  Future<void> refresh() async {}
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedFakeQuranRepository fakeRepo;

  setUp(() {
    fakeRepo = SharedFakeQuranRepository();
    fakeRepo.surahs = const [
      SurahEntity(
        id: 1,
        nameArabic: 'الفاتحة',
        nameEnglish: 'The Opening',
        nameTransliteration: 'Al-Fatiha',
        revelationType: 'Meccan',
        ayahCount: 7,
        startPage: 1,
      ),
      SurahEntity(
        id: 2,
        nameArabic: 'البقرة',
        nameEnglish: 'The Cow',
        nameTransliteration: 'Al-Baqarah',
        revelationType: 'Medinan',
        ayahCount: 286,
        startPage: 2,
      ),
    ];

    fakeRepo.ayahs = [
      ...List.generate(
        7,
        (i) => AyahEntity(
          id: i + 1,
          surahId: 1,
          ayahNumber: i + 1,
          textArabic: 'آية الفاتحة ${i + 1}',
          textClean: 'اية الفاتحة ${i + 1}',
          translation: 'Translation of Ayah ${i + 1}',
          juz: 1,
          hizb: 1,
          page: 1,
          sajdah: false,
        ),
      ),
      ...List.generate(
        10,
        (i) => AyahEntity(
          id: 7 + i + 1,
          surahId: 2,
          ayahNumber: i + 1,
          textArabic: 'آية البقرة ${i + 1}',
          textClean: 'اية البقرة ${i + 1}',
          translation: 'Translation of Baqarah ${i + 1}',
          juz: 1,
          hizb: 1,
          page: 2,
          sajdah: false,
        ),
      ),
    ];

    fakeRepo.juzList = const [
      JuzEntity(
        id: 1,
        startSurahId: 1,
        startAyahNumber: 1,
        endSurahId: 2,
        endAyahNumber: 141,
        startPage: 1,
      ),
    ];
  });

  Widget buildTestApp({
    QuranReaderArgs? initialArgs,
    String initialLocation = '/quran/reader',
  }) {
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          name: RouteNames.quranHome,
          path: '/quran',
          builder: (context, state) => const QuranHomeScreen(),
        ),
        GoRoute(
          name: RouteNames.quranSurahList,
          path: '/quran/surahs',
          builder: (context, state) => const SurahListScreen(),
        ),
        GoRoute(
          name: RouteNames.quranReader,
          path: '/quran/reader',
          builder: (context, state) {
            final args = state.extra as QuranReaderArgs? ?? initialArgs;
            return QuranReaderScreen(args: args);
          },
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        languageProvider.overrideWithValue(AppLanguage.english),
        quranRepositoryProvider.overrideWithValue(fakeRepo),
        homeStateProvider.overrideWith((ref) => FakeHomeStateNotifier()),
        quranHomeNotifierProvider.overrideWith((ref) => FakeQuranHomeNotifier(
              QuranHomeState(
                progress: fakeRepo.progress,
              ),
            )),
        surahListNotifierProvider.overrideWith((ref) => FakeSurahListNotifier(
              SurahListState(
                allSurahs: fakeRepo.surahs,
                filteredSurahs: fakeRepo.surahs,
                juzList: fakeRepo.juzList,
                isLoading: false,
              ),
            )),
      ],
      child: MaterialApp.router(
        routerConfig: router,
      ),
    );
  }

  group('QuranReaderScreen Rendering & Mode Switching Tests', () {
    // MUSHAF-DISABLED: Mode switching tests commented out while Mushaf mode is disabled
    /*
    testWidgets('renders Ayah List mode by default and switches to Mushaf View', (tester) async {
      await tester.pumpWidget(buildTestApp(initialArgs: const QuranReaderArgs(surahId: 1)));
      await tester.pumpAndSettle();

      // Check Ayah List mode is rendered
      expect(find.text('Reading Session'), findsOneWidget);
      expect(find.byType(AyahCard), findsWidgets);

      // Open settings bottom sheet
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      // Switch to Mushaf View
      await tester.tap(find.text('Mushaf View'));
      await tester.pumpAndSettle();

      // Close sheet if open
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // Check Mushaf View is rendered
      expect(find.text('Mushaf view'), findsOneWidget);
      expect(find.byType(MushafPage), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('switching modes preserves the current visible ayah', (tester) async {
      await tester.pumpWidget(buildTestApp(initialArgs: const QuranReaderArgs(surahId: 1, ayahNumber: 3)));
      await tester.pumpAndSettle();

      // Check position in Ayah List
      expect(find.text('Reading Session'), findsOneWidget);

      // Switch mode via menu
      await tester.tap(find.byIcon(Icons.more_vert_rounded).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Switch view mode'));
      await tester.pumpAndSettle();

      // Still page 1 (which contains ayah 3)
      expect(find.text('Mushaf view'), findsOneWidget);
      expect(find.text('1'), findsWidgets);
      await tester.pump(const Duration(seconds: 4));
    });
    */
  });

  group('Navigation Deep-Link Tests', () {
    testWidgets('Surah List tap opens the reader with correct surah', (tester) async {
      await tester.pumpWidget(buildTestApp(initialLocation: '/quran/surahs'));
      await tester.pumpAndSettle();

      // Tap on Surah Al-Fatiha
      await tester.tap(find.text('Al-Fatiha'));
      await tester.pumpAndSettle();

      // Landed on reader with Al-Fatiha
      expect(find.byType(QuranReaderScreen), findsOneWidget);
      expect(find.text('Reading Session'), findsOneWidget);
      expect(find.text('Al-Fatiha'), findsWidgets);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('Home Continue reading opens the reader at saved ayah', (tester) async {
      fakeRepo.progress = ReadingProgressEntity(
        lastSurahId: 1,
        lastAyahNumber: 5,
        lastPage: 1,
        lastJuz: 1,
        totalAyahsRead: 5,
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(buildTestApp(initialLocation: '/quran'));
      await tester.pumpAndSettle();

      // Tap on continue reading card
      expect(find.text('Continue Reading'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Reader opened
      expect(find.byType(QuranReaderScreen), findsOneWidget);
      expect(find.text('Reading Session'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('Reader opened with juz arg opens that juz', (tester) async {
      await tester.pumpWidget(buildTestApp(initialArgs: const QuranReaderArgs(juz: 1)));
      await tester.pumpAndSettle();

      expect(find.byType(QuranReaderScreen), findsOneWidget);
      expect(find.text('1'), findsWidgets);
      await tester.pump(const Duration(seconds: 4));
    });
  });
}
