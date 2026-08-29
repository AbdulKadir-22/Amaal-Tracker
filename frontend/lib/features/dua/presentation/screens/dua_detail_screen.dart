import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/dua_entity.dart';
import '../providers/dua_detail_provider.dart';
import '../providers/dua_provider.dart';
import '../widgets/dua_detail_actions.dart';
import '../widgets/dua_detail_card.dart';
import '../widgets/dua_header.dart';
import '../widgets/dua_navigation_row.dart';
import '../widgets/dua_recitation_stats.dart';

class DuaDetailScreen extends ConsumerWidget {
  final int duaId;
  final List<DuaEntity> siblingList;

  const DuaDetailScreen({
    super.key,
    required this.duaId,
    required this.siblingList,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arg = DuaDetailArg(duaId: duaId, siblingList: siblingList);
    final detailState = ref.watch(duaDetailNotifierProvider(arg));
    final detailNotifier = ref.read(duaDetailNotifierProvider(arg).notifier);
    final globalState = ref.watch(duaNotifierProvider);

    final category = globalState.categories.cast<CategoryEntity?>().firstWhere(
          (c) => c?.id == detailState.dua.categoryId,
          orElse: () => null,
        );

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Stack(
        children: [
          Column(
            children: [
              // Header
              DuaHeader(
                title: 'Dua Details',
                showBackButton: true,
                actions: [
                  // Bookmark Toggle Button Top Right
                  InkWell(
                    onTap: () {
                      detailNotifier.toggleBookmark();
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
                      child: Icon(
                        detailState.isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_outline_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Favorite Toggle Button Top Right
                  InkWell(
                    onTap: () {
                      detailNotifier.toggleFavorite();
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
                      child: Icon(
                        detailState.isFavorited
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: detailState.isFavorited ? Colors.redAccent : Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),

              // Expanded Content Sheet
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFFDF7),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Dua Detail Card
                        DuaDetailCard(
                          dua: detailState.dua,
                          categoryName: category?.name,
                        ),

                        const SizedBox(height: 16),

                        // Recitation Stats Widget
                        DuaRecitationStats(
                          streakDays: detailState.recitationStreak,
                          lastRecitedAt: detailState.lastRecitedAt,
                          onShare: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Sharing "${detailState.dua.title}"...'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 16),

                        // Navigation Row (Previous / List / Next)
                        DuaNavigationRow(
                          hasPrevious: detailState.hasPrevious,
                          hasNext: detailState.hasNext,
                          onPrevious: () => detailNotifier.goToPrevious(),
                          onNext: () => detailNotifier.goToNext(),
                          onListTap: () => Navigator.of(context).maybePop(),
                        ),

                        const SizedBox(height: 16),

                        // Action Buttons Row (Info, Counter, Favorite, Share)
                        DuaDetailActions(
                          recitationCount: detailState.recitationCount,
                          isFavorited: detailState.isFavorited,
                          onIncrementCounter: () => detailNotifier.recordRecitation(),
                          onToggleFavorite: () => detailNotifier.toggleFavorite(),
                          onInfo: () {
                            showModalBottomSheet(
                              context: context,
                              shape: const RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.vertical(top: Radius.circular(20)),
                              ),
                              builder: (_) => Container(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      detailState.dua.title,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text('Category: ${category?.name ?? "General"}'),
                                    if (detailState.dua.reference != null) ...[
                                      const SizedBox(height: 4),
                                      Text('Reference: ${detailState.dua.reference}'),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                          onShare: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Sharing "${detailState.dua.title}"...'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 24),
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
