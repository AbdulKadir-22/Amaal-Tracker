import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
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

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Stack(
        children: [
          Column(
            children: [
              // Header
              DuaHeader(
                title: 'Dua List',
                subtitle: 'Browse beautiful duas from different categories. 💚',
                showBackButton: true,
                actions: [
                  // Bookmark action icon
                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Bookmarks list coming in Phase 3!'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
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
                        onChanged: (query) {
                          notifier.updateSearchQuery(query);
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.only(left: 12.0, right: 12.0, bottom: 8.0),
                      child: DuaFilterBar(
                        categories: state.categories,
                        selectedCategory: state.selectedCategory,
                        onCategorySelected: (cat) {
                          notifier.selectCategory(cat);
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Expanded White Content Sheet
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFFDF7),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
                                color: const Color(0xFF17352B),
                              ),
                            ),

                            // Sort Dropdown Menu
                            PopupMenuButton<DuaSortOption>(
                              onSelected: (option) {
                                notifier.updateSortOption(option);
                              },
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    'Sort by: ${state.sortOption.displayName}',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF287948),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 18,
                                    color: Color(0xFF287948),
                                  ),
                                ],
                              ),
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: DuaSortOption.popular,
                                  child: Text('Popular'),
                                ),
                                const PopupMenuItem(
                                  value: DuaSortOption.title,
                                  child: Text('Alphabetical'),
                                ),
                                const PopupMenuItem(
                                  value: DuaSortOption.category,
                                  child: Text('Category'),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Dua List View
                        Expanded(
                          child: state.isLoading
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: RamadanColors.primaryDark,
                                  ),
                                )
                              : filteredDuas.isEmpty
                                  ? Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.search_off_rounded,
                                            size: 48,
                                            color: Color(0xFFA0B2A6),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            'No duas found',
                                            style: GoogleFonts.inter(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF6B7C73),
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
                                        final cat = state.categories
                                            .cast<CategoryEntity?>()
                                            .firstWhere(
                                              (c) => c?.id == dua.categoryId,
                                              orElse: () => null,
                                            );

                                        return DuaListItem(
                                          dua: dua,
                                          categoryName: cat?.name,
                                          isBookmarked: state.bookmarkedIds.contains(dua.id),
                                          isFavorited: state.favoriteIds.contains(dua.id),
                                          onBookmarkTap: () {
                                            notifier.toggleBookmark(dua.id);
                                          },
                                          onFavoriteTap: () {
                                            notifier.toggleFavorite(dua.id);
                                          },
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
        ],
      ),
    );
  }
}
