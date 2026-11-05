import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/enums/notification_category.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../../../app/di/providers.dart';

class NotificationListState {
  final List<NotificationEntity> allNotifications;
  final List<NotificationEntity> filteredNotifications;
  final NotificationCategory? selectedCategory;
  final String searchQuery;
  final bool isLoading;

  const NotificationListState({
    this.allNotifications = const [],
    this.filteredNotifications = const [],
    this.selectedCategory,
    this.searchQuery = '',
    this.isLoading = false,
  });

  NotificationListState copyWith({
    List<NotificationEntity>? allNotifications,
    List<NotificationEntity>? filteredNotifications,
    NotificationCategory? Function()? selectedCategory,
    String? searchQuery,
    bool? isLoading,
  }) {
    return NotificationListState(
      allNotifications: allNotifications ?? this.allNotifications,
      filteredNotifications:
          filteredNotifications ?? this.filteredNotifications,
      selectedCategory: selectedCategory != null
          ? selectedCategory()
          : this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class NotificationListNotifier extends StateNotifier<NotificationListState> {
  final NotificationRepository _repository;
  final Ref _ref;

  NotificationListNotifier(this._repository, this._ref)
      : super(const NotificationListState()) {
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    state = state.copyWith(isLoading: true);
    try {
      final list = await _repository.getNotifications();
      state = state.copyWith(
        allNotifications: list,
        filteredNotifications: _filterList(list, state.selectedCategory, state.searchQuery),
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  void selectCategory(NotificationCategory? category) {
    state = state.copyWith(
      selectedCategory: () => category,
      filteredNotifications: _filterList(state.allNotifications, category, state.searchQuery),
    );
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(
      searchQuery: query,
      filteredNotifications: _filterList(state.allNotifications, state.selectedCategory, query),
    );
  }

  Future<void> markAsRead(String id) async {
    await _repository.markAsRead(id);
    _ref.read(unreadCountNotifierProvider.notifier).refresh();
    await loadNotifications();
  }

  Future<void> markAllAsRead() async {
    await _repository.markAllAsRead();
    _ref.read(unreadCountNotifierProvider.notifier).refresh();
    await loadNotifications();
  }

  Future<void> deleteNotification(String id) async {
    await _repository.deleteNotification(id);
    _ref.read(unreadCountNotifierProvider.notifier).refresh();
    await loadNotifications();
  }

  Future<void> undoDelete(NotificationEntity entity) async {
    await _repository.saveNotification(entity);
    _ref.read(unreadCountNotifierProvider.notifier).refresh();
    await loadNotifications();
  }

  List<NotificationEntity> _filterList(
    List<NotificationEntity> items,
    NotificationCategory? category,
    String query,
  ) {
    final lower = query.trim().toLowerCase();
    return items.where((item) {
      if (category != null && item.category != category) {
        return false;
      }
      if (lower.isNotEmpty) {
        final matchesTitle = item.title.toLowerCase().contains(lower);
        final matchesBody = item.body.toLowerCase().contains(lower);
        if (!matchesTitle && !matchesBody) return false;
      }
      return true;
    }).toList();
  }
}

final notificationListProvider =
    StateNotifierProvider<NotificationListNotifier, NotificationListState>((ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  return NotificationListNotifier(repo, ref);
});

class UnreadCountNotifier extends StateNotifier<int> {
  final NotificationRepository _repository;

  UnreadCountNotifier(this._repository) : super(0) {
    refresh();
  }

  Future<void> refresh() async {
    try {
      final count = await _repository.getUnreadCount();
      state = count;
    } catch (_) {}
  }
}

final unreadCountNotifierProvider =
    StateNotifierProvider<UnreadCountNotifier, int>((ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  return UnreadCountNotifier(repo);
});

final unreadCountProvider = Provider<int>((ref) {
  return ref.watch(unreadCountNotifierProvider);
});
