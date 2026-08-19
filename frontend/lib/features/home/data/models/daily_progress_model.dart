import 'package:hive/hive.dart';

class DailyProgressModel {
  final String date; // YYYY-MM-DD format
  final int completedCount;
  final int totalCount;
  final int streakCount;

  const DailyProgressModel({
    required this.date,
    required this.completedCount,
    required this.totalCount,
    required this.streakCount,
  });

  DailyProgressModel copyWith({
    String? date,
    int? completedCount,
    int? totalCount,
    int? streakCount,
  }) {
    return DailyProgressModel(
      date: date ?? this.date,
      completedCount: completedCount ?? this.completedCount,
      totalCount: totalCount ?? this.totalCount,
      streakCount: streakCount ?? this.streakCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date,
        'completedCount': completedCount,
        'totalCount': totalCount,
        'streakCount': streakCount,
      };

  factory DailyProgressModel.fromJson(Map<String, dynamic> json) =>
      DailyProgressModel(
        date: json['date'] as String? ?? '',
        completedCount: json['completedCount'] as int? ?? 0,
        totalCount: json['totalCount'] as int? ?? 0,
        streakCount: json['streakCount'] as int? ?? 0,
      );
}

class DailyProgressModelAdapter extends TypeAdapter<DailyProgressModel> {
  @override
  final int typeId = 10;

  @override
  DailyProgressModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyProgressModel(
      date: fields[0] as String? ?? '',
      completedCount: fields[1] as int? ?? 0,
      totalCount: fields[2] as int? ?? 0,
      streakCount: fields[3] as int? ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, DailyProgressModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.date)
      ..writeByte(1)
      ..write(obj.completedCount)
      ..writeByte(2)
      ..write(obj.totalCount)
      ..writeByte(3)
      ..write(obj.streakCount);
  }
}
