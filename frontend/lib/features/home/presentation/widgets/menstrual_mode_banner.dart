import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/home_state_provider.dart';

/// Menstrual Mode card banner displayed on Home when user gender is Female.
/// Supports both OFF (collapsed) and ON (active) states.
class MenstrualModeBanner extends ConsumerWidget {
  const MenstrualModeBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeStateProvider);
    final notifier = ref.read(homeStateProvider.notifier);
    final isActive = state.isMenstrualModeActive;

    const purplePrimary = Color(0xFF7C3AED);
    const purpleBg = Color(0xFFFAF5FF);
    const purpleBorder = Color(0xFFE9D5FF);
    const purpleIconBg = Color(0xFFEDE9FE);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: purpleBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? purplePrimary.withValues(alpha: 0.5) : purpleBorder,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: purplePrimary.withValues(alpha: 0.05),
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
                  color: purpleIconBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_florist_rounded,
                  color: purplePrimary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),

              // Title + description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Menstrual Mode',
                          style: TextStyle(
                            color: Color(0xFF1F2937),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (isActive) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: purpleIconBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              '♥ Active',
                              style: TextStyle(
                                color: purplePrimary,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Salah tracking is paused. Other ibadah tracking will continue.',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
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
                    activeThumbColor: purplePrimary,
                  ),
                  GestureDetector(
                    onTap: () {
                      // TODO: Phase 3 navigation — navigate to full Menstrual Mode screen
                    },
                    child: const Padding(
                      padding: EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFF9CA3AF),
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
            const Divider(color: purpleBorder, height: 1),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    // TODO: Phase 3 — open Edit Dates modal/screen
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.edit_calendar_rounded,
                        color: purplePrimary,
                        size: 14,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Edit Dates',
                        style: TextStyle(
                          color: purplePrimary,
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
                      color: purplePrimary,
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
