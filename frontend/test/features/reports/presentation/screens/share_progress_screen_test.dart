import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amaal_tracker/app/di/providers.dart';
import 'package:amaal_tracker/constants/enums/app_language.dart';
import 'package:amaal_tracker/core/widgets/progress_tab_bar.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:amaal_tracker/features/reports/domain/models/badge_category.dart';
import 'package:amaal_tracker/features/reports/domain/models/badge_definition.dart';
import 'package:amaal_tracker/features/reports/domain/models/badge_item.dart';
import 'package:amaal_tracker/features/reports/domain/models/report_period.dart';
import 'package:amaal_tracker/features/reports/domain/models/share_card_data.dart';
import 'package:amaal_tracker/features/reports/domain/models/share_options.dart';
import 'package:amaal_tracker/features/reports/domain/services/share_card_exporter.dart';
import 'package:amaal_tracker/features/reports/presentation/models/share_card_theme.dart';
import 'package:amaal_tracker/features/reports/presentation/providers/share_progress_provider.dart';
import 'package:amaal_tracker/features/reports/presentation/screens/share_progress_screen.dart';

class _FakeHomeNotifier extends StateNotifier<HomeState> implements HomeNotifier {
  _FakeHomeNotifier()
      : super(const HomeState(hijriDate: '', gregorianDate: ''));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeShareCardExporter implements ShareCardExporter {
  ShareExportStatus shareStatus = ShareExportStatus.success;
  ShareExportStatus saveStatus = ShareExportStatus.success;
  bool captured = false;

  @override
  Future<Uint8List?> captureBoundary(GlobalKey boundaryKey) async {
    captured = true;
    return Uint8List.fromList([1, 2, 3]);
  }

  @override
  Future<ShareExportStatus> shareImage(Uint8List imageBytes, {String? text, String? subject}) async {
    return shareStatus;
  }

  @override
  Future<ShareExportStatus> saveImageToGallery(Uint8List imageBytes, {String? fileName}) async {
    return saveStatus;
  }
}

class _TestShareProgressNotifier extends StateNotifier<ShareProgressState>
    implements ShareProgressNotifier {
  _TestShareProgressNotifier(super.initialState);

  @override
  Future<void> load() async {}

  @override
  void setPeriod(ReportPeriod period) {
    state = state.copyWith(period: period);
  }

  @override
  void setOptions(ShareOptions options) {
    state = state.copyWith(options: options);
  }

  @override
  void setTheme(ShareThemeId themeId) {
    state = state.copyWith(themeId: themeId);
  }

  @override
  Future<ShareExportStatus> shareNow(
    GlobalKey boundaryKey, {
    String? shareText,
    String? shareSubject,
  }) async {
    if (!state.canExport) return ShareExportStatus.failure;
    state = state.copyWith(lastExportStatus: ShareExportStatus.success);
    return ShareExportStatus.success;
  }

  @override
  Future<ShareExportStatus> downloadCard(GlobalKey boundaryKey) async {
    if (!state.canExport) return ShareExportStatus.failure;
    state = state.copyWith(lastExportStatus: ShareExportStatus.permissionDenied);
    return ShareExportStatus.permissionDenied;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testCardData = ShareCardData(
    periodLabel: 'This Week',
    salahText: '5 / 5',
    quranPagesText: '12',
    dhikrCountText: '320',
    habitsText: '3 / 3',
    currentStreak: 12,
    longestStreak: 28,
    earnedBadges: const [
      BadgeItem(
        definition: BadgeDefinition(
          id: 'test_badge',
          category: BadgeCategory.salah,
          displayTitle: '7 Days',
          displayCategory: 'Salah',
          title: '7 Days Salah',
          description: 'Devotion',
          icon: Icons.mosque_rounded,
          metricType: BadgeMetricType.salahStreak,
          threshold: 7,
        ),
        isEarned: true,
        threshold: 7,
      ),
    ],
  );

  Widget createWidget({
    ShareProgressState? initialState,
    ShareCardExporter? exporter,
    double textScale = 1.0,
  }) {
    final state = initialState ??
        ShareProgressState(
          isLoading: false,
          cardData: testCardData,
        );

    return ProviderScope(
      overrides: [
        languageProvider.overrideWithValue(AppLanguage.english),
        homeStateProvider.overrideWith((ref) => _FakeHomeNotifier()),
        shareProgressProvider.overrideWith((ref) => _TestShareProgressNotifier(state)),
        shareCardExporterProvider.overrideWithValue(exporter ?? _FakeShareCardExporter()),
      ],
      child: MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(390, 844),
            textScaler: TextScaler.linear(textScale),
          ),
          child: const ShareProgressScreen(),
        ),
      ),
    );
  }

  group('ShareProgressScreen', () {
    testWidgets('renders header, tab bar, preview, and options cleanly', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      // Heading and tabs
      expect(find.text('Your Shareable Card'), findsOneWidget);
      expect(find.byType(ProgressTabBar), findsOneWidget);

      // Card content
      expect(find.text('Amaal Tracker'), findsOneWidget);
      expect(find.text('My Ibadah Journey'), findsOneWidget);
      expect(find.text('5 / 5'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('320'), findsOneWidget);
      expect(find.text('3 / 3'), findsOneWidget);
      expect(find.text('12 Days'), findsOneWidget);
      expect(find.text('28 Days'), findsOneWidget);

      // Buttons
      expect(find.text('Share Now'), findsOneWidget);
      expect(find.text('Download Card'), findsOneWidget);
    });

    testWidgets('shows warning and disables buttons when all options unchecked', (tester) async {
      final unselectedState = ShareProgressState(
        isLoading: false,
        cardData: testCardData,
        options: const ShareOptions(
          includeSalah: false,
          includeQuran: false,
          includeDhikr: false,
          includeHabits: false,
          includeStreak: false,
          includeAchievements: false,
        ),
      );

      await tester.pumpWidget(createWidget(initialState: unselectedState));
      await tester.pumpAndSettle();

      expect(find.text('Please select at least one item to share.'), findsOneWidget);

      // Verify buttons are disabled (canExport is false)
      final shareButton = tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Share Now'));
      expect(shareButton.onPressed, isNull);

      final downloadButton = tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Download Card'));
      expect(downloadButton.onPressed, isNull);
    });

    testWidgets('renders without overflow at narrow width and text scale 1.3', (tester) async {
      await tester.pumpWidget(createWidget(textScale: 1.3));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Your Shareable Card'), findsOneWidget);
    });

    testWidgets('triggers downloadCard and shows permission denied snackbar', (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Download Card'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Download Card'));
      await tester.pumpAndSettle();

      expect(
        find.text('Photo permission denied. Please allow access in settings to save.'),
        findsOneWidget,
      );
    });
  });
}
