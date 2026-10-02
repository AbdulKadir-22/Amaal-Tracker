import 'package:hive/hive.dart';
import '../../domain/entities/zikr_reminder_entity.dart';

class ZikrReminderModel {
  final String id;
  final String zikrId;
  final String time;
  final List<String> repeatDays;
  final String? label;
  final bool enabled;

  const ZikrReminderModel({
    required this.id,
    required this.zikrId,
    required this.time,
    required this.repeatDays,
    this.label,
    this.enabled = true,
  });

  ZikrReminderEntity toEntity() {
    return ZikrReminderEntity(
      id: id,
      zikrId: zikrId,
      time: time,
      repeatDays: repeatDays,
      label: label,
      enabled: enabled,
    );
  }

  factory ZikrReminderModel.fromEntity(ZikrReminderEntity entity) {
    return ZikrReminderModel(
      id: entity.id,
      zikrId: entity.zikrId,
      time: entity.time,
      repeatDays: entity.repeatDays,
      label: entity.label,
      enabled: entity.enabled,
    );
  }
}

class ZikrReminderModelAdapter extends TypeAdapter<ZikrReminderModel> {
  @override
  final int typeId = 32;

  @override
  ZikrReminderModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ZikrReminderModel(
      id: fields[0] as String,
      zikrId: fields[1] as String,
      time: fields[2] as String,
      repeatDays: (fields[3] as List?)?.cast<String>() ?? const [],
      label: fields[4] as String?,
      enabled: fields[5] as bool? ?? true,
    );
  }

  @override
  void write(BinaryWriter writer, ZikrReminderModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.zikrId)
      ..writeByte(2)
      ..write(obj.time)
      ..writeByte(3)
      ..write(obj.repeatDays)
      ..writeByte(4)
      ..write(obj.label)
      ..writeByte(5)
      ..write(obj.enabled);
  }
}
