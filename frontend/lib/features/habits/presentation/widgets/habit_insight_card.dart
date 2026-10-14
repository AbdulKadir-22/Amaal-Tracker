import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/models/habit_insight.dart';
import '../helpers/habit_icon_helper.dart';

class HabitInsightCard extends StatelessWidget {
  final HabitInsight insight;

  const HabitInsightCard({super.key, required this.insight});

  String _formatMessage(HabitInsight insight) {
    switch (insight.translationKey) {
      case 'habit_insight_streak':
        final days = insight.params['days'] ?? 0;
        return 'You are on a $days day streak! Keep going, every small step counts.';
      case 'habit_insight_milestone':
        final days = insight.params['days'] ?? 0;
        return 'Mabrook! You have unlocked the $days day consistency milestone!';
      case 'habit_insight_consistency':
        final percent = insight.params['percent'] ?? 0;
        return 'You are $percent% consistent this month. Try to maintain your streak!';
      case 'habit_insight_most_active_day':
        final day = insight.params['day'] ?? 'Friday';
        final percent = insight.params['percent'] ?? 100;
        return 'Your most active day is $day ($percent% completion)';
      case 'habit_insight_total_completions_single':
        final count = insight.params['count'] ?? 0;
        return 'You have completed this habit $count times this month.';
      case 'habit_insight_total_completions_multi':
        final count = insight.params['count'] ?? 0;
        return 'You have completed habits $count times this month.';
      case 'habit_insight_longest_streak':
        final days = insight.params['days'] ?? 0;
        return 'Your longest record is $days consecutive days. Can you beat it?';
      default:
        return 'Keep up the good habits for spiritual growth.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final message = _formatMessage(insight);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RamadanColors.border, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.habitBannerIconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              HabitIconHelper.getIcon(insight.iconCodePoint),
              size: 18,
              color: AppColors.habitPrimary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                height: 1.35,
                fontWeight: FontWeight.w500,
                color: AppColors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
