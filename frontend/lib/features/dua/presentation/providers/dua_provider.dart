import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/providers.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/dua_entity.dart';
import '../../domain/repositories/dua_repository.dart';

import '../../domain/entities/custom_dua_entity.dart';

enum DuaSortOption {
  popular,
  title,
  category,
}

enum MyDuaTab {
  bookmarks,
  favorites,
  custom,
}

extension DuaSortOptionExtension on DuaSortOption {
  String get displayName {
    switch (this) {
      case DuaSortOption.popular:
        return 'Popular';
      case DuaSortOption.title:
        return 'Alphabetical';
      case DuaSortOption.category:
        return 'Category';
    }
  }
}

class DuaState {
  final List<DuaEntity> duas;
  final List<CategoryEntity> categories;
  final String searchQuery;
  final CategoryEntity? selectedCategory;
  final DuaSortOption sortOption;
  final bool isLoading;
  final String? error;
  final Set<int> bookmarkedIds;
  final Set<int> favoriteIds;
  final List<DuaEntity> recentlyRead;
  final MyDuaTab activeTab;
  final List<DuaEntity> bookmarkedDuas;
  final List<DuaEntity> favoriteDuas;
  final List<CustomDuaEntity> customDuas;

  const DuaState({
    this.duas = const [],
    this.categories = const [],
    this.searchQuery = '',
    this.selectedCategory,
    this.sortOption = DuaSortOption.popular,
    this.isLoading = false,
    this.error,
    this.bookmarkedIds = const {},
    this.favoriteIds = const {},
    this.recentlyRead = const [],
    this.activeTab = MyDuaTab.bookmarks,
    this.bookmarkedDuas = const [],
    this.favoriteDuas = const [],
    this.customDuas = const [],
  });

  DuaState copyWith({
    List<DuaEntity>? duas,
    List<CategoryEntity>? categories,
    String? searchQuery,
    CategoryEntity? selectedCategory,
    bool clearCategory = false,
    DuaSortOption? sortOption,
    bool? isLoading,
    String? error,
    Set<int>? bookmarkedIds,
    Set<int>? favoriteIds,
    List<DuaEntity>? recentlyRead,
    MyDuaTab? activeTab,
    List<DuaEntity>? bookmarkedDuas,
    List<DuaEntity>? favoriteDuas,
    List<CustomDuaEntity>? customDuas,
  }) {
    return DuaState(
      duas: duas ?? this.duas,
      categories: categories ?? this.categories,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      sortOption: sortOption ?? this.sortOption,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      bookmarkedIds: bookmarkedIds ?? this.bookmarkedIds,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      recentlyRead: recentlyRead ?? this.recentlyRead,
      activeTab: activeTab ?? this.activeTab,
      bookmarkedDuas: bookmarkedDuas ?? this.bookmarkedDuas,
      favoriteDuas: favoriteDuas ?? this.favoriteDuas,
      customDuas: customDuas ?? this.customDuas,
    );
  }

  /// Categories with dynamically computed duaCount including custom duas
  List<CategoryEntity> get computedCategories {
    return categories.map((cat) {
      final int count = duas.where((d) => d.categoryId == cat.id).length +
          customDuas.where((c) => c.categoryId == cat.id).length;
      return CategoryEntity(
        id: cat.id,
        name: cat.name,
        iconKey: cat.iconKey,
        isPopular: cat.isPopular,
        duaCount: count,
      );
    }).toList();
  }

  /// Popular Categories flagged with `isPopular == true`
  List<CategoryEntity> get popularCategories {
    return computedCategories.where((c) => c.isPopular).toList();
  }

  /// In-memory filtered & sorted duas
  List<DuaEntity> get filteredDuas {
    final allDuas = [
      ...duas,
      ...customDuas.map((c) => c.toDuaEntity()),
    ];
    List<DuaEntity> result = List.from(allDuas);

    // Filter by selected category
    if (selectedCategory != null) {
      result = result.where((d) => d.categoryId == selectedCategory!.id).toList();
    }

    // Filter by search query
    final query = searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result.where((d) {
        final titleMatch = d.title.toLowerCase().contains(query);
        final translationMatch = d.translation.toLowerCase().contains(query);
        final transliterationMatch =
            d.transliteration != null && d.transliteration!.toLowerCase().contains(query);
        final arabicMatch = d.arabicText.contains(query);
        final refMatch = d.reference != null && d.reference!.toLowerCase().contains(query);

        // Also match category name if available
        final category = categories.cast<CategoryEntity?>().firstWhere(
              (c) => c?.id == d.categoryId,
              orElse: () => null,
            );
        final categoryMatch = category != null && category.name.toLowerCase().contains(query);

        return titleMatch ||
            translationMatch ||
            transliterationMatch ||
            arabicMatch ||
            refMatch ||
            categoryMatch;
      }).toList();
    }

