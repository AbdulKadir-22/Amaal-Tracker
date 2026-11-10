import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/storage/preference_service.dart';
import '../../domain/entities/ayah_entity.dart';
import '../../domain/entities/bookmark_entity.dart';
import '../../domain/entities/reading_session_entity.dart';
import '../../domain/entities/surah_entity.dart';
import '../../domain/repositories/quran_repository.dart';
import '../../domain/usecases/add_bookmark_usecase.dart';
import '../../domain/usecases/get_juz_usecase.dart';
import '../../domain/usecases/get_page_ayahs_usecase.dart';
import '../../domain/usecases/get_surah_ayahs_usecase.dart';
import '../../domain/usecases/record_reading_session_usecase.dart';
import '../../domain/usecases/remove_bookmark_usecase.dart';

enum QuranReaderMode {
  surah,
  page,
  juz,
}

enum ReaderViewMode {
  ayahList,
  mushafPage,
}

class ReaderSettings {
  final ReaderViewMode viewMode;
  final double arabicFontSize;
  final bool showTranslation;

  const ReaderSettings({
    this.viewMode = ReaderViewMode.ayahList,
    this.arabicFontSize = 26.0,
    this.showTranslation = true,
  });

  ReaderSettings copyWith({
    ReaderViewMode? viewMode,
    double? arabicFontSize,
    bool? showTranslation,
  }) {
    return ReaderSettings(
      viewMode: viewMode ?? this.viewMode,
      arabicFontSize: arabicFontSize ?? this.arabicFontSize,
      showTranslation: showTranslation ?? this.showTranslation,
    );
  }
}

class QuranReaderState {
  final QuranReaderMode mode;
  final ReaderViewMode viewMode;
  final ReaderSettings settings;
  final int currentSectionId; // surahId (1..114), pageNumber (1..604), or juzNumber (1..30)
  final int currentAyahNumber;
  final int currentPageNumber;
  final List<AyahEntity> ayahs;
  final SurahEntity? currentSurah;
  final Set<int> bookmarkedAyahNumbers;
  final Set<String> bookmarkedKeys;
  final bool isLoading;
  final String? errorMessage;

  const QuranReaderState({
    this.mode = QuranReaderMode.surah,
    this.viewMode = ReaderViewMode.ayahList,
    this.settings = const ReaderSettings(),
    this.currentSectionId = 1,
    this.currentAyahNumber = 1,
    this.currentPageNumber = 1,
    this.ayahs = const [],
    this.currentSurah,
    this.bookmarkedAyahNumbers = const {},
    this.bookmarkedKeys = const {},
    this.isLoading = false,
    this.errorMessage,
  });

  AyahEntity? get currentAyah {
    try {
      return ayahs.firstWhere((a) => a.ayahNumber == currentAyahNumber);
    } catch (_) {
      return ayahs.isNotEmpty ? ayahs.first : null;
    }
  }

  int get currentPage {
    if (mode == QuranReaderMode.page) return currentSectionId;
    return currentAyah?.page ?? currentPageNumber;
  }

  int get currentJuz {
    if (mode == QuranReaderMode.juz) return currentSectionId;
    return currentAyah?.juz ?? 1;
  }

  int get currentSurahId {
    if (mode == QuranReaderMode.surah) return currentSectionId;
    return currentAyah?.surahId ?? currentSurah?.id ?? 1;
  }

  bool isAyahBookmarked(int surahId, int ayahNumber) {
    return bookmarkedKeys.contains('$surahId:$ayahNumber') ||
        (currentSurah?.id == surahId && bookmarkedAyahNumbers.contains(ayahNumber));
  }

