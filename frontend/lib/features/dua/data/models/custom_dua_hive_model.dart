import 'package:hive/hive.dart';
import '../../domain/entities/custom_dua_entity.dart';

@HiveType(typeId: 80)
class CustomDuaHiveModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String? arabicText;

  @HiveField(3)
  final String? transliteration;

  @HiveField(4)
  final String? translation;

  @HiveField(5)
  final String? reference;

  @HiveField(6)
  final String categoryId;

  @HiveField(7)
  final List<String> tags;

  @HiveField(8)
  final String? reminderTime;

  @HiveField(9)
  final String saveTarget; // 'myDuas' or 'bookmarks'

  @HiveField(10)
  final int? targetCount;

  @HiveField(11)
  final DateTime createdAt;

  @HiveField(12)
  final DateTime? updatedAt;

  CustomDuaHiveModel({
    required this.id,
    required this.title,
    this.arabicText,
    this.transliteration,
    this.translation,
    this.reference,
    required this.categoryId,
    this.tags = const [],
    this.reminderTime,
    this.saveTarget = 'myDuas',
    this.targetCount,
    required this.createdAt,
    this.updatedAt,
  });

  factory CustomDuaHiveModel.fromEntity(CustomDuaEntity entity) {
    return CustomDuaHiveModel(
      id: entity.id,
      title: entity.title,
      arabicText: entity.arabicText,
      transliteration: entity.transliteration,
      translation: entity.translation,
      reference: entity.reference,
      categoryId: entity.categoryId,
      tags: entity.tags,
      reminderTime: entity.reminderTime,
      saveTarget: entity.saveTarget == SaveTarget.bookmarks ? 'bookmarks' : 'myDuas',
      targetCount: entity.targetCount,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  CustomDuaEntity toEntity() {
    return CustomDuaEntity(
      id: id,
      title: title,
      arabicText: arabicText,
      transliteration: transliteration,
      translation: translation,
      reference: reference,
      categoryId: categoryId,
      tags: tags,
      reminderTime: reminderTime,
      saveTarget: saveTarget == 'bookmarks' ? SaveTarget.bookmarks : SaveTarget.myDuas,
      targetCount: targetCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

class CustomDuaHiveModelAdapter extends TypeAdapter<CustomDuaHiveModel> {
  @override
  final int typeId = 80;

  @override
  CustomDuaHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CustomDuaHiveModel(
      id: fields[0] as String,
      title: fields[1] as String,
      arabicText: fields[2] as String?,
      transliteration: fields[3] as String?,
      translation: fields[4] as String?,
      reference: fields[5] as String?,
      categoryId: fields[6] as String? ?? 'cat_1',
      tags: (fields[7] as List?)?.cast<String>() ?? const [],
      reminderTime: fields[8] as String?,
      saveTarget: fields[9] as String? ?? 'myDuas',
      targetCount: fields[10] as int?,
      createdAt: fields[11] as DateTime? ?? DateTime.now(),
      updatedAt: fields[12] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, CustomDuaHiveModel obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.arabicText)
      ..writeByte(3)
      ..write(obj.transliteration)
      ..writeByte(4)
      ..write(obj.translation)
      ..writeByte(5)
      ..write(obj.reference)
      ..writeByte(6)
      ..write(obj.categoryId)
      ..writeByte(7)
      ..write(obj.tags)
      ..writeByte(8)
      ..write(obj.reminderTime)
      ..writeByte(9)
      ..write(obj.saveTarget)
      ..writeByte(10)
      ..write(obj.targetCount)
      ..writeByte(11)
      ..write(obj.createdAt)
      ..writeByte(12)
      ..write(obj.updatedAt);
  }
}
