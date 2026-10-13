import 'package:hive/hive.dart';
import '../../domain/entities/reading_progress_entity.dart';

@HiveType(typeId: 61)
class ReadingProgressModel {
  @HiveField(0)
  final int lastSurahId;

  @HiveField(1)
  final int lastAyahNumber;

  @HiveField(2)
  final int lastPage;

  @HiveField(3)
  final int lastJuz;

  @HiveField(4)
  final int totalAyahsRead;

  @HiveField(5)
  final String updatedAtIso;

  const ReadingProgressModel({
    required this.lastSurahId,
    required this.lastAyahNumber,
    required this.lastPage,
    required this.lastJuz,
    required this.totalAyahsRead,
    required this.updatedAtIso,
  });

  ReadingProgressEntity toEntity() {
    return ReadingProgressEntity(
      lastSurahId: lastSurahId,
      lastAyahNumber: lastAyahNumber,
      lastPage: lastPage,
      lastJuz: lastJuz,
      totalAyahsRead: totalAyahsRead,
      updatedAt: DateTime.tryParse(updatedAtIso) ?? DateTime.now(),
    );
  }

  factory ReadingProgressModel.fromEntity(ReadingProgressEntity entity) {
    return ReadingProgressModel(
      lastSurahId: entity.lastSurahId,
      lastAyahNumber: entity.lastAyahNumber,
      lastPage: entity.lastPage,
      lastJuz: entity.lastJuz,
      totalAyahsRead: entity.totalAyahsRead,
      updatedAtIso: entity.updatedAt.toIso8601String(),
    );
  }
}

class ReadingProgressModelAdapter extends TypeAdapter<ReadingProgressModel> {
  @override
  final int typeId = 61;

  @override
  ReadingProgressModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReadingProgressModel(
      lastSurahId: fields[0] as int,
      lastAyahNumber: fields[1] as int,
      lastPage: fields[2] as int,
      lastJuz: fields[3] as int,
      totalAyahsRead: fields[4] as int,
      updatedAtIso: fields[5] as String? ?? DateTime.now().toIso8601String(),
    );
  }

  @override
  void write(BinaryWriter writer, ReadingProgressModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.lastSurahId)
      ..writeByte(1)
      ..write(obj.lastAyahNumber)
      ..writeByte(2)
      ..write(obj.lastPage)
      ..writeByte(3)
      ..write(obj.lastJuz)
      ..writeByte(4)
      ..write(obj.totalAyahsRead)
      ..writeByte(5)
      ..write(obj.updatedAtIso);
  }
}
