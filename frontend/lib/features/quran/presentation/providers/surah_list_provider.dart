import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/juz_entity.dart';
import '../../domain/entities/surah_entity.dart';
import '../../domain/usecases/get_juz_usecase.dart';
import '../../domain/usecases/get_surahs_usecase.dart';

enum SurahListViewMode {
  surah,
  juz,
}

class SurahListState {
  final List<SurahEntity> allSurahs;
  final List<SurahEntity> filteredSurahs;
  final List<JuzEntity> juzList;
  final String query;
  final SurahListViewMode viewMode;
  final bool isLoading;
  final String? errorMessage;

  const SurahListState({
    this.allSurahs = const [],
    this.filteredSurahs = const [],
    this.juzList = const [],
    this.query = '',
    this.viewMode = SurahListViewMode.surah,
    this.isLoading = false,
    this.errorMessage,
  });

  SurahListState copyWith({
    List<SurahEntity>? allSurahs,
    List<SurahEntity>? filteredSurahs,
    List<JuzEntity>? juzList,
    String? query,
    SurahListViewMode? viewMode,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SurahListState(
      allSurahs: allSurahs ?? this.allSurahs,
      filteredSurahs: filteredSurahs ?? this.filteredSurahs,
      juzList: juzList ?? this.juzList,
      query: query ?? this.query,
      viewMode: viewMode ?? this.viewMode,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  List<JuzEntity> get filteredJuzList {
    if (query.trim().isEmpty) return juzList;
    final trimmed = query.trim().toLowerCase();
    final numberQuery = int.tryParse(trimmed.replaceAll(RegExp(r'[^0-9]'), ''));

    return juzList.where((j) {
      if (numberQuery != null && j.id == numberQuery) return true;
      final startSurah = allSurahs.where((s) => s.id == j.startSurahId).firstOrNull;
      if (startSurah != null) {
        if (startSurah.nameEnglish.toLowerCase().contains(trimmed)) return true;
        if (startSurah.nameTransliteration.toLowerCase().contains(trimmed)) return true;
      }
      return false;
    }).toList();
  }
}

class SurahListNotifier extends StateNotifier<SurahListState> {
  final GetSurahsUsecase _getSurahsUsecase;
  final GetJuzUsecase _getJuzUsecase;

  SurahListNotifier({
    required GetSurahsUsecase getSurahsUsecase,
    required GetJuzUsecase getJuzUsecase,
  })  : _getSurahsUsecase = getSurahsUsecase,
        _getJuzUsecase = getJuzUsecase,
        super(const SurahListState()) {
    load();
  }

  static final RegExp _tashkeelRegex = RegExp(r'[\u0617-\u061A\u064B-\u0652\u0670\u06D6-\u06ED]');

  static String _stripDiacritics(String str) {
    return str.replaceAll(_tashkeelRegex, '');
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final results = await Future.wait([
        _getSurahsUsecase(),
        _getJuzUsecase.getJuzList(),
      ]);

      final surahs = results[0] as List<SurahEntity>;
      final juzList = results[1] as List<JuzEntity>;

      if (!mounted) return;
      state = state.copyWith(
        allSurahs: surahs,
        filteredSurahs: _filter(surahs, state.query),
        juzList: juzList,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load surah list: $e',
      );
    }
  }

  void setViewMode(SurahListViewMode mode) {
    if (state.viewMode != mode) {
      state = state.copyWith(viewMode: mode);
    }
  }

  void search(String query) {
    final filtered = _filter(state.allSurahs, query);
    state = state.copyWith(
      query: query,
      filteredSurahs: filtered,
    );
  }

  static String _normalizeLatin(String str) {
    return str
        .toLowerCase()
        .replaceAll(RegExp(r"[\s\-_'’`]"), '')
        .replaceAll(RegExp(r'^al'), '')
        .replaceAll('aa', 'a')
        .replaceAll('ee', 'i')
        .replaceAll('oo', 'u')
        .replaceAll(RegExp(r'h$'), '');
  }

  List<SurahEntity> _filter(List<SurahEntity> surahs, String query) {
    if (query.trim().isEmpty) return surahs;

    final trimmed = query.trim();
    final lower = trimmed.toLowerCase();
    final cleanArabicQuery = _stripDiacritics(trimmed);
    final normalizedLatinQuery = _normalizeLatin(trimmed);
    final numberQuery = int.tryParse(trimmed);

    return surahs.where((s) {
      if (numberQuery != null && s.id == numberQuery) return true;
      if (s.nameEnglish.toLowerCase().contains(lower)) return true;
      if (s.nameTransliteration.toLowerCase().contains(lower)) return true;
      if (normalizedLatinQuery.isNotEmpty &&
          _normalizeLatin(s.nameTransliteration).contains(normalizedLatinQuery)) {
        return true;
      }
      if (normalizedLatinQuery.isNotEmpty &&
          _normalizeLatin(s.nameEnglish).contains(normalizedLatinQuery)) {
        return true;
      }
      if (_stripDiacritics(s.nameArabic).contains(cleanArabicQuery)) return true;
      return false;
    }).toList();
  }
}
