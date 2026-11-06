import 'package:hive/hive.dart';

class MenstrualCycleEntry {
  final DateTime startDate;
  final DateTime? endDate;

  const MenstrualCycleEntry({required this.startDate, this.endDate});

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
  final List<DateTime> activeDates;

  const MenstrualCycleModel({
    this.startDate,
    this.expectedEndDate,
    this.isActive = false,
    this.history = const [],
    this.activeDates = const [],
  });

  MenstrualCycleModel copyWith({
    DateTime? startDate,
    DateTime? expectedEndDate,
    bool? isActive,
    List<MenstrualCycleEntry>? history,
    List<DateTime>? activeDates,
  }) {
    return MenstrualCycleModel(
      startDate: startDate ?? this.startDate,
      expectedEndDate: expectedEndDate ?? this.expectedEndDate,
      isActive: isActive ?? this.isActive,
      history: history ?? this.history,
      activeDates: activeDates ?? this.activeDates,
    );
  }

  /// Helper to get all unique normalized dates (year, month, day) on which menstrual mode was active.
  /// Combines explicitly stored activeDates, current active cycle dates, and history entries.
  Set<DateTime> getAllActiveDateDays() {
    final days = <DateTime>{};
    for (final d in activeDates) {
      days.add(DateTime(d.year, d.month, d.day));
    }
    for (final entry in history) {
      final start = DateTime(entry.startDate.year, entry.startDate.month, entry.startDate.day);
      final end = entry.endDate != null
          ? DateTime(entry.endDate!.year, entry.endDate!.month, entry.endDate!.day)
          : start;
      DateTime cur = start;
      while (!cur.isAfter(end)) {
        days.add(cur);
        cur = cur.add(const Duration(days: 1));
      }
    }
    if (isActive && startDate != null) {
      final start = DateTime(startDate!.year, startDate!.month, startDate!.day);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      DateTime cur = start;
      while (!cur.isAfter(today)) {
        days.add(cur);
        cur = cur.add(const Duration(days: 1));
      }
    }
    return days;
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
      expectedEndDate: fields[1] != null
          ? DateTime.parse(fields[1] as String)
          : null,
      isActive: fields[2] as bool? ?? false,
      history: (fields[3] as List?)?.cast<MenstrualCycleEntry>() ?? [],
      activeDates: fields[4] != null
          ? (fields[4] as List)
              .map((e) => e is DateTime ? e : DateTime.parse(e as String))
              .toList()
          : const [],
    );
  }

  @override
  void write(BinaryWriter writer, MenstrualCycleModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.startDate?.toIso8601String())
      ..writeByte(1)
      ..write(obj.expectedEndDate?.toIso8601String())
      ..writeByte(2)
      ..write(obj.isActive)
      ..writeByte(3)
      ..write(obj.history)
      ..writeByte(4)
      ..write(obj.activeDates.map((d) => d.toIso8601String()).toList());
  }
}
