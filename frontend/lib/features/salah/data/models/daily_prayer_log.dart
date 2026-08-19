import 'package:hive/hive.dart';

class DailyPrayerLog {
  final DateTime date;
  final List<String> prayerEntryIds;
  final bool isPeriodMode;

  const DailyPrayerLog({
    required this.date,
    required this.prayerEntryIds,
    this.isPeriodMode = false,
  });

  DailyPrayerLog copyWith({
    DateTime? date,
    List<String>? prayerEntryIds,
    bool? isPeriodMode,
  }) {
    return DailyPrayerLog(
      date: date ?? this.date,
      prayerEntryIds: prayerEntryIds ?? this.prayerEntryIds,
      isPeriodMode: isPeriodMode ?? this.isPeriodMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'prayerEntryIds': prayerEntryIds,
        'isPeriodMode': isPeriodMode,
      };

  factory DailyPrayerLog.fromJson(Map<String, dynamic> json) => DailyPrayerLog(
        date: DateTime.parse(json['date'] as String),
        prayerEntryIds: (json['prayerEntryIds'] as List?)?.cast<String>() ?? const [],
        isPeriodMode: json['isPeriodMode'] as bool? ?? false,
      );
}

class DailyPrayerLogAdapter extends TypeAdapter<DailyPrayerLog> {
  @override
  final int typeId = 24;

  @override
  DailyPrayerLog read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyPrayerLog(
      date: DateTime.parse(fields[0] as String),
      prayerEntryIds: (fields[1] as List?)?.cast<String>() ?? const [],
      isPeriodMode: fields[2] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, DailyPrayerLog obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.date.toIso8601String())
      ..writeByte(1)
      ..write(obj.prayerEntryIds)
      ..writeByte(2)
      ..write(obj.isPeriodMode);
  }
}
