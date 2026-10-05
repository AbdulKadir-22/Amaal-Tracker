import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../salah/data/models/prayer_type.dart';

/// A single salah card showing icon, name, time, and completion status.
/// Supports [isLocked] state for Menstrual Mode when Salah tracking is paused using [MenstrualColors].
///
/// [name] is the localized display label; the detail route is keyed by the
/// [prayerType] enum name so navigation survives translation.
class SalahCard extends StatelessWidget {
  final PrayerType prayerType;
  final String name;
  final String time;
  final IconData icon;
  final bool isCompleted;
  final bool isLocked;
  final VoidCallback? onRadioTap;

  const SalahCard({
    super.key,
    required this.prayerType,
    required this.name,
    required this.time,
    required this.icon,
    required this.isCompleted,
    this.isLocked = false,
    this.onRadioTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (isLocked) return;
        context.pushNamed(
          RouteNames.salahDetail,
          pathParameters: {'salahName': prayerType.name},
        );
      },
      child: Container(
        width: 68,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: isLocked
              ? MenstrualColors.menstrualCard
              : isCompleted
                  ? const Color(0xFFE8F5E9)
                  : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isLocked
                ? MenstrualColors.menstrualBorder
                : isCompleted
                    ? const Color(0xFFA5D6A7)
                    : const Color(0xFFE0EAE4),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            if (isLocked)
              const Positioned(
                right: 2,
                top: 0,
                child: Icon(
                  Icons.lock_outline_rounded,
                  color: MenstrualColors.menstrualDisabledText,
                  size: 12,
                ),
              ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Time-of-day icon
                Icon(
                  icon,
                  color: isLocked
                      ? MenstrualColors.menstrualDisabled
                      : isCompleted
                          ? AppColors.accentGold
                          : AppColors.textMuted,
                  size: 22,
                ),
                const SizedBox(height: 6),

                // Salah name
                Text(
                  name,
                  style: TextStyle(
                    color: isLocked
                        ? MenstrualColors.menstrualDisabledText
                        : isCompleted
                            ? const Color(0xFF1B5E20)
                            : const Color(0xFF17352B),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),

                // Time
                Text(
                  isLocked ? '-' : time,
                  style: TextStyle(
                    color: isLocked
                        ? MenstrualColors.menstrualDisabledText
                        : isCompleted
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFF53665D),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 8),

                // Status indicator
                if (isLocked)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: MenstrualColors.menstrualIconBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: MenstrualColors.menstrualBorder,
                        width: 1,
                      ),
                    ),
                    child: const Text(
                      'Disabled',
                      style: TextStyle(
                        color: MenstrualColors.menstrual,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (onRadioTap != null) {
                        onRadioTap!();
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: _StatusCircle(isCompleted: isCompleted),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Completion indicator — filled green check or dashed empty circle.
class _StatusCircle extends StatelessWidget {
  final bool isCompleted;
  const _StatusCircle({required this.isCompleted});

  @override
  Widget build(BuildContext context) {
    if (isCompleted) {
      return Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFF2E7D32),
        ),
        child: const Icon(
          Icons.check_rounded,
          color: Colors.white,
          size: 14,
        ),
      );
    }

    // Dashed empty circle
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.textMuted.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
    );
  }
}
