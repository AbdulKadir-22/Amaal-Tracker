import 'dart:convert';
import 'package:hive/hive.dart';
import '../../domain/entities/nafl_prayer_entity.dart';

class NaflPrayerModel {
  final String id;
  final String name;
  final String shortDescription;
  final String iconKey;
  final String recommendationLabel;
  final String categoryLabel;
  final String bestTimeTitle;
  final String? bestTimeExample;
  final String rakatLabel;
  final int minRakat;
  final int maxRakat;
  final int defaultRakat;
  final int rakatStep;
  final String virtuesText;
  final String scholarlyNote;
  final String howToPrayJson;
  final String fullGuide;
  final int sortOrder;

  const NaflPrayerModel({
    required this.id,
    required this.name,
    required this.shortDescription,
    required this.iconKey,
    required this.recommendationLabel,
    this.categoryLabel = 'Nafl Prayer',
    required this.bestTimeTitle,
    this.bestTimeExample,
    required this.rakatLabel,
    required this.minRakat,
    required this.maxRakat,
    required this.defaultRakat,
    this.rakatStep = 2,
    required this.virtuesText,
    required this.scholarlyNote,
    required this.howToPrayJson,
    required this.fullGuide,
    required this.sortOrder,
  });

  NaflPrayerEntity toEntity() {
    List<NaflStepEntity> steps = const [];
    try {
      final decoded = jsonDecode(howToPrayJson) as List<dynamic>;
      steps = decoded
          .map((item) => NaflStepEntity.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {}

    return NaflPrayerEntity(
      id: id,
      name: name,
      shortDescription: shortDescription,
      iconKey: iconKey,
      recommendationLabel: recommendationLabel,
      categoryLabel: categoryLabel,
      bestTimeTitle: bestTimeTitle,
      bestTimeExample: bestTimeExample,
      rakatLabel: rakatLabel,
      minRakat: minRakat,
      maxRakat: maxRakat,
      defaultRakat: defaultRakat,
      rakatStep: rakatStep,
      virtuesText: virtuesText,
      scholarlyNote: scholarlyNote,
      howToPray: steps,
      fullGuide: fullGuide,
      sortOrder: sortOrder,
    );
  }

  factory NaflPrayerModel.fromEntity(NaflPrayerEntity entity) {
    final stepsJson = jsonEncode(entity.howToPray.map((s) => s.toJson()).toList());
    return NaflPrayerModel(
      id: entity.id,
      name: entity.name,
      shortDescription: entity.shortDescription,
      iconKey: entity.iconKey,
      recommendationLabel: entity.recommendationLabel,
      categoryLabel: entity.categoryLabel,
      bestTimeTitle: entity.bestTimeTitle,
      bestTimeExample: entity.bestTimeExample,
      rakatLabel: entity.rakatLabel,
      minRakat: entity.minRakat,
      maxRakat: entity.maxRakat,
      defaultRakat: entity.defaultRakat,
      rakatStep: entity.rakatStep,
      virtuesText: entity.virtuesText,
      scholarlyNote: entity.scholarlyNote,
      howToPrayJson: stepsJson,
      fullGuide: entity.fullGuide,
      sortOrder: entity.sortOrder,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'shortDescription': shortDescription,
        'iconKey': iconKey,
        'recommendationLabel': recommendationLabel,
        'categoryLabel': categoryLabel,
        'bestTimeTitle': bestTimeTitle,
        'bestTimeExample': bestTimeExample,
        'rakatLabel': rakatLabel,
        'minRakat': minRakat,
        'maxRakat': maxRakat,
        'defaultRakat': defaultRakat,
        'rakatStep': rakatStep,
        'virtuesText': virtuesText,
        'scholarlyNote': scholarlyNote,
        'howToPrayJson': howToPrayJson,
        'fullGuide': fullGuide,
        'sortOrder': sortOrder,
      };

  factory NaflPrayerModel.fromJson(Map<String, dynamic> json) => NaflPrayerModel(
        id: json['id'] as String,
        name: json['name'] as String,
        shortDescription: json['shortDescription'] as String,
        iconKey: json['iconKey'] as String,
        recommendationLabel: json['recommendationLabel'] as String,
        categoryLabel: json['categoryLabel'] as String? ?? 'Nafl Prayer',
        bestTimeTitle: json['bestTimeTitle'] as String,
        bestTimeExample: json['bestTimeExample'] as String?,
        rakatLabel: json['rakatLabel'] as String,
        minRakat: json['minRakat'] as int,
        maxRakat: json['maxRakat'] as int,
        defaultRakat: json['defaultRakat'] as int,
        rakatStep: json['rakatStep'] as int? ?? 2,
        virtuesText: json['virtuesText'] as String,
        scholarlyNote: json['scholarlyNote'] as String,
        howToPrayJson: json['howToPrayJson'] as String,
        fullGuide: json['fullGuide'] as String,
        sortOrder: json['sortOrder'] as int,
      );
}

class NaflPrayerModelAdapter extends TypeAdapter<NaflPrayerModel> {
  @override
  final int typeId = 25;

  @override
  NaflPrayerModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NaflPrayerModel(
      id: fields[0] as String,
      name: fields[1] as String,
      shortDescription: fields[2] as String,
      iconKey: fields[3] as String,
      recommendationLabel: fields[4] as String,
      categoryLabel: (fields[5] as String?) ?? 'Nafl Prayer',
      bestTimeTitle: fields[6] as String,
      bestTimeExample: fields[7] as String?,
      rakatLabel: fields[8] as String,
      minRakat: fields[9] as int,
      maxRakat: fields[10] as int,
      defaultRakat: fields[11] as int,
      rakatStep: (fields[12] as int?) ?? 2,
      virtuesText: fields[13] as String,
      scholarlyNote: fields[14] as String,
      howToPrayJson: fields[15] as String,
      fullGuide: fields[16] as String,
      sortOrder: fields[17] as int,
    );
  }

  @override
  void write(BinaryWriter writer, NaflPrayerModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.shortDescription)
      ..writeByte(3)
      ..write(obj.iconKey)
      ..writeByte(4)
      ..write(obj.recommendationLabel)
      ..writeByte(5)
      ..write(obj.categoryLabel)
      ..writeByte(6)
      ..write(obj.bestTimeTitle)
      ..writeByte(7)
      ..write(obj.bestTimeExample)
      ..writeByte(8)
      ..write(obj.rakatLabel)
      ..writeByte(9)
      ..write(obj.minRakat)
      ..writeByte(10)
      ..write(obj.maxRakat)
      ..writeByte(11)
      ..write(obj.defaultRakat)
      ..writeByte(12)
      ..write(obj.rakatStep)
      ..writeByte(13)
      ..write(obj.virtuesText)
      ..writeByte(14)
      ..write(obj.scholarlyNote)
      ..writeByte(15)
      ..write(obj.howToPrayJson)
      ..writeByte(16)
      ..write(obj.fullGuide)
      ..writeByte(17)
      ..write(obj.sortOrder);
  }
}
