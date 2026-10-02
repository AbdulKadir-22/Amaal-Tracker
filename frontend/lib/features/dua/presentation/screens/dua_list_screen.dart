import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/enums/gender.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../domain/entities/category_entity.dart';
import '../providers/dua_provider.dart';
import '../widgets/dua_filter_bar.dart';
import '../widgets/dua_header.dart';
import '../widgets/dua_list_item.dart';
import '../widgets/dua_search_bar.dart';

class DuaListScreen extends ConsumerStatefulWidget {
  final CategoryEntity? category;
  final String? initialQuery;

  const DuaListScreen({
    super.key,
    this.category,
    this.initialQuery,
  });

  @override
  ConsumerState<DuaListScreen> createState() => _DuaListScreenState();
}

class _DuaListScreenState extends ConsumerState<DuaListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(duaNotifierProvider.notifier);
      if (widget.category != null) {
        notifier.selectCategory(widget.category);
      }
      if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
        notifier.updateSearchQuery(widget.initialQuery!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(duaNotifierProvider);
    final notifier = ref.read(duaNotifierProvider.notifier);
    final filteredDuas = state.filteredDuas;
    final homeState = ref.watch(homeStateProvider);

    // Mode-aware background
    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female && homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    final Color sheetColor = switch (bgMode) {
      HomeBackgroundMode.ramadan => AppColors.homeBackgroundRamadan,
      HomeBackgroundMode.menstrual => AppColors.homeBackgroundMenstrual,
      HomeBackgroundMode.defaultMode => RamadanColors.background,
    };

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // ── Mode-aware Header ──
          DuaHeader(
            mode: bgMode,
            title: widget.category?.name ?? 'Dua List',
            subtitle: 'Browse beautiful duas from different categories. 💚',
            showBackButton: true,
            actions: [
              InkWell(
                onTap: () => context.pushNamed(RouteNames.myDuas),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                  ),
                  child: const Icon(
                    Icons.bookmark_outline_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                  child: DuaSearchBar(
                    hintText: 'Search dua by title, keyword, Arabic or translation...',
                    initialValue: widget.initialQuery ?? state.searchQuery,
                    onChanged: (query) => notifier.updateSearchQuery(query),
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(left: 12.0, right: 12.0, bottom: 8.0),
                  child: DuaFilterBar(
                    categories: state.categories,
                    selectedCategory: state.selectedCategory,
                    onCategorySelected: (cat) => notifier.selectCategory(cat),
                  ),
                ),
              ],
            ),
          ),

          // ── Content Sheet ──
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: sheetColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                child: Column(
                  children: [
                    // Count & Sort Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total ${filteredDuas.length} Duas',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface,
                          ),
                        ),
                        PopupMenuButton<DuaSortOption>(
                          onSelected: (option) => notifier.updateSortOption(option),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Row(
                            children: [
                              Text(
                                'Sort: ${state.sortOption.displayName}',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryLight,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: AppColors.primaryLight,
                              ),
                            ],
                          ),
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: DuaSortOption.popular, child: Text('Popular')),
                            const PopupMenuItem(value: DuaSortOption.title, child: Text('Alphabetical')),
                            const PopupMenuItem(value: DuaSortOption.category, child: Text('Category')),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Dua List
                    Expanded(
                      child: state.isLoading
                          ? const Center(
                              child: CircularProgressIndicator(color: RamadanColors.primaryDark),
                            )
                          : filteredDuas.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.search_off_rounded,
                                        size: 48,
                                        color: AppColors.textMuted,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'No duas found',
                                        style: GoogleFonts.inter(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.onSurfaceMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: filteredDuas.length,
                                  itemBuilder: (context, index) {
                                    final dua = filteredDuas[index];
                                    final cat = state.categories.cast<CategoryEntity?>().firstWhere(
                                          (c) => c?.id == dua.categoryId,
                                          orElse: () => null,
                                        );
                                    return DuaListItem(
                                      dua: dua,
                                      categoryName: cat?.name,
                                      isBookmarked: state.bookmarkedIds.contains(dua.id),
                                      isFavorited: state.favoriteIds.contains(dua.id),
                                      onBookmarkTap: () => notifier.toggleBookmark(dua.id),
                                      onFavoriteTap: () => notifier.toggleFavorite(dua.id),
                                      onTap: () {
                                        context.pushNamed(
                                          RouteNames.duaDetail,
                                          extra: {
                                            'duaId': dua.id,
                                            'siblingList': filteredDuas,
                                          },
                                        );
                                      },
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
