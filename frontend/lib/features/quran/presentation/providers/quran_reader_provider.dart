import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

class QuranReaderState {
  final QuranReaderMode mode;
  final int currentSectionId; // surahId (1..114), pageNumber (1..604), or juzNumber (1..30)
  final int currentAyahNumber;
  final List<AyahEntity> ayahs;
  final SurahEntity? currentSurah;
  final Set<int> bookmarkedAyahNumbers;
  final bool isLoading;
  final String? errorMessage;

  const QuranReaderState({
    this.mode = QuranReaderMode.surah,
    this.currentSectionId = 1,
    this.currentAyahNumber = 1,
    this.ayahs = const [],
    this.currentSurah,
    this.bookmarkedAyahNumbers = const {},
    this.isLoading = false,
    this.errorMessage,
  });

  QuranReaderState copyWith({
    QuranReaderMode? mode,
    int? currentSectionId,
    int? currentAyahNumber,
    List<AyahEntity>? ayahs,
    SurahEntity? currentSurah,
    Set<int>? bookmarkedAyahNumbers,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return QuranReaderState(
      mode: mode ?? this.mode,
      currentSectionId: currentSectionId ?? this.currentSectionId,
      currentAyahNumber: currentAyahNumber ?? this.currentAyahNumber,
      ayahs: ayahs ?? this.ayahs,
      currentSurah: currentSurah ?? this.currentSurah,
      bookmarkedAyahNumbers: bookmarkedAyahNumbers ?? this.bookmarkedAyahNumbers,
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

  // Session tracking fields
  DateTime? _sessionStartTime;
  int _sessionStartAyah = 1;
  int _sessionMaxAyah = 1;
  final Set<int> _readAyahsInSession = {};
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
  })  : _repository = repository,
        _getSurahAyahsUsecase = getSurahAyahsUsecase,
        _getPageAyahsUsecase = getPageAyahsUsecase,
        _getJuzUsecase = getJuzUsecase,
        _addBookmarkUsecase = addBookmarkUsecase,
        _removeBookmarkUsecase = removeBookmarkUsecase,
        _recordReadingSessionUsecase = recordReadingSessionUsecase,
        super(const QuranReaderState());

  void _startNewSession(int surahId, int startAyah) {
    _sessionStartTime = DateTime.now();
    _sessionStartAyah = startAyah;
    _sessionMaxAyah = startAyah;
    _readAyahsInSession.clear();
    _readAyahsInSession.add(startAyah);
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

      final bookmarkedAyahs = bookmarks
          .where((b) => b.surahId == surahId)
          .map((b) => b.ayahNumber)
          .toSet();

      if (!mounted) return;
      state = state.copyWith(
        ayahs: ayahs,
        currentSurah: surah,
        bookmarkedAyahNumbers: bookmarkedAyahs,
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

      if (!mounted) return;
      state = state.copyWith(
        currentAyahNumber: ayahNumber,
        ayahs: ayahs,
        currentSurah: surah,
        bookmarkedAyahNumbers: bookmarkedAyahs,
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

      _startNewSession(surahId, ayahNumber);

      final surah = await _repository.getSurahById(surahId);
      final bookmarks = await _repository.getBookmarks();

      final bookmarkedAyahs = bookmarks
          .where((b) => b.surahId == surahId)
          .map((b) => b.ayahNumber)
          .toSet();

      if (!mounted) return;
      state = state.copyWith(
        currentAyahNumber: ayahNumber,
        ayahs: ayahs,
        currentSurah: surah,
        bookmarkedAyahNumbers: bookmarkedAyahs,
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
      if (ayahNumber > _sessionMaxAyah) {
        _sessionMaxAyah = ayahNumber;
      }
    });
  }

  Future<void> toggleBookmark(AyahEntity ayah) async {
    final isCurrentlyBookmarked = state.bookmarkedAyahNumbers.contains(ayah.ayahNumber);
    final updatedSet = Set<int>.from(state.bookmarkedAyahNumbers);

    if (isCurrentlyBookmarked) {
      updatedSet.remove(ayah.ayahNumber);
      state = state.copyWith(bookmarkedAyahNumbers: updatedSet);
      try {
        await _removeBookmarkUsecase.byAyah(ayah.surahId, ayah.ayahNumber);
      } catch (e) {
        // Rollback
        updatedSet.add(ayah.ayahNumber);
        state = state.copyWith(
          bookmarkedAyahNumbers: updatedSet,
          errorMessage: 'Failed to remove bookmark: $e',
        );
      }
    } else {
      updatedSet.add(ayah.ayahNumber);
      state = state.copyWith(bookmarkedAyahNumbers: updatedSet);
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
        updatedSet.remove(ayah.ayahNumber);
        state = state.copyWith(
          bookmarkedAyahNumbers: updatedSet,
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

  @override
  void dispose() {
    _debounceTimer?.cancel();
    endSession();
    super.dispose();
  }
}
