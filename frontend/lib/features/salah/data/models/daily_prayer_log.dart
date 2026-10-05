import 'package:hive/hive.dart';

class DailyPrayerLog {
  final DateTime date;
  final List<String> prayerEntryIds;
  final bool isPeriodMode;

  /// Coordinates the day's prayer times were calculated for.
  ///
  /// Null on records written before location support, or when the device had
  /// no location at all and the Kaaba fallback was used.
  final double? latitude;
  final double? longitude;

  const DailyPrayerLog({
    required this.date,
    required this.prayerEntryIds,
    this.isPeriodMode = false,
    this.latitude,
    this.longitude,
  });

  DailyPrayerLog copyWith({
    DateTime? date,
    List<String>? prayerEntryIds,
    bool? isPeriodMode,
    double? latitude,
    double? longitude,
  }) {
    return DailyPrayerLog(
      date: date ?? this.date,
      prayerEntryIds: prayerEntryIds ?? this.prayerEntryIds,
      isPeriodMode: isPeriodMode ?? this.isPeriodMode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'prayerEntryIds': prayerEntryIds,
        'isPeriodMode': isPeriodMode,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory DailyPrayerLog.fromJson(Map<String, dynamic> json) => DailyPrayerLog(
        date: DateTime.parse(json['date'] as String),
        prayerEntryIds: (json['prayerEntryIds'] as List?)?.cast<String>() ?? const [],
        isPeriodMode: json['isPeriodMode'] as bool? ?? false,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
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
      // Fields 3 and 4 are absent on records written before location support;
      // a missing key reads as null, which is exactly "unknown coordinates".
      latitude: fields[3] as double?,
      longitude: fields[4] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, DailyPrayerLog obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.date.toIso8601String())
      ..writeByte(1)
      ..write(obj.prayerEntryIds)
      ..writeByte(2)
      ..write(obj.isPeriodMode)
      ..writeByte(3)
      ..write(obj.latitude)
      ..writeByte(4)
      ..write(obj.longitude);
  }
}
