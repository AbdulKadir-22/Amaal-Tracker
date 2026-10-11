import 'package:hive/hive.dart';
import '../../domain/entities/habit_log_entity.dart';
import '../../domain/enums/habit_log_status.dart';

@HiveType(typeId: 51)
class HabitLogModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String habitId;

  @HiveField(2)
  final String dateIso;

  @HiveField(3)
  final String statusName;

  @HiveField(4)
  final String timestampIso;

  const HabitLogModel({
    required this.id,
    required this.habitId,
    required this.dateIso,
    required this.statusName,
    required this.timestampIso,
  });

  HabitLogEntity toEntity() {
    HabitLogStatus status;
    try {
      status = HabitLogStatus.values.byName(statusName);
    } catch (_) {
      status = HabitLogStatus.completed;
    }

    final parsedDate = DateTime.tryParse(dateIso) ?? DateTime.now();
    final normalisedDate = DateTime(
      parsedDate.year,
      parsedDate.month,
      parsedDate.day,
    );

    return HabitLogEntity(
      id: id,
      habitId: habitId,
      date: normalisedDate,
      status: status,
      timestamp: DateTime.tryParse(timestampIso) ?? DateTime.now(),
    );
  }

  factory HabitLogModel.fromEntity(HabitLogEntity entity) {
    final normalisedDate = DateTime(
      entity.date.year,
      entity.date.month,
      entity.date.day,
    );
    return HabitLogModel(
      id: entity.id,
      habitId: entity.habitId,
      dateIso: normalisedDate.toIso8601String(),
      statusName: entity.status.name,
      timestampIso: entity.timestamp.toIso8601String(),
    );
  }
}

class HabitLogModelAdapter extends TypeAdapter<HabitLogModel> {
  @override
  final int typeId = 51;

  @override
  HabitLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HabitLogModel(
      id: fields[0] as String,
      habitId: fields[1] as String,
      dateIso: fields[2] as String,
      statusName: fields[3] as String? ?? HabitLogStatus.completed.name,
      timestampIso: fields[4] as String? ?? DateTime.now().toIso8601String(),
    );
  }

  @override
  void write(BinaryWriter writer, HabitLogModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.habitId)
      ..writeByte(2)
      ..write(obj.dateIso)
      ..writeByte(3)
      ..write(obj.statusName)
      ..writeByte(4)
      ..write(obj.timestampIso);
  }
}
