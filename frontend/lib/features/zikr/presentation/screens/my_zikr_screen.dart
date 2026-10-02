import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../home/presentation/widgets/home_app_bar.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../domain/entities/zikr_entity.dart';
import '../widgets/add_zikr_sheet.dart';
import 'zikr_history_screen.dart';

class MyZikrScreen extends ConsumerStatefulWidget {
  final int initialTabIndex;

  const MyZikrScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  ConsumerState<MyZikrScreen> createState() => _MyZikrScreenState();
}

class _MyZikrScreenState extends ConsumerState<MyZikrScreen> {
  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTabIndex;
  }

  IconData _getIconForIndex(int index) {
    const icons = [
      Icons.favorite_rounded,
      Icons.pan_tool_alt_rounded,
      Icons.eco_rounded,
      Icons.bookmark_rounded,
      Icons.nights_stay_rounded,
      Icons.menu_book_rounded,
    ];
    return icons[index % icons.length];
  }

  void _openAddSheet() {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const AddZikrSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final zikrState = ref.watch(zikrStateNotifierProvider);

    return Scaffold(
      drawer: const Drawer(),
      body: HomeBackground(
        mode: HomeBackgroundMode.defaultMode,
        isScrollable: false,
        child: SafeArea(
          child: Column(
            children: [
              // ── App Bar ──
              const HomeAppBar(isDark: true),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),

                      // ── Header Title & Subtitle ──
                      const Text(
                        'My Dhikr',
                        style: TextStyle(
                          color: AppColors.onSurfaceStrong,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Track your personal dhikr and grow closer to Allah 💚',
                        style: TextStyle(
                          color: AppColors.onSurfaceMuted,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Segmented Tab Bar Switcher ──
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.surfaceBorder),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Tab 0: My Dhikr
                            Expanded(
                              child: InkWell(
                                onTap: () => setState(() => _selectedTab = 0),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: _selectedTab == 0
                                        ? AppColors.surfaceMuted
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    border: _selectedTab == 0
                                        ? Border.all(color: AppColors.surfaceBorderAccent)
                                        : null,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.person_outline_rounded,
                                        size: 18,
                                        color: _selectedTab == 0
                                            ? AppColors.emeraldDeep
                                            : AppColors.onSurfaceMuted,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'My Dhikr',
                                        style: TextStyle(
                                          color: _selectedTab == 0
                                              ? AppColors.emeraldDeep
                                              : AppColors.onSurfaceMuted,
                                          fontSize: 14,
                                          fontWeight: _selectedTab == 0
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // Tab 1: History
                            Expanded(
                              child: InkWell(
                                onTap: () => setState(() => _selectedTab = 1),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: _selectedTab == 1
                                        ? AppColors.surfaceMuted
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    border: _selectedTab == 1
                                        ? Border.all(color: AppColors.surfaceBorderAccent)
                                        : null,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.access_time_rounded,
                                        size: 18,
                                        color: _selectedTab == 1
                                            ? AppColors.emeraldDeep
                                            : AppColors.onSurfaceMuted,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'History',
                                        style: TextStyle(
                                          color: _selectedTab == 1
                                              ? AppColors.emeraldDeep
                                              : AppColors.onSurfaceMuted,
                                          fontSize: 14,
                                          fontWeight: _selectedTab == 1
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ── Tab Body Content ──
                      if (_selectedTab == 0) ...[
                        // ── My Dhikr Tab Content ──
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'My Custom Dhikr',
                              style: TextStyle(
                                color: AppColors.onSurfaceStrong,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: _openAddSheet,
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text('Add New Dhikr',
                                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryMedium,
                                foregroundColor: Colors.white,
                                elevation: 1,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        if (zikrState.customZikrs.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(28),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.surfaceBorder),
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.auto_awesome_outlined,
                                  color: AppColors.onSurfaceMuted,
                                  size: 40,
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'No custom dhikrs yet',
                                  style: TextStyle(
                                    color: AppColors.onSurfaceStrong,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Create a dhikr that\'s meaningful to you and start tracking your goals!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.onSurfaceMuted,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                OutlinedButton.icon(
                                  onPressed: _openAddSheet,
                                  icon: const Icon(Icons.add_rounded, color: AppColors.emeraldDeep),
                                  label: const Text('Add Custom Dhikr',
                                      style: TextStyle(color: AppColors.emeraldDeep)),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: AppColors.surfaceBorderAccent),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: zikrState.customZikrs.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final zikr = zikrState.customZikrs[index];
                              return _MyZikrTile(
                                zikr: zikr,
                                icon: _getIconForIndex(index),
                                onTap: () {
                                  context.push(
                                    RouteNames.zikrCounterPath,
                                    extra: {'zikrId': zikr.id},
                                  );
                                },
                              );
                            },
                          ),
                        const SizedBox(height: 20),

                        // ── Bottom Info Card ──
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCream,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.goldBorder.withValues(alpha: 0.6),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: const BoxDecoration(
                                  color: AppColors.surfaceMuted,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.edit_note_rounded,
                                  color: AppColors.emeraldDeep,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const [
                                    Text(
                                      'About Custom Dhikr',
                                      style: TextStyle(
                                        color: AppColors.onSurfaceStrong,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Create your own dhikr with a target and track your progress daily.',
                                      style: TextStyle(
                                        color: AppColors.onSurfaceMuted,
                                        fontSize: 11.5,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text('🏮', style: TextStyle(fontSize: 24)),
                            ],
                          ),
                        ),
                      ] else ...[
                        // ── Tab 1: History Content ──
                        const ZikrHistoryScreen(isTabMode: true),
                      ],

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MyZikrTile extends StatelessWidget {
  final ZikrEntity zikr;
  final IconData icon;
  final VoidCallback onTap;

  const _MyZikrTile({
    required this.zikr,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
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
          child: Column(
            children: [
              Row(
                children: [
                  // Icon Badge
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceMuted,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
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
                          zikr.title,
                          style: const TextStyle(
                            color: AppColors.onSurfaceStrong,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (zikr.arabic != null && zikr.arabic!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            zikr.arabic!,
                            style: const TextStyle(
                              fontFamily: 'Amiri',
                              color: AppColors.onSurfaceMuted,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 2),
                        Text(
                          'Target: ${zikr.targetCount} times',
                          style: const TextStyle(
                            color: AppColors.emeraldDeep,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Count progress & Chevron
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${zikr.currentCount} ',
                              style: const TextStyle(
                                color: AppColors.emeraldDeep,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            TextSpan(
                              text: '/ ${zikr.targetCount}',
                              style: const TextStyle(
                                color: AppColors.onSurfaceMuted,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: 80,
                        height: 5,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: zikr.progressRatio,
                            backgroundColor: AppColors.surfaceBorder,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.emeraldDeep,
                            ),
                          ),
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
            ],
          ),
        ),
      ),
    );
  }
}
