import 'package:hive/hive.dart';

enum PrayerStatus {
  notStarted,
  inProgress,
  completed,
  missed,
  qadha,
  exempted,
}

class PrayerStatusAdapter extends TypeAdapter<PrayerStatus> {
  @override
  final int typeId = 20;

  @override
  PrayerStatus read(BinaryReader reader) {
    final index = reader.readByte();
    return PrayerStatus.values[index];
  }

  @override
  void write(BinaryWriter writer, PrayerStatus obj) {
    writer.writeByte(obj.index);
  }
}