    // Apply sort option
    switch (sortOption) {
      case DuaSortOption.popular:
        // Keep default database sort order (or sort by category popular)
        break;
      case DuaSortOption.title:
        result.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
      case DuaSortOption.category:
        result.sort((a, b) => a.categoryId.compareTo(b.categoryId));
        break;
    }

    return result;
  }
}

class DuaNotifier extends StateNotifier<DuaState> {
  final DuaRepository _repository;
  Timer? _debounceTimer;

  DuaNotifier(this._repository) : super(const DuaState()) {
    loadData();
  }

  Future<void> loadData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final categories = await _repository.getCategories();
      final duas = await _repository.getDuas();
      final bookmarkedList = await _repository.getBookmarkedDuas();
      final favoriteList = await _repository.getFavoriteDuas();
      final customList = await _repository.getCustomDuas();
      final recentlyRead = await _repository.getRecentlyRead(limit: 3);

      final bookmarkedIds = bookmarkedList.map((d) => d.id).toSet();
      final favoriteIds = favoriteList.map((d) => d.id).toSet();

      state = state.copyWith(
        categories: categories,
        duas: duas,
        bookmarkedIds: bookmarkedIds,
        favoriteIds: favoriteIds,
        bookmarkedDuas: bookmarkedList,
        favoriteDuas: favoriteList,
        customDuas: customList,
        recentlyRead: recentlyRead,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void setActiveTab(MyDuaTab tab) {
    state = state.copyWith(activeTab: tab);
  }

  Future<void> loadMyDuas() async {
    try {
      final bookmarkedList = await _repository.getBookmarkedDuas();
      final favoriteList = await _repository.getFavoriteDuas();
      final customList = await _repository.getCustomDuas();

      final bookmarkedIds = bookmarkedList.map((d) => d.id).toSet();
      final favoriteIds = favoriteList.map((d) => d.id).toSet();

      state = state.copyWith(
        bookmarkedIds: bookmarkedIds,
        favoriteIds: favoriteIds,
        bookmarkedDuas: bookmarkedList,
        favoriteDuas: favoriteList,
        customDuas: customList,
      );
    } catch (_) {}
  }

  Future<void> deleteCustomDua(int id) async {
    try {
      await _repository.deleteCustomDua(id);
      await loadMyDuas();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void updateSearchQuery(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      state = state.copyWith(searchQuery: query);
    });
  }

  void selectCategory(CategoryEntity? category) {
    if (category == null) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(selectedCategory: category);
    }
  }

  void updateSortOption(DuaSortOption option) {
    state = state.copyWith(sortOption: option);
  }

  Future<void> toggleBookmark(int duaId) async {
    final currentBookmarks = Set<int>.from(state.bookmarkedIds);
    final isCurrentlyBookmarked = currentBookmarks.contains(duaId);

    if (isCurrentlyBookmarked) {
      currentBookmarks.remove(duaId);
    } else {
      currentBookmarks.add(duaId);
    }

    state = state.copyWith(bookmarkedIds: currentBookmarks);

    try {
      await _repository.toggleBookmark(duaId);
      await loadMyDuas();
    } catch (e) {
      // Revert on error
      if (isCurrentlyBookmarked) {
        currentBookmarks.add(duaId);
      } else {
        currentBookmarks.remove(duaId);
      }
      state = state.copyWith(bookmarkedIds: currentBookmarks);
    }
  }

  Future<void> toggleFavorite(int duaId) async {
    final currentFavorites = Set<int>.from(state.favoriteIds);
    final isCurrentlyFavorited = currentFavorites.contains(duaId);

    if (isCurrentlyFavorited) {
      currentFavorites.remove(duaId);
    } else {
      currentFavorites.add(duaId);
    }

    state = state.copyWith(favoriteIds: currentFavorites);

    try {
      await _repository.toggleFavorite(duaId);
      await loadMyDuas();
    } catch (e) {
      // Revert on error
      if (isCurrentlyFavorited) {
        currentFavorites.add(duaId);
      } else {
        currentFavorites.remove(duaId);
      }
      state = state.copyWith(favoriteIds: currentFavorites);
    }
  }

  Future<void> refreshRecentlyRead() async {
    try {
      final recentlyRead = await _repository.getRecentlyRead(limit: 3);
      state = state.copyWith(recentlyRead: recentlyRead);
    } catch (_) {}
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

final duaNotifierProvider = StateNotifierProvider<DuaNotifier, DuaState>((ref) {
  final repository = ref.watch(duaRepositoryProvider);
  return DuaNotifier(repository);
});
