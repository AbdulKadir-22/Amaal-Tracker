import 'package:amaal_tracker/app/di/providers.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:amaal_tracker/features/salah/data/models/daily_prayer_log.dart';
import 'package:amaal_tracker/features/salah/data/models/prayer_component_entry.dart';
import 'package:amaal_tracker/features/salah/data/models/prayer_entry.dart';
import 'package:amaal_tracker/features/salah/data/models/prayer_status.dart';
import 'package:amaal_tracker/features/salah/data/seed/nafl_catalog_seed.dart';
import 'package:amaal_tracker/features/salah/domain/entities/nafl_log_entity.dart';
import 'package:amaal_tracker/features/salah/domain/entities/nafl_prayer_entity.dart';
import 'package:amaal_tracker/features/salah/domain/entities/nafl_user_pref_entity.dart';
import 'package:amaal_tracker/features/salah/domain/models/streak_result.dart';
import 'package:amaal_tracker/features/salah/domain/repositories/salah_repository.dart';
import 'package:amaal_tracker/features/salah/presentation/screens/nafl_prayer_details_screen.dart';
import 'package:amaal_tracker/features/salah/presentation/screens/nafl_prayers_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeSalahRepository implements SalahRepository {
  final Map<String, NaflLogEntity> logs = {};
  final Map<String, NaflUserPrefEntity> prefs = {};

  @override
  Future<List<NaflPrayerEntity>> getNaflCatalog() async {
    return kNaflCatalogSeed.map((m) => m.toEntity()).toList();
  }

  @override
  Future<NaflPrayerEntity?> getNaflPrayer(String id) async {
    final match = kNaflCatalogSeed.where((m) => m.id == id).firstOrNull;
    return match?.toEntity();
  }

  @override
  Future<NaflLogEntity?> getNaflLog(String prayerId, String dateKey) async {
    return logs['${prayerId}_$dateKey'];
  }

  @override
  Future<Map<String, NaflLogEntity>> getTodayNaflLogs(String dateKey) async {
    final result = <String, NaflLogEntity>{};
    for (final entry in logs.entries) {
      if (entry.value.dateKey == dateKey) {
        result[entry.value.prayerId] = entry.value;
      }
    }
    return result;
  }

  @override
  Future<void> logNaflPrayer({
    required String prayerId,
    required String dateKey,
    required int rakat,
    String? note,
  }) async {
    final key = '${prayerId}_$dateKey';
    logs[key] = NaflLogEntity(
      id: key,
      prayerId: prayerId,
      dateKey: dateKey,
      rakat: rakat,
      note: note,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<void> removeNaflLog(String prayerId, String dateKey) async {
    logs.remove('${prayerId}_$dateKey');
  }

  @override
  Future<NaflUserPrefEntity> getNaflUserPref(String prayerId) async {
    return prefs[prayerId] ?? NaflUserPrefEntity(prayerId: prayerId);
  }

  @override
  Future<void> toggleNaflFavorite(String prayerId) async {
    final current = prefs[prayerId] ?? NaflUserPrefEntity(prayerId: prayerId);
    prefs[prayerId] = current.copyWith(isFavorite: !current.isFavorite);
  }

  @override
  Future<void> setNaflWeeklyGoal(String prayerId, int? goalDays) async {
    final current = prefs[prayerId] ?? NaflUserPrefEntity(prayerId: prayerId);
    prefs[prayerId] = current.copyWith(weeklyGoal: goalDays, clearWeeklyGoal: goalDays == null);
  }

  @override
  Future<List<bool>> getNaflWeeklyProgress(String prayerId, DateTime weekDate) async {
    return [true, false, true, false, false, false, false];
  }

  // Obligatory Salah stubs
  @override
  Future<StreakResult> getCurrentStreakState() async =>
      const StreakResult(currentStreak: 0, longestStreak: 0);

  @override
  Future<List<DailyPrayerLog>> getLogsInRange(DateTime start, DateTime end) async => [];

  @override
  Future<PrayerEntry?> getPrayerEntry(String id) async => null;

  @override
  Future<List<PrayerEntry>> getTodayPrayers({double? latitude, double? longitude}) async => [];

  @override
  Future<bool> isTodayPeriodMode() async => false;

  @override
  Future<void> updatePrayerStatus(
    String id,
    PrayerStatus status, {
    List<PrayerComponentEntry>? components,
    bool? isReminderEnabled,
  }) async {}
}

class FakeHomeNotifier extends StateNotifier<HomeState> implements HomeNotifier {
  FakeHomeNotifier([HomeState? state]) : super(state ?? HomeState());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeSalahRepository fakeRepository;

  setUp(() {
    fakeRepository = FakeSalahRepository();
  });

  Widget createTestWidget(Widget child) {
    return ProviderScope(
      overrides: [
        salahRepositoryProvider.overrideWithValue(fakeRepository),
        homeStateProvider.overrideWith((ref) => FakeHomeNotifier()),
      ],
      child: MaterialApp(
        home: child,
      ),
    );
  }

  group('NaflPrayersScreen Tests', () {
    testWidgets('Renders header, banner, section title, and catalog prayers',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 1000));
      await tester.pumpWidget(createTestWidget(const NaflPrayersScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Nafl Prayers'), findsWidgets);
      expect(find.text('Optional prayers for additional rewards'), findsOneWidget);
      expect(find.text('Learn'), findsOneWidget);
      expect(find.byIcon(Icons.menu_book_outlined), findsWidgets);

      // Verify banner text
      expect(
        find.textContaining('These are recommended voluntary prayers'),
        findsOneWidget,
      );

      // Verify prayers appear
      expect(find.text('Tahajjud'), findsOneWidget);
      expect(find.text('Duha (Chasht)'), findsOneWidget);
      expect(find.text('Tahiyyat al-Masjid'), findsOneWidget);
      expect(find.text('Istikhara'), findsOneWidget);
    });

    testWidgets('Tapping Learn button opens NaflLearnSheet', (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 1000));
      await tester.pumpWidget(createTestWidget(const NaflPrayersScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Learn'));
      await tester.pumpAndSettle();

      expect(find.text('About Nafl Prayers'), findsOneWidget);
      expect(find.text('Understand & Continue'), findsOneWidget);
    });
  });

  group('NaflPrayerDetailsScreen Tests', () {
    testWidgets('Renders Tahajjud details with hero, stats, scholarly note, steps, progress, and log bar',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 1200));
      await tester.pumpWidget(
        createTestWidget(const NaflPrayerDetailsScreen(prayerId: 'tahajjud')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nafl Prayer Details'), findsOneWidget);
      expect(find.text('Tahajjud'), findsOneWidget);
      expect(find.text('★ Highly Recommended'), findsOneWidget);
      expect(find.text('Nafl Prayer'), findsOneWidget);

      // Stat cards
      expect(find.text('Best Time'), findsOneWidget);
      expect(find.text('Rakat'), findsOneWidget);
      expect(find.text('Virtues'), findsOneWidget);

      // Scholarly note
      expect(find.text('Scholarly Note'), findsOneWidget);
      expect(find.textContaining('Tahajjud is a voluntary night prayer'), findsOneWidget);

      // How to Pray
      expect(find.text('How to Pray'), findsOneWidget);
      expect(find.text('View Full Guide'), findsOneWidget);
      expect(find.text('Make intention (Niyyah)'), findsOneWidget);

      // Your progress
      expect(find.text('Your Progress'), findsOneWidget);
      expect(find.text('Set Daily Goal'), findsOneWidget);

      // Bottom log section
      expect(find.text('Log Tahajjud'), findsOneWidget);
      expect(find.text('Mark as Completed'), findsOneWidget);
    });

    testWidgets('Tapping favorite heart toggles favorite in repository', (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 1200));
      await tester.pumpWidget(
        createTestWidget(const NaflPrayerDetailsScreen(prayerId: 'tahajjud')),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.favorite_border_rounded));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
      expect(fakeRepository.prefs['tahajjud']?.isFavorite, isTrue);
    });

    testWidgets('Logging Tahajjud marks it as completed and updates button label', (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 1200));
      await tester.pumpWidget(
        createTestWidget(const NaflPrayerDetailsScreen(prayerId: 'tahajjud')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mark as Completed'), findsOneWidget);

      await tester.tap(find.text('Mark as Completed'));
      await tester.pumpAndSettle();

      expect(find.text('Update Log'), findsOneWidget);
    });
  });
}
