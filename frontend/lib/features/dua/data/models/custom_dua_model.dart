import 'dart:convert';
import '../../domain/entities/custom_dua_entity.dart';

class CustomDuaModel extends CustomDuaEntity {
  const CustomDuaModel({
    super.id,
    required super.title,
    super.arabicText,
    super.transliteration,
    super.translation,
    super.reference,
    required super.categoryId,
    super.tags,
    super.reminderTime,
    super.saveTarget,
    super.targetCount,
    required super.createdAt,
  });

  factory CustomDuaModel.fromMap(Map<String, dynamic> map) {
    List<String> parsedTags = [];
    if (map['tags'] != null && (map['tags'] as String).isNotEmpty) {
      final raw = map['tags'] as String;
      if (raw.startsWith('[')) {
        try {
          final List<dynamic> decoded = jsonDecode(raw);
          parsedTags = decoded.map((e) => e.toString()).toList();
        } catch (_) {
          parsedTags =
              raw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        }
      } else {
        parsedTags =
            raw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      }
    }

    final saveTargetStr = map['save_target'] as String? ?? 'my_duas';
    final saveTarget = saveTargetStr == 'bookmarks'
        ? SaveTarget.bookmarks
        : SaveTarget.myDuas;

    return CustomDuaModel(
      id: map['id'] as int? ?? 0,
      title: map['title'] as String? ?? 'Custom Dua',
      arabicText: map['arabic_text'] as String?,
      transliteration: map['transliteration'] as String?,
      translation: map['translation'] as String?,
      reference: map['reference'] as String?,
      categoryId: map['category_id'] as int? ?? 1,
      tags: parsedTags,
      reminderTime: map['reminder_time'] as String?,
      saveTarget: saveTarget,
      targetCount: map['target_count'] as int?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'title': title,
      'arabic_text': arabicText,
      'transliteration': transliteration,
      'translation': translation,
      'reference': reference,
      'category_id': categoryId,
      'tags': tags.join(','),
      'reminder_time': reminderTime,
      'save_target': saveTarget == SaveTarget.bookmarks ? 'bookmarks' : 'my_duas',
      'target_count': targetCount,
      'created_at': createdAt.toIso8601String(),
    };
    if (id != 0) {
      map['id'] = id;
    }
    return map;
  }
}
