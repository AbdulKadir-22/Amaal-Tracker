import 'package:hive/hive.dart';
import '../../domain/entities/habit_entity.dart';
import '../../domain/enums/habit_frequency.dart';

@HiveType(typeId: 50)
class HabitModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String? description;

  @HiveField(3)
  final int iconCodePoint;

  @HiveField(4)
  final int colorValue;

  @HiveField(5)
  final String category;

  @HiveField(6)
  final String frequencyName;

  @HiveField(7)
  final int target;

  @HiveField(8)
  final String? preferredTimeIso;

  @HiveField(9)
  final bool reminderEnabled;

  @HiveField(10)
  final String? reminderTimeIso;

  @HiveField(11)
  final String? linkedGoalId;

  @HiveField(12)
  final bool isArchived;

  @HiveField(13)
  final String createdAtIso;

  @HiveField(14)
  final String updatedAtIso;

  const HabitModel({
    required this.id,
    required this.name,
    this.description,
    required this.iconCodePoint,
    required this.colorValue,
    required this.category,
    required this.frequencyName,
    this.target = 1,
    this.preferredTimeIso,
    this.reminderEnabled = false,
    this.reminderTimeIso,
    this.linkedGoalId,
    this.isArchived = false,
    required this.createdAtIso,
    required this.updatedAtIso,
  });

  HabitEntity toEntity() {
    HabitFrequency frequency;
    try {
      frequency = HabitFrequency.values.byName(frequencyName);
    } catch (_) {
      frequency = HabitFrequency.daily;
    }

    return HabitEntity(
      id: id,
      name: name,
      description: description,
      iconCodePoint: iconCodePoint,
      colorValue: colorValue,
      category: category,
      frequency: frequency,
      target: target,
      preferredTime: preferredTimeIso != null
          ? DateTime.tryParse(preferredTimeIso!)
          : null,
      reminderEnabled: reminderEnabled,
      reminderTime: reminderTimeIso != null
          ? DateTime.tryParse(reminderTimeIso!)
          : null,
      linkedGoalId: linkedGoalId,
      isArchived: isArchived,
      createdAt: DateTime.tryParse(createdAtIso) ?? DateTime.now(),
      updatedAt: DateTime.tryParse(updatedAtIso) ?? DateTime.now(),
    );
  }

  factory HabitModel.fromEntity(HabitEntity entity) {
    return HabitModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      iconCodePoint: entity.iconCodePoint,
      colorValue: entity.colorValue,
      category: entity.category,
      frequencyName: entity.frequency.name,
      target: entity.target,
      preferredTimeIso: entity.preferredTime?.toIso8601String(),
      reminderEnabled: entity.reminderEnabled,
      reminderTimeIso: entity.reminderTime?.toIso8601String(),
      linkedGoalId: entity.linkedGoalId,
      isArchived: entity.isArchived,
      createdAtIso: entity.createdAt.toIso8601String(),
      updatedAtIso: entity.updatedAt.toIso8601String(),
    );
  }
}

class HabitModelAdapter extends TypeAdapter<HabitModel> {
  @override
  final int typeId = 50;

  @override
  HabitModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HabitModel(
      id: fields[0] as String,
      name: fields[1] as String,
      description: fields[2] as String?,
      iconCodePoint: fields[3] as int? ?? 0,
      colorValue: fields[4] as int? ?? 0,
      category: fields[5] as String? ?? 'General',
      frequencyName: fields[6] as String? ?? HabitFrequency.daily.name,
      target: fields[7] as int? ?? 1,
      preferredTimeIso: fields[8] as String?,
      reminderEnabled: fields[9] as bool? ?? false,
      reminderTimeIso: fields[10] as String?,
      linkedGoalId: fields[11] as String?,
      isArchived: fields[12] as bool? ?? false,
      createdAtIso: fields[13] as String? ?? DateTime.now().toIso8601String(),
      updatedAtIso: fields[14] as String? ?? DateTime.now().toIso8601String(),
    );
  }

  @override
  void write(BinaryWriter writer, HabitModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.iconCodePoint)
      ..writeByte(4)
      ..write(obj.colorValue)
      ..writeByte(5)
      ..write(obj.category)
      ..writeByte(6)
      ..write(obj.frequencyName)
      ..writeByte(7)
      ..write(obj.target)
      ..writeByte(8)
      ..write(obj.preferredTimeIso)
      ..writeByte(9)
      ..write(obj.reminderEnabled)
      ..writeByte(10)
      ..write(obj.reminderTimeIso)
      ..writeByte(11)
      ..write(obj.linkedGoalId)
      ..writeByte(12)
      ..write(obj.isArchived)
      ..writeByte(13)
      ..write(obj.createdAtIso)
      ..writeByte(14)
      ..write(obj.updatedAtIso);
  }
}
