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
    final homeState = ref.watch(homeStateProvider);

    // Mirror the same bgMode logic used by Home / Salah screens
    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female && homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    // Content sheet colour matches the current mode overlay
    final Color sheetColor = switch (bgMode) {
      HomeBackgroundMode.ramadan => AppColors.homeBackgroundRamadan,
      HomeBackgroundMode.menstrual => AppColors.homeBackgroundMenstrual,
      HomeBackgroundMode.defaultMode => RamadanColors.background,
    };

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // ── Mode-aware Header with search bar ──
          DuaHeader(
            mode: bgMode,
            title: 'Dua Categories',
            subtitle: 'Explore beautiful duas for every moment of your life. 💚',
            // DuaCategoriesScreen is the root of the Dua shell branch so
            // maybePop() is a no-op. Use a custom leading that navigates to Home.
            leading: InkWell(
              onTap: () => context.goNamed(RouteNames.home),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
            actions: [
              // My Duas shortcut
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
                // Live-update the filter state but do NOT navigate on each keystroke
                onChanged: (query) => notifier.updateSearchQuery(query),
                // Navigate to list only when user explicitly submits (presses search key)
                onSubmitted: () {
                  if (state.searchQuery.trim().isNotEmpty) {
                    context.pushNamed(
                      RouteNames.duaList,
                      extra: {'initialQuery': state.searchQuery},
                    );
                  } else {
                    context.pushNamed(RouteNames.duaList);
                  }
                },
              ),
            ),
          ),

          // ── White / mode-tinted Content Sheet ──
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: sheetColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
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
                          // Section 1: All Categories
                          _buildSectionHeader(
                            title: 'All Categories',
                            onViewAll: () => context.pushNamed(RouteNames.duaList),
                          ),
                          const SizedBox(height: 12),

                          DuaCategoryGrid(
                            categories: state.computedCategories,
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
                              onViewAll: () => context.pushNamed(RouteNames.duaList),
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
                              onViewAll: () => context.pushNamed(RouteNames.duaList),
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
                                    categories: state.computedCategories,
                                    isBookmarked: state.bookmarkedIds.contains(item.id),
                                    onBookmarkTap: () => notifier.toggleBookmark(item.id),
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

                          // Bottom safe-area padding
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
            ),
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
            color: AppColors.onSurface,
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
                  color: AppColors.primaryLight,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: AppColors.primaryLight,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────
// Recently Read card (local private widget)
// ─────────────────────────────────────────────────────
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
          border: Border.all(color: RamadanColors.border),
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
            // Category Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: RamadanColors.primaryDark,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(iconData, color: Colors.white, size: 22),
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
                      color: AppColors.onSurface,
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
                      color: AppColors.primaryLight,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    category?.name ?? 'General',
                    style: GoogleFonts.inter(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryLight,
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
                  color: isBookmarked ? RamadanColors.primaryDark : AppColors.textMuted,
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
