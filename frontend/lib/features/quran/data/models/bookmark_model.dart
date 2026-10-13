import 'package:hive/hive.dart';
import '../../domain/entities/bookmark_entity.dart';

@HiveType(typeId: 60)
class BookmarkModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int surahId;

  @HiveField(2)
  final int ayahNumber;

  @HiveField(3)
  final int page;

  @HiveField(4)
  final String? note;

  @HiveField(5)
  final String createdAtIso;

  const BookmarkModel({
    required this.id,
    required this.surahId,
    required this.ayahNumber,
    required this.page,
    this.note,
    required this.createdAtIso,
  });

  BookmarkEntity toEntity() {
    return BookmarkEntity(
      id: id,
      surahId: surahId,
      ayahNumber: ayahNumber,
      page: page,
      note: note,
      createdAt: DateTime.tryParse(createdAtIso) ?? DateTime.now(),
    );
  }

  factory BookmarkModel.fromEntity(BookmarkEntity entity) {
    return BookmarkModel(
      id: entity.id,
      surahId: entity.surahId,
      ayahNumber: entity.ayahNumber,
      page: entity.page,
      note: entity.note,
      createdAtIso: entity.createdAt.toIso8601String(),
    );
  }
}

class BookmarkModelAdapter extends TypeAdapter<BookmarkModel> {
  @override
  final int typeId = 60;

  @override
  BookmarkModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BookmarkModel(
      id: fields[0] as String,
      surahId: fields[1] as int,
      ayahNumber: fields[2] as int,
      page: fields[3] as int,
      note: fields[4] as String?,
      createdAtIso: fields[5] as String? ?? DateTime.now().toIso8601String(),
    );
  }

  @override
  void write(BinaryWriter writer, BookmarkModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.surahId)
      ..writeByte(2)
      ..write(obj.ayahNumber)
      ..writeByte(3)
      ..write(obj.page)
      ..writeByte(4)
      ..write(obj.note)
      ..writeByte(5)
      ..write(obj.createdAtIso);
  }
}
