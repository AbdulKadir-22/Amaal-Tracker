import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/zikr_entity.dart';
import 'add_zikr_sheet.dart';

class CustomZikrList extends StatelessWidget {
  final List<ZikrEntity> zikrs;
  final VoidCallback? onAddDhikrPressed;

  const CustomZikrList({
    super.key,
    required this.zikrs,
    this.onAddDhikrPressed,
  });

  IconData _getIconForIndex(int index) {
    const icons = [
      Icons.favorite_rounded,
      Icons.pan_tool_alt_rounded,
      Icons.eco_rounded,
      Icons.auto_awesome_rounded,
    ];
    return icons[index % icons.length];
  }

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
              'My Custom Dhikr',
              style: TextStyle(
                color: AppColors.onSurfaceStrong,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            GestureDetector(
              onTap: () => context.push(RouteNames.myZikrPath),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text(
                    'View All',
                    style: TextStyle(
                      color: AppColors.onSurfaceMuted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 2),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.onSurfaceMuted,
                    size: 16,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ── Custom Dhikrs List or Empty State ──
        if (zikrs.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.surfaceBorder),
            ),
            child: Column(
              children: const [
                Icon(
                  Icons.auto_awesome_outlined,
                  color: AppColors.onSurfaceMuted,
                  size: 36,
                ),
                SizedBox(height: 8),
                Text(
                  'No custom dhikrs added yet.',
                  style: TextStyle(
                    color: AppColors.onSurfaceStrong,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Tap below to create a dhikr that\'s meaningful to you.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.onSurfaceMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: zikrs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final zikr = zikrs[index];
              return _CustomZikrTile(
                zikr: zikr,
                icon: _getIconForIndex(index),
                onTap: () {
                  context.push(
                    RouteNames.zikrCounterPath,
                    extra: {
                      'zikrId': zikr.id,
                      'title': zikr.title,
                      'arabic': zikr.arabic,
                      'target': zikr.targetCount,
                      'current': zikr.currentCount,
                    },
                  );
                },
              );
            },
          ),
        const SizedBox(height: 14),

        // ── Add Custom Dhikr Button ──
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: onAddDhikrPressed ??
                () {
                  showModalBottomSheet(
                    context: context,
                    useRootNavigator: true,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (ctx) => const AddZikrSheet(),
                  );
                },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(
                color: AppColors.surfaceBorderAccent,
                width: 1.2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              backgroundColor: AppColors.surface,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(
                  Icons.add_rounded,
                  color: AppColors.emeraldDeep,
                  size: 20,
                ),
                SizedBox(width: 6),
                Text(
                  'Add Custom Dhikr',
                  style: TextStyle(
                    color: AppColors.emeraldDeep,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CustomZikrTile extends StatelessWidget {
  final ZikrEntity zikr;
  final IconData icon;
  final VoidCallback onTap;

  const _CustomZikrTile({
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
              // ── Circle Icon Badge ──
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

              // ── Title & Arabic ──
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      zikr.title,
                      style: const TextStyle(
                        color: AppColors.onSurfaceStrong,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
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
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // ── Progress & Bar & Chevron ──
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
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (zikr.targetCount > 0)
                          TextSpan(
                            text: '/ ${zikr.targetCount}',
                            style: const TextStyle(
                              color: AppColors.onSurfaceMuted,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (zikr.targetCount > 0)
                    SizedBox(
                      width: 76,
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
        ),
      ),
    );
  }
}
