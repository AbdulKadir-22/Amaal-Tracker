import 'package:hive/hive.dart';

enum PrayerType {
  fajr,
  dhuhr,
  asr,
  maghrib,
  isha,
}

class PrayerTypeAdapter extends TypeAdapter<PrayerType> {
  @override
  final int typeId = 21;

  @override
  PrayerType read(BinaryReader reader) {
    final index = reader.readByte();
    return PrayerType.values[index];
  }

  @override
  void write(BinaryWriter writer, PrayerType obj) {
    writer.writeByte(obj.index);
  }
}
