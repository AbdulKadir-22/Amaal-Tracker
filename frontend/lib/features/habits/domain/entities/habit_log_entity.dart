import '../enums/habit_log_status.dart';

class HabitLogEntity {
  final String id;
  final String habitId;
  final DateTime date;
  final HabitLogStatus status;
  final DateTime timestamp;

  const HabitLogEntity({
    required this.id,
    required this.habitId,
    required this.date,
    required this.status,
    required this.timestamp,
  });

  HabitLogEntity copyWith({
    String? id,
    String? habitId,
    DateTime? date,
    HabitLogStatus? status,
    DateTime? timestamp,
  }) {
    return HabitLogEntity(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      date: date ?? this.date,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitLogEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          habitId == other.habitId &&
          date == other.date &&
          status == other.status &&
          timestamp == other.timestamp;

  @override
  int get hashCode =>
      id.hashCode ^
      habitId.hashCode ^
      date.hashCode ^
      status.hashCode ^
      timestamp.hashCode;
}
