import 'package:hive/hive.dart';
import '../../domain/entities/zikr_history_entity.dart';

class ZikrHistoryModel {
  final String id;
  final String zikrId;
  final int count;
  final DateTime timestamp;
  final String date;

  const ZikrHistoryModel({
    required this.id,
    required this.zikrId,
    required this.count,
    required this.timestamp,
    required this.date,
  });

  ZikrHistoryEntity toEntity() {
    return ZikrHistoryEntity(
      id: id,
      zikrId: zikrId,
      count: count,
      timestamp: timestamp,
      date: date,
    );
  }

  factory ZikrHistoryModel.fromEntity(ZikrHistoryEntity entity) {
    return ZikrHistoryModel(
      id: entity.id,
      zikrId: entity.zikrId,
      count: entity.count,
      timestamp: entity.timestamp,
      date: entity.date,
    );
  }
}

class ZikrHistoryModelAdapter extends TypeAdapter<ZikrHistoryModel> {
  @override
  final int typeId = 31;

  @override
  ZikrHistoryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ZikrHistoryModel(
      id: fields[0] as String,
      zikrId: fields[1] as String,
      count: fields[2] as int,
      timestamp: fields[3] != null
          ? DateTime.parse(fields[3] as String)
          : DateTime.now(),
      date: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ZikrHistoryModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.zikrId)
      ..writeByte(2)
      ..write(obj.count)
      ..writeByte(3)
      ..write(obj.timestamp.toIso8601String())
      ..writeByte(4)
      ..write(obj.date);
  }
}
