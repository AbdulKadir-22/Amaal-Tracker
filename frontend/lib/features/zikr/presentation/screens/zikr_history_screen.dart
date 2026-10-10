import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../home/presentation/widgets/home_app_bar.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/entities/zikr_history_entity.dart';
import '../../../../core/widgets/module_background.dart';

class ZikrHistoryScreen extends ConsumerWidget {
  final bool isTabMode;

  const ZikrHistoryScreen({
    super.key,
    this.isTabMode = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyState = ref.watch(zikrHistoryStateNotifierProvider);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header + Filter Row ──
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dhikr History',
                  style: TextStyle(
                    color: isTabMode ? AppColors.onSurfaceStrong : Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Your recent dhikr activity',
                  style: TextStyle(
                    color: isTabMode ? AppColors.onSurfaceMuted : const Color(0xFFD1FAE5),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
            PopupMenuButton<String>(
              initialValue: historyState.selectedFilter,
              onSelected: (val) {
                ref.read(zikrHistoryStateNotifierProvider.notifier).setFilter(val);
              },
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.surfaceBorder, width: 1.2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.filter_list_rounded, size: 14, color: AppColors.onSurfaceMuted),
                    const SizedBox(width: 4),
                    Text(
                      historyState.selectedFilter ?? 'Filter',
                      style: const TextStyle(
                        color: AppColors.onSurfaceStrong,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.onSurfaceMuted),
                  ],
                ),
              ),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'All', child: Text('All Activity')),
                PopupMenuItem(value: 'Today', child: Text('Today')),
                PopupMenuItem(value: 'Yesterday', child: Text('Yesterday')),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // ── Grouped History List or Empty State ──
        if (historyState.groupedHistory.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.surfaceBorder),
            ),
            child: Column(
              children: const [
                Icon(
                  Icons.history_toggle_off_rounded,
                  color: AppColors.onSurfaceMuted,
                  size: 44,
                ),
                SizedBox(height: 12),
                Text(
                  'No dhikr activity yet',
                  style: TextStyle(
                    color: AppColors.onSurfaceStrong,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Start counting your dhikr to view history entries here!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.onSurfaceMuted,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: historyState.groupedHistory.entries.length,
            separatorBuilder: (context, index) => const SizedBox(height: 20),
            itemBuilder: (context, index) {
              final entry = historyState.groupedHistory.entries.elementAt(index);
              final groupTitle = entry.key;
              final items = entry.value;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Group Header Date Title
                  Text(
                    groupTitle,
                    style: TextStyle(
                      color: isTabMode ? AppColors.emeraldDeep : const Color(0xFFD1FAE5),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Group items
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, itemIdx) {
                      final item = items[itemIdx];
                      return _HistoryTile(
                        item: item,
                        iconIndex: itemIdx,
                        onTap: () {
                          context.push(
                            RouteNames.zikrCounterPath,
                            extra: {'zikrId': item.zikrId},
                          );
                        },
                      );
                    },
                  ),
                ],
              );
            },
          ),
      ],
    );

    if (isTabMode) {
      return content;
    }

    return Scaffold(
      drawer: const Drawer(),
      body: ModuleBackground(
        mode: HomeBackgroundMode.defaultMode,
        headerContent: Padding(
          padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
          child: const HomeAppBar(isDark: true),
        ),
        bodyContent: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            16.0,
            12.0,
            16.0,
            AppSpacing.floatingNavBarContentPadding,
          ),
          child: Column(
            children: [
              content,
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final ZikrHistoryEntity item;
  final int iconIndex;
  final VoidCallback onTap;

  const _HistoryTile({
    required this.item,
    required this.iconIndex,
    required this.onTap,
  });

  IconData _getIconForIndex(int index) {
    const icons = [
      Icons.pan_tool_alt_rounded,
      Icons.auto_awesome_motion_rounded,
      Icons.eco_rounded,
      Icons.nights_stay_rounded,
      Icons.menu_book_rounded,
      Icons.shield_rounded,
      Icons.accessibility_new_rounded,
    ];
    return icons[index % icons.length];
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.surfaceBorder,
              width: 1,
            ),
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
              // Circle Icon Badge
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.surfaceMuted,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getIconForIndex(iconIndex),
                  color: AppColors.emeraldDeep,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),

              // Title & Arabic
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        color: AppColors.onSurfaceStrong,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.arabic != null && item.arabic!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.arabic!,
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          color: AppColors.onSurfaceMuted,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // Count / Target & Formatted Timestamp
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${item.count} / ${item.targetCount}',
                    style: const TextStyle(
                      color: AppColors.emeraldDeep,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.formattedTime,
                    style: const TextStyle(
                      color: AppColors.onSurfaceMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.onSurfaceMuted,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
