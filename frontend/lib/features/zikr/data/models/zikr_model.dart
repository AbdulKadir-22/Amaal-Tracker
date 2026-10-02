import 'package:hive/hive.dart';
import '../../domain/entities/zikr_entity.dart';

class ZikrModel {
  final String id;
  final String title;
  final String? arabic;
  final String? translation;
  final int targetCount;
  final int currentCount;
  final String? reminderTime;
  final List<String> repeatDays;
  final String? reminderLabel;
  final DateTime createdAt;
  final bool isCustom;

  const ZikrModel({
    required this.id,
    required this.title,
    this.arabic,
    this.translation,
    required this.targetCount,
    this.currentCount = 0,
    this.reminderTime,
    this.repeatDays = const [],
    this.reminderLabel,
    required this.createdAt,
    this.isCustom = true,
  });

  ZikrEntity toEntity() {
    return ZikrEntity(
      id: id,
      title: title,
      arabic: arabic,
      translation: translation,
      targetCount: targetCount,
      currentCount: currentCount,
      reminderTime: reminderTime,
      repeatDays: repeatDays,
      reminderLabel: reminderLabel,
      createdAt: createdAt,
      isCustom: isCustom,
    );
  }

  factory ZikrModel.fromEntity(ZikrEntity entity) {
    return ZikrModel(
      id: entity.id,
      title: entity.title,
      arabic: entity.arabic,
      translation: entity.translation,
      targetCount: entity.targetCount,
      currentCount: entity.currentCount,
      reminderTime: entity.reminderTime,
      repeatDays: entity.repeatDays,
      reminderLabel: entity.reminderLabel,
      createdAt: entity.createdAt,
      isCustom: entity.isCustom,
    );
  }
}

class ZikrModelAdapter extends TypeAdapter<ZikrModel> {
  @override
  final int typeId = 30;

  @override
  ZikrModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ZikrModel(
      id: fields[0] as String,
      title: fields[1] as String,
      arabic: fields[2] as String?,
      targetCount: fields[3] as int,
      currentCount: fields[4] as int? ?? 0,
      reminderTime: fields[5] as String?,
      repeatDays: (fields[6] as List?)?.cast<String>() ?? const [],
      reminderLabel: fields[7] as String?,
      createdAt: fields[8] != null
          ? DateTime.parse(fields[8] as String)
          : DateTime.now(),
      isCustom: fields[9] as bool? ?? true,
      translation: fields[10] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ZikrModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.arabic)
      ..writeByte(3)
      ..write(obj.targetCount)
      ..writeByte(4)
      ..write(obj.currentCount)
      ..writeByte(5)
      ..write(obj.reminderTime)
      ..writeByte(6)
      ..write(obj.repeatDays)
      ..writeByte(7)
      ..write(obj.reminderLabel)
      ..writeByte(8)
      ..write(obj.createdAt.toIso8601String())
      ..writeByte(9)
      ..write(obj.isCustom)
      ..writeByte(10)
      ..write(obj.translation);
  }
}