  QuranReaderState copyWith({
    QuranReaderMode? mode,
    ReaderViewMode? viewMode,
    ReaderSettings? settings,
    int? currentSectionId,
    int? currentAyahNumber,
    int? currentPageNumber,
    List<AyahEntity>? ayahs,
    SurahEntity? currentSurah,
    Set<int>? bookmarkedAyahNumbers,
    Set<String>? bookmarkedKeys,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    final newViewMode = viewMode ?? this.viewMode;
    final newSettings = (settings ?? this.settings).copyWith(viewMode: newViewMode);

    return QuranReaderState(
      mode: mode ?? this.mode,
      viewMode: newViewMode,
      settings: newSettings,
      currentSectionId: currentSectionId ?? this.currentSectionId,
      currentAyahNumber: currentAyahNumber ?? this.currentAyahNumber,
      currentPageNumber: currentPageNumber ?? this.currentPageNumber,
      ayahs: ayahs ?? this.ayahs,
      currentSurah: currentSurah ?? this.currentSurah,
      bookmarkedAyahNumbers: bookmarkedAyahNumbers ?? this.bookmarkedAyahNumbers,
      bookmarkedKeys: bookmarkedKeys ?? this.bookmarkedKeys,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class QuranReaderNotifier extends StateNotifier<QuranReaderState> {
  final QuranRepository _repository;
  final GetSurahAyahsUsecase _getSurahAyahsUsecase;
  final GetPageAyahsUsecase _getPageAyahsUsecase;
  final GetJuzUsecase _getJuzUsecase;
  final AddBookmarkUsecase _addBookmarkUsecase;
  final RemoveBookmarkUsecase _removeBookmarkUsecase;
  final RecordReadingSessionUsecase _recordReadingSessionUsecase;
  final PreferenceService? _preferenceService;

  // Session tracking fields
  DateTime? _sessionStartTime;
  int _sessionStartAyah = 1;
  int _sessionMaxAyah = 1;
  final Set<int> _readAyahsInSession = {};
  final Map<int, Set<int>> _readAyahsBySurah = {};
  bool _sessionEnded = false;

  // Debouncing for visible ayah updates
  Timer? _debounceTimer;

  QuranReaderNotifier({
    required QuranRepository repository,
    required GetSurahAyahsUsecase getSurahAyahsUsecase,
    required GetPageAyahsUsecase getPageAyahsUsecase,
    required GetJuzUsecase getJuzUsecase,
    required AddBookmarkUsecase addBookmarkUsecase,
    required RemoveBookmarkUsecase removeBookmarkUsecase,
    required RecordReadingSessionUsecase recordReadingSessionUsecase,
    PreferenceService? preferenceService,
  })  : _repository = repository,
        _getSurahAyahsUsecase = getSurahAyahsUsecase,
        _getPageAyahsUsecase = getPageAyahsUsecase,
        _getJuzUsecase = getJuzUsecase,
        _addBookmarkUsecase = addBookmarkUsecase,
        _removeBookmarkUsecase = removeBookmarkUsecase,
        _recordReadingSessionUsecase = recordReadingSessionUsecase,
        _preferenceService = preferenceService,
        super(_initialState(preferenceService));

  static QuranReaderState _initialState(PreferenceService? preferenceService) {
    var mode = ReaderViewMode.ayahList;
    var fontSize = 26.0;
    var showTranslation = true;

    if (preferenceService != null) {
      // MUSHAF-DISABLED: Ignore stored mushafPage mode so user always lands in ayahList
      // final savedMode = preferenceService.getQuranReaderViewMode();
      // if (savedMode == ReaderViewMode.mushafPage.name) {
      //   mode = ReaderViewMode.mushafPage;
      // }
      fontSize = preferenceService.getQuranReaderFontSize() ?? 26.0;
      showTranslation = preferenceService.getQuranReaderShowTranslation() ?? true;
    }

    final settings = ReaderSettings(
      viewMode: mode,
      arabicFontSize: fontSize,
      showTranslation: showTranslation,
    );

    return QuranReaderState(
      viewMode: mode,
      settings: settings,
    );
  }

  void _startNewSession(int surahId, int startAyah) {
    _sessionStartTime = DateTime.now();
    _sessionStartAyah = startAyah;
    _sessionMaxAyah = startAyah;
    _readAyahsInSession.clear();
    _readAyahsInSession.add(startAyah);
    _readAyahsBySurah.clear();
    _readAyahsBySurah.putIfAbsent(surahId, () => {}).add(startAyah);
    _sessionEnded = false;
  }

  Future<void> openSurah(int surahId, {int? initialAyah}) async {
    final startAyah = initialAyah ?? 1;
    state = state.copyWith(
      isLoading: true,
      mode: QuranReaderMode.surah,
      currentSectionId: surahId,
      currentAyahNumber: startAyah,
      clearError: true,
    );

    _startNewSession(surahId, startAyah);

    try {
      final results = await Future.wait([
        _getSurahAyahsUsecase(surahId),
        _repository.getSurahById(surahId),
        _repository.getBookmarks(),
      ]);

      final ayahs = results[0] as List<AyahEntity>;
      final surah = results[1] as SurahEntity?;
      final bookmarks = results[2] as List<BookmarkEntity>;

      AyahEntity? initialAyahObj;
      for (final a in ayahs) {
        if (a.ayahNumber == startAyah) {
          initialAyahObj = a;
          break;
        }
      }
      initialAyahObj ??= ayahs.isNotEmpty ? ayahs.first : null;
      final initialPage = initialAyahObj?.page ?? surah?.startPage ?? 1;

      final bookmarkedAyahs = bookmarks
          .where((b) => b.surahId == surahId)
          .map((b) => b.ayahNumber)
          .toSet();

      final allBookmarkKeys = bookmarks
          .map((b) => '${b.surahId}:${b.ayahNumber}')
          .toSet();

      if (!mounted) return;
      state = state.copyWith(
        ayahs: ayahs,
        currentSurah: surah,
        currentPageNumber: initialPage,
        bookmarkedAyahNumbers: bookmarkedAyahs,
        bookmarkedKeys: allBookmarkKeys,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to open surah $surahId: $e',
      );
    }
  }

  Future<void> openPage(int pageNumber) async {
    state = state.copyWith(
      isLoading: true,
      mode: QuranReaderMode.page,
      currentSectionId: pageNumber,
      currentPageNumber: pageNumber,
      clearError: true,
    );

    try {
      final ayahs = await _getPageAyahsUsecase(pageNumber);
      final firstAyah = ayahs.isNotEmpty ? ayahs.first : null;
      final surahId = firstAyah?.surahId ?? 1;
      final ayahNumber = firstAyah?.ayahNumber ?? 1;

      _startNewSession(surahId, ayahNumber);

      final surah = await _repository.getSurahById(surahId);
      final bookmarks = await _repository.getBookmarks();

      final bookmarkedAyahs = bookmarks
          .where((b) => b.surahId == surahId)
          .map((b) => b.ayahNumber)
          .toSet();

      final allBookmarkKeys = bookmarks
          .map((b) => '${b.surahId}:${b.ayahNumber}')
          .toSet();

      if (!mounted) return;
      state = state.copyWith(
        currentAyahNumber: ayahNumber,
        currentPageNumber: pageNumber,
        ayahs: ayahs,
        currentSurah: surah,
        bookmarkedAyahNumbers: bookmarkedAyahs,
        bookmarkedKeys: allBookmarkKeys,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to open page $pageNumber: $e',
      );
    }
  }

  Future<void> openJuz(int juzNumber) async {
    state = state.copyWith(
      isLoading: true,
      mode: QuranReaderMode.juz,
      currentSectionId: juzNumber,
      clearError: true,
    );

    try {
      final ayahs = await _getJuzUsecase(juzNumber);
      final firstAyah = ayahs.isNotEmpty ? ayahs.first : null;
      final surahId = firstAyah?.surahId ?? 1;
      final ayahNumber = firstAyah?.ayahNumber ?? 1;
      final initialPage = firstAyah?.page ?? 1;

      _startNewSession(surahId, ayahNumber);

      final surah = await _repository.getSurahById(surahId);
      final bookmarks = await _repository.getBookmarks();

      final bookmarkedAyahs = bookmarks
          .where((b) => b.surahId == surahId)
          .map((b) => b.ayahNumber)
          .toSet();

      final allBookmarkKeys = bookmarks
          .map((b) => '${b.surahId}:${b.ayahNumber}')
          .toSet();

      if (!mounted) return;
      state = state.copyWith(
        currentAyahNumber: ayahNumber,
        currentPageNumber: initialPage,
        ayahs: ayahs,
        currentSurah: surah,
        bookmarkedAyahNumbers: bookmarkedAyahs,
        bookmarkedKeys: allBookmarkKeys,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to open juz $juzNumber: $e',
      );
    }
  }

  void jumpTo(int ayahNumber) {
    state = state.copyWith(currentAyahNumber: ayahNumber);
    _readAyahsInSession.add(ayahNumber);
    if (ayahNumber > _sessionMaxAyah) {
      _sessionMaxAyah = ayahNumber;
    }
  }

  Future<void> nextSection() async {
    switch (state.mode) {
      case QuranReaderMode.surah:
        if (state.currentSectionId < 114) {
          await openSurah(state.currentSectionId + 1);
        }
        break;
      case QuranReaderMode.page:
        if (state.currentSectionId < 604) {
          await openPage(state.currentSectionId + 1);
        }
        break;
      case QuranReaderMode.juz:
        if (state.currentSectionId < 30) {
          await openJuz(state.currentSectionId + 1);
        }
        break;
    }
  }

  Future<void> previousSection() async {
    switch (state.mode) {
      case QuranReaderMode.surah:
        if (state.currentSectionId > 1) {
          await openSurah(state.currentSectionId - 1);
        }
        break;
      case QuranReaderMode.page:
        if (state.currentSectionId > 1) {
          await openPage(state.currentSectionId - 1);
        }
        break;
      case QuranReaderMode.juz:
        if (state.currentSectionId > 1) {
          await openJuz(state.currentSectionId - 1);
        }
        break;
    }
  }

  void onAyahVisible(int surahId, int ayahNumber) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      state = state.copyWith(currentAyahNumber: ayahNumber);
      _readAyahsInSession.add(ayahNumber);
      _readAyahsBySurah.putIfAbsent(surahId, () => {}).add(ayahNumber);
      if (ayahNumber > _sessionMaxAyah) {
        _sessionMaxAyah = ayahNumber;
      }
    });
  }

  void onPageChanged(int pageNumber, {AyahEntity? firstAyah, AyahEntity? lastAyah}) {
    state = state.copyWith(currentPageNumber: pageNumber);
    if (firstAyah != null) {
      onAyahVisible(firstAyah.surahId, firstAyah.ayahNumber);
    }
    if (lastAyah != null) {
      _readAyahsInSession.add(lastAyah.ayahNumber);
      _readAyahsBySurah.putIfAbsent(lastAyah.surahId, () => {}).add(lastAyah.ayahNumber);
      if (lastAyah.ayahNumber > _sessionMaxAyah) {
        _sessionMaxAyah = lastAyah.ayahNumber;
      }
    }
  }

  Future<void> setViewMode(ReaderViewMode mode) async {
    // MUSHAF-DISABLED: Guard against switching to mushafPage mode
    if (mode == ReaderViewMode.mushafPage) return;
    if (state.viewMode == mode) return;

    _preferenceService?.setQuranReaderViewMode(mode.name);
    final newSettings = state.settings.copyWith(viewMode: mode);

    /*
    // MUSHAF-DISABLED: Mushaf mode switching logic temporarily disabled
    if (mode == ReaderViewMode.mushafPage) {
      // Switching to Mushaf mode: ensure currentPageNumber points to current ayah's page
      int targetPage = state.currentPage;
      if (state.currentAyah == null) {
        final surahId = state.currentSurah?.id ?? (state.ayahs.isNotEmpty ? state.ayahs.first.surahId : state.currentSectionId);
        final dbPage = await _repository.getPageForAyah(surahId, state.currentAyahNumber);
        if (dbPage != null) targetPage = dbPage;
      }
      state = state.copyWith(
        viewMode: mode,
        settings: newSettings,
        currentPageNumber: targetPage,
      );
    } else {
    */
      // Switching to Ayah List mode: preserve the ayah from the mushaf page
      int targetAyah = state.currentAyahNumber;
      if (state.mode == QuranReaderMode.surah) {
        // If currentAyah is not on the currentPageNumber, load page's ayahs to find top ayah
        if (state.currentAyah?.page != state.currentPageNumber) {
          final pageAyahs = await _repository.getAyahsByPage(state.currentPageNumber);
          if (pageAyahs.isNotEmpty) {
            final pageFirst = pageAyahs.first;
            if (pageFirst.surahId != state.currentSectionId) {
              await openSurah(pageFirst.surahId, initialAyah: pageFirst.ayahNumber);
              targetAyah = pageFirst.ayahNumber;
            } else {
              targetAyah = pageFirst.ayahNumber;
              jumpTo(targetAyah);
            }
          }
        }
      } else if (state.mode == QuranReaderMode.page) {
        if (state.currentSectionId != state.currentPageNumber) {
          await openPage(state.currentPageNumber);
        }
      }
      state = state.copyWith(
        viewMode: mode,
        settings: newSettings,
        currentAyahNumber: targetAyah,
      );
    // } // MUSHAF-DISABLED: end of commented mode switch block
  }

  void setFontSize(double size) {
    final clamped = size.clamp(20.0, 44.0);
    _preferenceService?.setQuranReaderFontSize(clamped);
    state = state.copyWith(
      settings: state.settings.copyWith(arabicFontSize: clamped),
    );
  }

  void setShowTranslation(bool show) {
    _preferenceService?.setQuranReaderShowTranslation(show);
    state = state.copyWith(
      settings: state.settings.copyWith(showTranslation: show),
    );
  }

  void resetSettings() {
    const defaultSettings = ReaderSettings();
    _preferenceService?.setQuranReaderViewMode(defaultSettings.viewMode.name);
    _preferenceService?.setQuranReaderFontSize(defaultSettings.arabicFontSize);
    _preferenceService?.setQuranReaderShowTranslation(defaultSettings.showTranslation);
    state = state.copyWith(
      viewMode: defaultSettings.viewMode,
      settings: defaultSettings,
    );
  }

  Future<void> toggleBookmark(AyahEntity ayah) async {
    final isCurrentlyBookmarked = state.isAyahBookmarked(ayah.surahId, ayah.ayahNumber);
    final updatedNumbers = Set<int>.from(state.bookmarkedAyahNumbers);
    final updatedKeys = Set<String>.from(state.bookmarkedKeys);
    final key = '${ayah.surahId}:${ayah.ayahNumber}';

    if (isCurrentlyBookmarked) {
      if (state.currentSurah?.id == ayah.surahId) {
        updatedNumbers.remove(ayah.ayahNumber);
      }
      updatedKeys.remove(key);
      state = state.copyWith(
        bookmarkedAyahNumbers: updatedNumbers,
        bookmarkedKeys: updatedKeys,
      );
      try {
        await _removeBookmarkUsecase.byAyah(ayah.surahId, ayah.ayahNumber);
      } catch (e) {
        // Rollback
        if (state.currentSurah?.id == ayah.surahId) {
          updatedNumbers.add(ayah.ayahNumber);
        }
        updatedKeys.add(key);
        state = state.copyWith(
          bookmarkedAyahNumbers: updatedNumbers,
          bookmarkedKeys: updatedKeys,
          errorMessage: 'Failed to remove bookmark: $e',
        );
      }
    } else {
      if (state.currentSurah?.id == ayah.surahId) {
        updatedNumbers.add(ayah.ayahNumber);
      }
      updatedKeys.add(key);
      state = state.copyWith(
        bookmarkedAyahNumbers: updatedNumbers,
        bookmarkedKeys: updatedKeys,
      );
      try {
        final newBookmark = BookmarkEntity(
          id: '${ayah.surahId}_${ayah.ayahNumber}_${DateTime.now().millisecondsSinceEpoch}',
          surahId: ayah.surahId,
          ayahNumber: ayah.ayahNumber,
          page: ayah.page,
          createdAt: DateTime.now(),
        );
        await _addBookmarkUsecase(newBookmark);
      } catch (e) {
        // Rollback
        if (state.currentSurah?.id == ayah.surahId) {
          updatedNumbers.remove(ayah.ayahNumber);
        }
        updatedKeys.remove(key);
        state = state.copyWith(
          bookmarkedAyahNumbers: updatedNumbers,
          bookmarkedKeys: updatedKeys,
          errorMessage: 'Failed to add bookmark: $e',
        );
      }
    }
  }

  Future<void> endSession() async {
    if (_sessionEnded || _sessionStartTime == null) return;
    _sessionEnded = true;

    final endTime = DateTime.now();
    final durationSeconds = endTime.difference(_sessionStartTime!).inSeconds;

    if (_readAyahsBySurah.length > 1) {
      final segments = <ReadingSessionEntity>[];
      final totalAyahs = _readAyahsBySurah.values.fold<int>(0, (sum, set) => sum + set.length);
      int segIndex = 0;
      for (final entry in _readAyahsBySurah.entries) {
        final surahId = entry.key;
        final ayahSet = entry.value;
        if (ayahSet.isEmpty) continue;
        final sortedAyahs = ayahSet.toList()..sort();
        final segDuration = totalAyahs > 0
            ? ((ayahSet.length / totalAyahs) * durationSeconds).round()
            : (durationSeconds ~/ _readAyahsBySurah.length);

        segments.add(
          ReadingSessionEntity(
            id: 'session_${_sessionStartTime!.millisecondsSinceEpoch}_seg_$segIndex',
            startedAt: _sessionStartTime!,
            endedAt: endTime,
            surahId: surahId,
            startAyah: sortedAyahs.first,
            endAyah: sortedAyahs.last,
            ayahsRead: ayahSet.length,
            durationSeconds: segDuration < 3 ? 3 : segDuration,
          ),
        );
        segIndex++;
      }

      try {
        await _recordReadingSessionUsecase.recordSegments(segments);
      } catch (e) {
        state = state.copyWith(
          errorMessage: 'Failed to record reading session segments: $e',
        );
      }
    } else {
      final ayahsRead = _readAyahsInSession.length;
      final session = ReadingSessionEntity(
        id: 'session_${_sessionStartTime!.millisecondsSinceEpoch}',
        startedAt: _sessionStartTime!,
        endedAt: endTime,
        surahId: state.currentSurah?.id ?? state.currentSectionId,
        startAyah: _sessionStartAyah,
        endAyah: _sessionMaxAyah,
        ayahsRead: ayahsRead,
        durationSeconds: durationSeconds,
      );

      try {
        await _recordReadingSessionUsecase(session);
      } catch (e) {
        state = state.copyWith(
          errorMessage: 'Failed to record reading session: $e',
        );
      }
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    endSession();
    super.dispose();
  }
}
