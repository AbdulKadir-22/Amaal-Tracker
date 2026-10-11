import 'habit_insight_type.dart';

class HabitInsight {
  final HabitInsightType type;
  final String translationKey;
  final Map<String, dynamic> params;
  final int iconCodePoint;

  const HabitInsight({
    required this.type,
    required this.translationKey,
    this.params = const {},
    required this.iconCodePoint,
  });
}
