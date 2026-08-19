import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/home_state_provider.dart';

/// Menstrual Mode card banner displayed on Home when user gender is Female.
/// Uses [MenstrualColors] palette and responsive layout to prevent overflows.
class MenstrualModeBanner extends ConsumerWidget {
  const MenstrualModeBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeStateProvider);
    final notifier = ref.read(homeStateProvider.notifier);
    final isActive = state.isMenstrualModeActive;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: MenstrualColors.menstrualBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive
              ? MenstrualColors.menstrual
              : MenstrualColors.menstrualBorder,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: MenstrualColors.menstrual.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Heart / flower icon circle
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: MenstrualColors.menstrualIconBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_florist_rounded,
                  color: MenstrualColors.menstrual,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),

              // Title + description wrapped cleanly
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        const Text(
                          'Menstrual Mode',
                          style: TextStyle(
                            color: MenstrualColors.menstrualTextPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: MenstrualColors.menstrualIconBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              '♥ Active',
                              style: TextStyle(
                                color: MenstrualColors.menstrualDark,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Salah tracking is paused. Other ibadah tracking will continue.',
                      style: TextStyle(
                        color: MenstrualColors.menstrualTextSecondary,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Switch toggle + chevron button
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch(
                    value: isActive,
                    onChanged: (val) => notifier.toggleMenstrualMode(val),
                    activeThumbColor: MenstrualColors.menstrual,
                    activeTrackColor:
                        MenstrualColors.menstrualLight.withValues(alpha: 0.8),
                  ),
                  GestureDetector(
                    onTap: () => context.push(RouteNames.menstrualModePath),
                    child: const Padding(
                      padding: EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        color: MenstrualColors.menstrualTextSecondary,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Active State Additional Actions Row
          if (isActive) ...[
            const SizedBox(height: 12),
            const Divider(color: MenstrualColors.menstrualBorder, height: 1),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => context.push(RouteNames.menstrualModePath),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.edit_calendar_rounded,
                        color: MenstrualColors.menstrualDark,
                        size: 14,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Edit Dates',
                        style: TextStyle(
                          color: MenstrualColors.menstrualDark,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => notifier.endMenstrualMode(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: MenstrualColors.menstrualDark,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'End Period',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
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
