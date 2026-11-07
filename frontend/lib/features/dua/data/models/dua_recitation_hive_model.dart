import 'package:hive/hive.dart';

@HiveType(typeId: 81)
class DuaRecitationHiveModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String duaId;

  @HiveField(2)
  final bool isCustom;

  @HiveField(3)
  final DateTime recitedAt;

  DuaRecitationHiveModel({
    required this.id,
    required this.duaId,
    required this.isCustom,
    required this.recitedAt,
  });
}

class DuaRecitationHiveModelAdapter extends TypeAdapter<DuaRecitationHiveModel> {
  @override
  final int typeId = 81;

  @override
  DuaRecitationHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DuaRecitationHiveModel(
      id: fields[0] as String,
      duaId: fields[1] as String,
      isCustom: fields[2] as bool,
      recitedAt: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, DuaRecitationHiveModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.duaId)
      ..writeByte(2)
      ..write(obj.isCustom)
      ..writeByte(3)
      ..write(obj.recitedAt);
  }
}
