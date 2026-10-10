import 'package:hive/hive.dart';
import '../../domain/entities/journal_entity.dart';

class JournalModel {
  final String id;
  final DateTime date;
  final String title;
  final String content;
  final List<String> keyReflections;
  final DateTime createdAt;
  final DateTime updatedAt;

  const JournalModel({
    required this.id,
    required this.date,
    required this.title,
    required this.content,
    required this.keyReflections,
    required this.createdAt,
    required this.updatedAt,
  });

  JournalEntity toEntity() {
    return JournalEntity(
      id: id,
      date: date,
      title: title,
      content: content,
      keyReflections: keyReflections,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory JournalModel.fromEntity(JournalEntity entity) {
    return JournalModel(
      id: entity.id,
      date: entity.date,
      title: entity.title,
      content: entity.content,
      keyReflections: entity.keyReflections,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}

class JournalModelAdapter extends TypeAdapter<JournalModel> {
  @override
  final int typeId = 40;

  @override
  JournalModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return JournalModel(
      id: fields[0] as String,
      date: DateTime.parse(fields[1] as String),
      title: fields[2] as String,
      content: fields[3] as String,
      keyReflections: (fields[4] as List?)?.cast<String>() ?? const [],
      createdAt: DateTime.parse(fields[5] as String),
      updatedAt: DateTime.parse(fields[6] as String),
    );
  }

  @override
  void write(BinaryWriter writer, JournalModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date.toIso8601String())
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.content)
      ..writeByte(4)
      ..write(obj.keyReflections)
      ..writeByte(5)
      ..write(obj.createdAt.toIso8601String())
      ..writeByte(6)
      ..write(obj.updatedAt.toIso8601String());
  }
}
