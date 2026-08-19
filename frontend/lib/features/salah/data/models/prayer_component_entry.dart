import 'package:hive/hive.dart';

class PrayerComponentEntry {
  final bool isSunnah;
  final int totalRakats;
  final int completedRakats;
  final bool performedAlone;

  const PrayerComponentEntry({
    required this.isSunnah,
    required this.totalRakats,
    required this.completedRakats,
    required this.performedAlone,
  });

  PrayerComponentEntry copyWith({
    bool? isSunnah,
    int? totalRakats,
    int? completedRakats,
    bool? performedAlone,
  }) {
    return PrayerComponentEntry(
      isSunnah: isSunnah ?? this.isSunnah,
      totalRakats: totalRakats ?? this.totalRakats,
      completedRakats: completedRakats ?? this.completedRakats,
      performedAlone: performedAlone ?? this.performedAlone,
    );
  }

  Map<String, dynamic> toJson() => {
        'isSunnah': isSunnah,
        'totalRakats': totalRakats,
        'completedRakats': completedRakats,
        'performedAlone': performedAlone,
      };

  factory PrayerComponentEntry.fromJson(Map<String, dynamic> json) =>
      PrayerComponentEntry(
        isSunnah: json['isSunnah'] as bool? ?? false,
        totalRakats: json['totalRakats'] as int? ?? 0,
        completedRakats: json['completedRakats'] as int? ?? 0,
        performedAlone: json['performedAlone'] as bool? ?? true,
      );
}

class PrayerComponentEntryAdapter extends TypeAdapter<PrayerComponentEntry> {
  @override
  final int typeId = 22;

  @override
  PrayerComponentEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PrayerComponentEntry(
      isSunnah: fields[0] as bool? ?? false,
      totalRakats: fields[1] as int? ?? 0,
      completedRakats: fields[2] as int? ?? 0,
      performedAlone: fields[3] as bool? ?? true,
    );
  }

  @override
  void write(BinaryWriter writer, PrayerComponentEntry obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.isSunnah)
      ..writeByte(1)
      ..write(obj.totalRakats)
      ..writeByte(2)
      ..write(obj.completedRakats)
      ..writeByte(3)
      ..write(obj.performedAlone);
  }
}
