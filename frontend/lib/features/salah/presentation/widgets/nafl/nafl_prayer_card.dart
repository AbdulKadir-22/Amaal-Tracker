import 'package:flutter/material.dart';
import 'package:amaal_tracker/app/theme/app_colors.dart';
import '../../../domain/entities/nafl_prayer_entity.dart';
import '../../helpers/nafl_icon_helper.dart';

class NaflPrayerCard extends StatelessWidget {
  final NaflPrayerEntity prayer;
  final bool isCompletedToday;
  final bool isPeriodMode;
  final VoidCallback onTap;
  final VoidCallback onCheckTap;

  const NaflPrayerCard({
    super.key,
    required this.prayer,
    required this.isCompletedToday,
    this.isPeriodMode = false,
    required this.onTap,
    required this.onCheckTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconData = NaflIconHelper.getIcon(prayer.iconKey);
    final iconColor = NaflIconHelper.getIconColor(prayer.iconKey);
    final iconBgColor = NaflIconHelper.getIconBgColor(prayer.iconKey);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tinted Circular Icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      iconData,
                      color: iconColor,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Middle Info Section
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Prayer Name
                      Text(
                        prayer.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurfaceStrong,
                        ),
                      ),
                      const SizedBox(height: 3),

                      // Short Description
                      Text(
                        prayer.shortDescription,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.onSurfaceMuted,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10),

                      // Two Mini Columns (Best Time & Rakat)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Column 1: Best Time
                          Expanded(
                            flex: 6,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 1.0),
                                  child: Icon(
                                    Icons.access_time_rounded,
                                    size: 13,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Best Time',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          color: Color(0xFF64748B),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        prayer.bestTimeTitle,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.onSurface,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (prayer.bestTimeExample != null &&
                                          prayer.bestTimeExample!.isNotEmpty)
                                        Text(
                                          prayer.bestTimeExample!,
                                          style: const TextStyle(
                                            fontSize: 9.5,
                                            color: Color(0xFF94A3B8),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Column 2: Rakat
                          Expanded(
                            flex: 4,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 1.0),
                                  child: Icon(
                                    Icons.menu_book_outlined,
                                    size: 13,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Rakat',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          color: Color(0xFF64748B),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        prayer.rakatLabel,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Right Check Circle & Trailing Chevron
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Circular check button
                    GestureDetector(
                      onTap: isPeriodMode ? null : onCheckTap,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isCompletedToday
                              ? const Color(0xFF0F3823)
                              : Colors.transparent,
                          border: Border.all(
                            color: isCompletedToday
                                ? const Color(0xFF0F3823)
                                : isPeriodMode
                                    ? const Color(0xFFE2E8F0)
                                    : const Color(0xFFCBD5E1),
                            width: 1.5,
                          ),
                        ),
                        child: isCompletedToday
                            ? const Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: Color(0xFF94A3B8),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
