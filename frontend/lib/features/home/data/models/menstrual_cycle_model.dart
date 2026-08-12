import 'package:hive/hive.dart';

class MenstrualCycleEntry {
  final DateTime startDate;
  final DateTime? endDate;

  const MenstrualCycleEntry({
    required this.startDate,
    this.endDate,
  });

  Map<String, dynamic> toJson() => {
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
      };

  factory MenstrualCycleEntry.fromJson(Map<String, dynamic> json) =>
      MenstrualCycleEntry(
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: json['endDate'] != null
            ? DateTime.parse(json['endDate'] as String)
            : null,
      );
}

class MenstrualCycleModel {
  final DateTime? startDate;
  final DateTime? expectedEndDate;
  final bool isActive;
  final List<MenstrualCycleEntry> history;

  const MenstrualCycleModel({
    this.startDate,
    this.expectedEndDate,
    this.isActive = false,
    this.history = const [],
  });

  MenstrualCycleModel copyWith({
    DateTime? startDate,
    DateTime? expectedEndDate,
    bool? isActive,
    List<MenstrualCycleEntry>? history,
  }) {
    return MenstrualCycleModel(
      startDate: startDate ?? this.startDate,
      expectedEndDate: expectedEndDate ?? this.expectedEndDate,
      isActive: isActive ?? this.isActive,
      history: history ?? this.history,
    );
  }
}

class MenstrualCycleEntryAdapter extends TypeAdapter<MenstrualCycleEntry> {
  @override
  final int typeId = 12;

  @override
  MenstrualCycleEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MenstrualCycleEntry(
      startDate: DateTime.parse(fields[0] as String),
      endDate: fields[1] != null ? DateTime.parse(fields[1] as String) : null,
    );
  }

  @override
  void write(BinaryWriter writer, MenstrualCycleEntry obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.startDate.toIso8601String())
      ..writeByte(1)
      ..write(obj.endDate?.toIso8601String());
  }
}

class MenstrualCycleModelAdapter extends TypeAdapter<MenstrualCycleModel> {
  @override
  final int typeId = 11;

  @override
  MenstrualCycleModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MenstrualCycleModel(
      startDate: fields[0] != null ? DateTime.parse(fields[0] as String) : null,
      expectedEndDate:
          fields[1] != null ? DateTime.parse(fields[1] as String) : null,
      isActive: fields[2] as bool? ?? false,
      history: (fields[3] as List?)?.cast<MenstrualCycleEntry>() ?? [],
    );
  }

  @override
  void write(BinaryWriter writer, MenstrualCycleModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.startDate?.toIso8601String())
      ..writeByte(1)
      ..write(obj.expectedEndDate?.toIso8601String())
      ..writeByte(2)
      ..write(obj.isActive)
      ..writeByte(3)
      ..write(obj.history);
  }
}
