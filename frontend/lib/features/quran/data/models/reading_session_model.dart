import 'package:hive/hive.dart';
import '../../domain/entities/reading_session_entity.dart';

@HiveType(typeId: 62)
class ReadingSessionModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String startedAtIso;

  @HiveField(2)
  final String? endedAtIso;

  @HiveField(3)
  final int surahId;

  @HiveField(4)
  final int startAyah;

  @HiveField(5)
  final int endAyah;

  @HiveField(6)
  final int ayahsRead;

  @HiveField(7)
  final int durationSeconds;

  const ReadingSessionModel({
    required this.id,
    required this.startedAtIso,
    this.endedAtIso,
    required this.surahId,
    required this.startAyah,
    required this.endAyah,
    required this.ayahsRead,
    required this.durationSeconds,
  });

  ReadingSessionEntity toEntity() {
    return ReadingSessionEntity(
      id: id,
      startedAt: DateTime.tryParse(startedAtIso) ?? DateTime.now(),
      endedAt: endedAtIso != null ? DateTime.tryParse(endedAtIso!) : null,
      surahId: surahId,
      startAyah: startAyah,
      endAyah: endAyah,
      ayahsRead: ayahsRead,
      durationSeconds: durationSeconds,
    );
  }

  factory ReadingSessionModel.fromEntity(ReadingSessionEntity entity) {
    return ReadingSessionModel(
      id: entity.id,
      startedAtIso: entity.startedAt.toIso8601String(),
      endedAtIso: entity.endedAt?.toIso8601String(),
      surahId: entity.surahId,
      startAyah: entity.startAyah,
      endAyah: entity.endAyah,
      ayahsRead: entity.ayahsRead,
      durationSeconds: entity.durationSeconds,
    );
  }
}

class ReadingSessionModelAdapter extends TypeAdapter<ReadingSessionModel> {
  @override
  final int typeId = 62;

  @override
  ReadingSessionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReadingSessionModel(
      id: fields[0] as String,
      startedAtIso: fields[1] as String,
      endedAtIso: fields[2] as String?,
      surahId: fields[3] as int,
      startAyah: fields[4] as int,
      endAyah: fields[5] as int,
      ayahsRead: fields[6] as int,
      durationSeconds: fields[7] as int,
    );
  }

  @override
  void write(BinaryWriter writer, ReadingSessionModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.startedAtIso)
      ..writeByte(2)
      ..write(obj.endedAtIso)
      ..writeByte(3)
      ..write(obj.surahId)
      ..writeByte(4)
      ..write(obj.startAyah)
      ..writeByte(5)
      ..write(obj.endAyah)
      ..writeByte(6)
      ..write(obj.ayahsRead)
      ..writeByte(7)
      ..write(obj.durationSeconds);
  }
}
