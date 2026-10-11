import '../enums/habit_frequency.dart';

class HabitEntity {
  final String id;
  final String name;
  final String? description;
  final int iconCodePoint;
  final int colorValue;
  final String category;
  final HabitFrequency frequency;
  final int target;
  final DateTime? preferredTime;
  final bool reminderEnabled;
  final DateTime? reminderTime;
  final String? linkedGoalId;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  const HabitEntity({
    required this.id,
    required this.name,
    this.description,
    required this.iconCodePoint,
    required this.colorValue,
    required this.category,
    required this.frequency,
    this.target = 1,
    this.preferredTime,
    this.reminderEnabled = false,
    this.reminderTime,
    this.linkedGoalId,
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
  });

  HabitEntity copyWith({
    String? id,
    String? name,
    String? description,
    int? iconCodePoint,
    int? colorValue,
    String? category,
    HabitFrequency? frequency,
    int? target,
    DateTime? preferredTime,
    bool? reminderEnabled,
    DateTime? reminderTime,
    String? linkedGoalId,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HabitEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      colorValue: colorValue ?? this.colorValue,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      target: target ?? this.target,
      preferredTime: preferredTime ?? this.preferredTime,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      linkedGoalId: linkedGoalId ?? this.linkedGoalId,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          description == other.description &&
          iconCodePoint == other.iconCodePoint &&
          colorValue == other.colorValue &&
          category == other.category &&
          frequency == other.frequency &&
          target == other.target &&
          preferredTime == other.preferredTime &&
          reminderEnabled == other.reminderEnabled &&
          reminderTime == other.reminderTime &&
          linkedGoalId == other.linkedGoalId &&
          isArchived == other.isArchived &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      description.hashCode ^
      iconCodePoint.hashCode ^
      colorValue.hashCode ^
      category.hashCode ^
      frequency.hashCode ^
      target.hashCode ^
      preferredTime.hashCode ^
      reminderEnabled.hashCode ^
      reminderTime.hashCode ^
      linkedGoalId.hashCode ^
      isArchived.hashCode ^
      createdAt.hashCode ^
      updatedAt.hashCode;
}
