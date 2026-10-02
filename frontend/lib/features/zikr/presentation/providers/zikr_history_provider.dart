import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/zikr_history_entity.dart';
import '../../domain/repositories/zikr_repository.dart';

class ZikrHistoryState {
  final List<ZikrHistoryEntity> historyItems;
  final bool isLoading;

  const ZikrHistoryState({
    this.historyItems = const [],
    this.isLoading = false,
  });

  ZikrHistoryState copyWith({
    List<ZikrHistoryEntity>? historyItems,
    bool? isLoading,
  }) {
    return ZikrHistoryState(
      historyItems: historyItems ?? this.historyItems,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ZikrHistoryNotifier extends StateNotifier<ZikrHistoryState> {
  final ZikrRepository _repository;

  ZikrHistoryNotifier(this._repository) : super(const ZikrHistoryState()) {
    loadHistory();
  }

  Future<void> loadHistory() async {
    state = state.copyWith(isLoading: true);
    try {
      final items = await _repository.getHistory();
      state = state.copyWith(historyItems: items, isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }
}
