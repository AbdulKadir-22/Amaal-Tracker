import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../data/models/prayer_component_entry.dart';

/// Card representing a sub-prayer component (Sunnah or Fard)
/// with rakat count badge, completion checkbox, and optional Performed Alone/Jamaah selector.
class PrayerComponentCard extends StatelessWidget {
  final int index;
  final PrayerComponentEntry component;
  final String? labelOverride;
  final ValueChanged<bool> onCompletedChanged;
  final ValueChanged<bool>? onPerformedAloneChanged;
  final bool showJamaahSelector;

  const PrayerComponentCard({
    super.key,
    required this.index,
    required this.component,
    this.labelOverride,
    required this.onCompletedChanged,
    this.onPerformedAloneChanged,
    this.showJamaahSelector = true,
  });

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = component.completedRakats >= component.totalRakats;
    final String labelTitle = labelOverride ??
        (component.isSunnah
            ? '$index. Sunnah ${index == 1 ? '(Before Fard)' : '(After Fard)'}'
            : '$index. Fard (Obligatory)');

    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(
          color: const Color(0x0F02291B),
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Row 1: Icon, Title, Rakat Badge & Checkbox
          Row(
            children: [
              // Icon Circle
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFF0FDF4),
                ),
                child: Icon(
                  component.isSunnah
                      ? Icons.accessibility_new_rounded
                      : Icons.grid_view_rounded,
                  color: const Color(0xFF16A34A),
                  size: 20,
                ),
              ),

              const SizedBox(width: 10),

              // Title & Rakat Badge
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      labelTitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${component.totalRakats} Rakats',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4B5563),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Completion Checkbox
              InkWell(
                onTap: () => onCompletedChanged(!isCompleted),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isCompleted ? const Color(0xFFDCFCE7) : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isCompleted
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFD1D5DB),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isCompleted
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        color: isCompleted
                            ? const Color(0xFF16A34A)
                            : const Color(0xFF9CA3AF),
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Completed',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isCompleted
                              ? const Color(0xFF15803D)
                              : const Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          if (showJamaahSelector) ...[
            const SizedBox(height: 10),

            // Row 2: Performed dropdown selector
            Row(
              children: [
                const SizedBox(width: 48), // Indent to align below text
                const Text(
                  'Performed',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF16A34A),
                  ),
                ),

                const SizedBox(width: 8),

                PopupMenuButton<bool>(
                  initialValue: component.performedAlone,
                  onSelected: onPerformedAloneChanged,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: true,
                      child: Row(
                        children: [
                          Icon(Icons.person_outline_rounded, size: 16, color: AppColors.primaryDark),
                          SizedBox(width: 6),
                          Text('Alone', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: false,
                      child: Row(
                        children: [
                          Icon(Icons.groups_outlined, size: 16, color: AppColors.primaryDark),
                          SizedBox(width: 6),
                          Text('Jamaah', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFE5E7EB),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          component.performedAlone
                              ? Icons.person_outline_rounded
                              : Icons.groups_outlined,
                          size: 14,
                          color: AppColors.primaryDark,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          component.performedAlone ? 'Alone' : 'Jamaah',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: Color(0xFF6B7280),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
