import 'package:hive/hive.dart';
import '../../domain/entities/nafl_log_entity.dart';

class NaflLogModel {
  final String id;
  final String prayerId;
  final String dateKey;
  final int rakat;
  final String? note;
  final DateTime createdAt;

  const NaflLogModel({
    required this.id,
    required this.prayerId,
    required this.dateKey,
    required this.rakat,
    this.note,
    required this.createdAt,
  });

  NaflLogEntity toEntity() => NaflLogEntity(
        id: id,
        prayerId: prayerId,
        dateKey: dateKey,
        rakat: rakat,
        note: note,
        createdAt: createdAt,
      );

  factory NaflLogModel.fromEntity(NaflLogEntity entity) => NaflLogModel(
        id: entity.id,
        prayerId: entity.prayerId,
        dateKey: entity.dateKey,
        rakat: entity.rakat,
        note: entity.note,
        createdAt: entity.createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'prayerId': prayerId,
        'dateKey': dateKey,
        'rakat': rakat,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory NaflLogModel.fromJson(Map<String, dynamic> json) => NaflLogModel(
        id: json['id'] as String,
        prayerId: json['prayerId'] as String,
        dateKey: json['dateKey'] as String,
        rakat: json['rakat'] as int,
        note: json['note'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class NaflLogModelAdapter extends TypeAdapter<NaflLogModel> {
  @override
  final int typeId = 26;

  @override
  NaflLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NaflLogModel(
      id: fields[0] as String,
      prayerId: fields[1] as String,
      dateKey: fields[2] as String,
      rakat: fields[3] as int,
      note: fields[4] as String?,
      createdAt: DateTime.parse(fields[5] as String),
    );
  }

  @override
  void write(BinaryWriter writer, NaflLogModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.prayerId)
      ..writeByte(2)
      ..write(obj.dateKey)
      ..writeByte(3)
      ..write(obj.rakat)
      ..writeByte(4)
      ..write(obj.note)
      ..writeByte(5)
      ..write(obj.createdAt.toIso8601String());
  }
}
