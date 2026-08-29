import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/dua_entity.dart';
import '../providers/dua_provider.dart';
import '../widgets/dua_category_card.dart';
import '../widgets/dua_category_grid.dart';
import '../widgets/dua_header.dart';
import '../widgets/dua_search_bar.dart';

class DuaCategoriesScreen extends ConsumerWidget {
  const DuaCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(duaNotifierProvider);
    final notifier = ref.read(duaNotifierProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Stack(
        children: [
          // Header Background & Navigation Bar
          Column(
            children: [
              DuaHeader(
                title: 'Dua Categories',
                subtitle: 'Explore beautiful duas for every moment of your life. 💚',
                showBackButton: true,
                actions: [
                  // Book / Collection icon (routes to My Duas in Phase 3)
                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('My Duas collection coming in Phase 3!'),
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
                        Icons.menu_book_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                  child: DuaSearchBar(
                    hintText: 'Search duas by title, keyword or category...',
                    onChanged: (query) {
                      if (query.trim().isNotEmpty) {
                        notifier.updateSearchQuery(query);
                        context.pushNamed(
                          RouteNames.duaList,
                          extra: {'initialQuery': query},
                        );
                      }
                    },
                  ),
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
                  child: state.isLoading
                      ? const Center(
                          child: CircularProgressIndicator(color: RamadanColors.primaryDark),
                        )
                      : SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Section 1: All Categories Header
                              _buildSectionHeader(
                                title: 'All Categories',
                                onViewAll: () {
                                  context.pushNamed(RouteNames.duaList);
                                },
                              ),
                              const SizedBox(height: 12),

                              // Categories Grid
                              DuaCategoryGrid(
                                categories: state.categories,
                                onCategoryTap: (category) {
                                  notifier.selectCategory(category);
                                  context.pushNamed(
                                    RouteNames.duaList,
                                    extra: {'category': category},
                                  );
                                },
                              ),

                              const SizedBox(height: 24),

                              // Section 2: Popular Categories
                              if (state.popularCategories.isNotEmpty) ...[
                                _buildSectionHeader(
                                  title: 'Popular Categories',
                                  onViewAll: () {
                                    context.pushNamed(RouteNames.duaList);
                                  },
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  height: 44,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    physics: const BouncingScrollPhysics(),
                                    itemCount: state.popularCategories.length,
                                    separatorBuilder: (_, i) => const SizedBox(width: 10),
                                    itemBuilder: (context, index) {
                                      final cat = state.popularCategories[index];
                                      return DuaCategoryCard(
                                        category: cat,
                                        compact: true,
                                        onTap: () {
                                          notifier.selectCategory(cat);
                                          context.pushNamed(
                                            RouteNames.duaList,
                                            extra: {'category': cat},
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 24),
                              ],

                              // Section 3: Recently Read
                              if (state.recentlyRead.isNotEmpty) ...[
                                _buildSectionHeader(
                                  title: 'Recently Read',
                                  onViewAll: () {
                                    context.pushNamed(RouteNames.duaList);
                                  },
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  height: 100,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    physics: const BouncingScrollPhysics(),
                                    itemCount: state.recentlyRead.length,
                                    separatorBuilder: (_, i) => const SizedBox(width: 12),
                                    itemBuilder: (context, index) {
                                      final item = state.recentlyRead[index];
                                      return _RecentlyReadCard(
                                        dua: item,
                                        categories: state.categories,
                                        isBookmarked: state.bookmarkedIds.contains(item.id),
                                        onBookmarkTap: () {
                                          notifier.toggleBookmark(item.id);
                                        },
                                        onTap: () {
                                          context.pushNamed(
                                            RouteNames.duaDetail,
                                            extra: {
                                              'duaId': item.id,
                                              'siblingList': state.recentlyRead,
                                            },
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 24),
                              ],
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

  Widget _buildSectionHeader({required String title, required VoidCallback onViewAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.playfairDisplay(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF17352B),
          ),
        ),
        InkWell(
          onTap: onViewAll,
          child: Row(
            children: [
              Text(
                'View All',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF287948),
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: Color(0xFF287948),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecentlyReadCard extends StatelessWidget {
  final DuaEntity dua;
  final List<CategoryEntity> categories;
  final bool isBookmarked;
  final VoidCallback onBookmarkTap;
  final VoidCallback onTap;

  const _RecentlyReadCard({
    required this.dua,
    required this.categories,
    required this.isBookmarked,
    required this.onBookmarkTap,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final category = categories.cast<CategoryEntity?>().firstWhere(
          (c) => c?.id == dua.categoryId,
          orElse: () => null,
        );
    final iconData = DuaCategoryCard.getIconData(category?.iconKey ?? '');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEAF0EB)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: RamadanColors.primaryDark,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                iconData,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),

            // Info Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dua.title,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF17352B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dua.arabicText,
                    textDirection: TextDirection.rtl,
                    style: GoogleFonts.amiri(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF236544),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${dua.id}: ${category?.name ?? "General"}',
                    style: GoogleFonts.inter(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF287948),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Bookmark Button
            GestureDetector(
              onTap: onBookmarkTap,
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Icon(
                  isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: isBookmarked ? RamadanColors.primaryDark : const Color(0xFF98A69F),
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
