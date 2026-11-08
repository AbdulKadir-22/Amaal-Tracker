import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../domain/entities/dua_entity.dart';
import '../../domain/repositories/dua_repository.dart';
import 'dua_provider.dart';

class DuaDetailArg {
  final String duaId;
  final List<DuaEntity> siblingList;

  const DuaDetailArg({
    required this.duaId,
    required this.siblingList,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DuaDetailArg &&
          runtimeType == other.runtimeType &&
          duaId == other.duaId &&
          listEquals(siblingList, other.siblingList);

  @override
  int get hashCode => Object.hash(duaId, Object.hashAll(siblingList));
}

class DuaDetailState {
  final DuaEntity dua;
  final int currentIndex;
  final List<DuaEntity> siblingList;
  final int recitationStreak;
  final DateTime? lastRecitedAt;
  final bool isBookmarked;
  final bool isFavorited;
  final int recitationCount;
  final bool isLoading;
  final String? error;

  const DuaDetailState({
    required this.dua,
    required this.currentIndex,
    required this.siblingList,
    this.recitationStreak = 0,
    this.lastRecitedAt,
    this.isBookmarked = false,
    this.isFavorited = false,
    this.recitationCount = 0,
    this.isLoading = false,
    this.error,
  });

  bool get hasPrevious => currentIndex > 0;
  bool get hasNext => currentIndex >= 0 && currentIndex < siblingList.length - 1;

  DuaDetailState copyWith({
    DuaEntity? dua,
    int? currentIndex,
    List<DuaEntity>? siblingList,
    int? recitationStreak,
    DateTime? lastRecitedAt,
    bool? isBookmarked,
    bool? isFavorited,
    int? recitationCount,
    bool? isLoading,
    String? error,
  }) {
    return DuaDetailState(
      dua: dua ?? this.dua,
      currentIndex: currentIndex ?? this.currentIndex,
      siblingList: siblingList ?? this.siblingList,
      recitationStreak: recitationStreak ?? this.recitationStreak,
      lastRecitedAt: lastRecitedAt ?? this.lastRecitedAt,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isFavorited: isFavorited ?? this.isFavorited,
      recitationCount: recitationCount ?? this.recitationCount,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class DuaDetailNotifier extends StateNotifier<DuaDetailState> {
  final DuaRepository _repository;
  final Ref _ref;

  DuaDetailNotifier({
    required DuaRepository repository,
    required Ref ref,
    required DuaEntity initialDua,
    required int initialIndex,
    required List<DuaEntity> siblingList,
  })  : _repository = repository,
        _ref = ref,
        super(DuaDetailState(
          dua: initialDua,
          currentIndex: initialIndex,
          siblingList: siblingList,
        )) {
    loadDetails();
  }

  Future<void> loadDetails() async {
    if (!mounted) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final streak = await _repository.getRecitationStreak(state.dua.id, isCustom: state.dua.isCustom);
      final lastRecited = await _repository.getLastRecitedAt(state.dua.id, isCustom: state.dua.isCustom);

      final bookmarkedList = await _repository.getBookmarkedDuas();
      final favoriteList = await _repository.getFavoriteDuas();

      final isBookmarked = bookmarkedList.any((d) => d.id == state.dua.id);
      final isFavorited = favoriteList.any((d) => d.id == state.dua.id);

      if (!mounted) return;
      state = state.copyWith(
        recitationStreak: streak,
        lastRecitedAt: lastRecited,
        isBookmarked: isBookmarked,
        isFavorited: isFavorited,
        isLoading: false,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> recordRecitation() async {
    final updatedCount = state.recitationCount + 1;
    final now = DateTime.now();
    state = state.copyWith(
      recitationCount: updatedCount,
      lastRecitedAt: now,
    );

    try {
      await _repository.recordDuaRecitation(state.dua.id, isCustom: state.dua.isCustom);
      final updatedStreak = await _repository.getRecitationStreak(state.dua.id, isCustom: state.dua.isCustom);
      state = state.copyWith(recitationStreak: updatedStreak);

      // Refresh global recently read list
      _ref.read(duaNotifierProvider.notifier).refreshRecentlyRead();
    } catch (_) {}
  }

  Future<void> toggleBookmark() async {
    final nextState = !state.isBookmarked;
    state = state.copyWith(isBookmarked: nextState);

    // Sync with global provider
    _ref.read(duaNotifierProvider.notifier).toggleBookmark(state.dua.id);
  }

  Future<void> toggleFavorite() async {
    final nextState = !state.isFavorited;
    state = state.copyWith(isFavorited: nextState);

    // Sync with global provider
    _ref.read(duaNotifierProvider.notifier).toggleFavorite(state.dua.id);
  }

  void goToPrevious() {
    if (!state.hasPrevious) return;
    final newIndex = state.currentIndex - 1;
    final newDua = state.siblingList[newIndex];

    state = state.copyWith(
      dua: newDua,
      currentIndex: newIndex,
      recitationCount: 0,
    );
    loadDetails();
  }

  void goToNext() {
    if (!state.hasNext) return;
    final newIndex = state.currentIndex + 1;
    final newDua = state.siblingList[newIndex];

    state = state.copyWith(
      dua: newDua,
      currentIndex: newIndex,
      recitationCount: 0,
    );
    loadDetails();
  }
}

final duaDetailNotifierProvider = StateNotifierProvider.family<
    DuaDetailNotifier, DuaDetailState, DuaDetailArg>((ref, arg) {
  final repository = ref.watch(duaRepositoryProvider);
  final globalState = ref.watch(duaNotifierProvider);

  // Find initial dua either in sibling list or in globalState lists (duas + customDuas)
  DuaEntity dua;
  int initialIndex = -1;

  if (arg.siblingList.isNotEmpty) {
    initialIndex = arg.siblingList.indexWhere((d) => d.id == arg.duaId);
  }

  if (initialIndex != -1) {
    dua = arg.siblingList[initialIndex];
  } else {
    final allGlobalDuas = [
      ...globalState.duas,
      ...globalState.customDuas.map((c) => c.toDuaEntity()),
    ];
    final foundIndex = allGlobalDuas.indexWhere((d) => d.id == arg.duaId);
    if (foundIndex != -1) {
      dua = allGlobalDuas[foundIndex];
    } else if (arg.siblingList.isNotEmpty) {
      dua = arg.siblingList.first;
    } else {
      dua = const DuaEntity(
        id: '',
        categoryId: 'cat_1',
        title: 'Dua',
        arabicText: '',
        translation: '',
      );
    }
  }

  final effectiveList = arg.siblingList.isNotEmpty ? arg.siblingList : [dua];
  final finalIndex = effectiveList.indexWhere((d) => d.id == dua.id);

  return DuaDetailNotifier(
    repository: repository,
    ref: ref,
    initialDua: dua,
    initialIndex: finalIndex >= 0 ? finalIndex : 0,
    siblingList: effectiveList,
  );
});
