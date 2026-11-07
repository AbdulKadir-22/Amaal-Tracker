import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';

class QuickZikrGrid extends StatelessWidget {
  const QuickZikrGrid({super.key});

  static const List<Map<String, String>> _quickDhikrs = [
    {
      'id': 'default_subhanallah',
      'title': 'SubhanAllah',
      'arabic': 'سُبْحَانَ ٱللَّٰهِ',
    },
    {
      'id': 'default_alhamdulillah',
      'title': 'Alhamdulillah',
      'arabic': 'ٱلْحَمْدُ لِلَّٰهِ',
    },
    {
      'id': 'default_allahuakbar',
      'title': 'Allahu Akbar',
      'arabic': 'ٱللَّٰهُ أَكْبَرُ',
    },
    {
      'id': 'default_lailahaillallah',
      'title': 'La ilaha illallah',
      'arabic': 'لَا إِلَٰهَ إِلَّا ٱللَّٰهُ',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section Header ──
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Quick Dhikr',
              style: TextStyle(
                color: AppColors.onSurfaceStrong,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            GestureDetector(
              onTap: () => context.push(RouteNames.myZikrPath),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'View All',
                      style: TextStyle(
                        color: AppColors.emeraldDeep,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.emeraldDeep,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ── Grid of 4 Items (2x2) with accessible minimum touch target (min 56dp height) ──
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 2.1,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: _quickDhikrs.length,
          itemBuilder: (context, index) {
            final item = _quickDhikrs[index];
            return _QuickZikrCard(
              title: item['title']!,
              arabic: item['arabic']!,
              onTap: () {
                context.push(
                  RouteNames.zikrCounterPath,
                  extra: {
                    'zikrId': item['id'],
                    'title': item['title'],
                    'arabic': item['arabic'],
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _QuickZikrCard extends StatelessWidget {
  final String title;
  final String arabic;
  final VoidCallback onTap;

  const _QuickZikrCard({
    required this.title,
    required this.arabic,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.surfaceBorder,
              width: 1.2,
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
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  arabic,
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceStrong,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurfaceMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
