import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/zikr_history_entity.dart';
import '../../domain/repositories/zikr_repository.dart';

class ZikrHistoryState {
  final List<ZikrHistoryEntity> allHistory;
  final List<ZikrHistoryEntity> filteredHistory;
  final String? selectedFilter;
  final bool isLoading;

  const ZikrHistoryState({
    this.allHistory = const [],
    this.filteredHistory = const [],
    this.selectedFilter = 'All',
    this.isLoading = false,
  });

  /// Groups entries by date header: "Today, 2 May 2025", "Yesterday, 1 May 2025", or "30 April 2025"
  Map<String, List<ZikrHistoryEntity>> get groupedHistory {
    final map = <String, List<ZikrHistoryEntity>>{};
    final now = DateTime.now();
    final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final yesterday = now.subtract(const Duration(days: 1));
    final yesterdayStr = '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';

    const monthNames = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];

    for (final item in filteredHistory) {
      String groupKey;
      if (item.date == todayStr) {
        groupKey = 'Today, ${now.day} ${monthNames[now.month - 1]} ${now.year}';
      } else if (item.date == yesterdayStr) {
        groupKey = 'Yesterday, ${yesterday.day} ${monthNames[yesterday.month - 1]} ${yesterday.year}';
      } else {
        groupKey = '${item.timestamp.day} ${monthNames[item.timestamp.month - 1]} ${item.timestamp.year}';
      }

      if (!map.containsKey(groupKey)) {
        map[groupKey] = [];
      }
      map[groupKey]!.add(item);
    }
    return map;
  }

  ZikrHistoryState copyWith({
    List<ZikrHistoryEntity>? allHistory,
    List<ZikrHistoryEntity>? filteredHistory,
    String? selectedFilter,
    bool? isLoading,
  }) {
    return ZikrHistoryState(
      allHistory: allHistory ?? this.allHistory,
      filteredHistory: filteredHistory ?? this.filteredHistory,
      selectedFilter: selectedFilter ?? this.selectedFilter,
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
      final items = await _repository.getAllHistory();
      final filtered = _applyFilter(items, state.selectedFilter);
      state = state.copyWith(
        allHistory: items,
        filteredHistory: filtered,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  void setFilter(String? filter) {
    final filtered = _applyFilter(state.allHistory, filter);
    state = state.copyWith(selectedFilter: filter, filteredHistory: filtered);
  }

  List<ZikrHistoryEntity> _applyFilter(List<ZikrHistoryEntity> items, String? filter) {
    if (filter == null || filter == 'All') return items;
    if (filter == 'Today') {
      final now = DateTime.now();
      final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      return items.where((h) => h.date == todayStr).toList();
    }
    if (filter == 'Yesterday') {
      final yest = DateTime.now().subtract(const Duration(days: 1));
      final yestStr = '${yest.year}-${yest.month.toString().padLeft(2, '0')}-${yest.day.toString().padLeft(2, '0')}';
      return items.where((h) => h.date == yestStr).toList();
    }
    return items.where((h) => h.title.toLowerCase().contains(filter.toLowerCase()) || h.zikrId == filter).toList();
  }
}
