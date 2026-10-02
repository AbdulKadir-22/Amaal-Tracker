import 'package:hive/hive.dart';
import '../../domain/entities/zikr_reminder_entity.dart';

class ZikrReminderModel {
  final String id;
  final String zikrId;
  final String title;
  final String? description;
  final String time;
  final List<String> repeatDays;
  final String? label;
  final bool enabled;
  final String? iconName;

  const ZikrReminderModel({
    required this.id,
    required this.zikrId,
    required this.title,
    this.description,
    required this.time,
    required this.repeatDays,
    this.label,
    this.enabled = true,
    this.iconName,
  });

  ZikrReminderEntity toEntity() {
    return ZikrReminderEntity(
      id: id,
      zikrId: zikrId,
      title: title,
      description: description,
      time: time,
      repeatDays: repeatDays,
      label: label,
      enabled: enabled,
      iconName: iconName,
    );
  }

  factory ZikrReminderModel.fromEntity(ZikrReminderEntity entity) {
    return ZikrReminderModel(
      id: entity.id,
      zikrId: entity.zikrId,
      title: entity.title,
      description: entity.description,
      time: entity.time,
      repeatDays: entity.repeatDays,
      label: entity.label,
      enabled: entity.enabled,
      iconName: entity.iconName,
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
      title: fields[6] as String? ?? 'Dhikr Reminder',
      description: fields[7] as String?,
      iconName: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ZikrReminderModel obj) {
    writer
      ..writeByte(9)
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
      ..write(obj.enabled)
      ..writeByte(6)
      ..write(obj.title)
      ..writeByte(7)
      ..write(obj.description)
      ..writeByte(8)
      ..write(obj.iconName);
  }
}
