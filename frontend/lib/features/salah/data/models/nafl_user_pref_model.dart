import 'package:hive/hive.dart';
import '../../domain/entities/nafl_user_pref_entity.dart';

class NaflUserPrefModel {
  final String prayerId;
  final bool isFavorite;
  final int? weeklyGoal;

  const NaflUserPrefModel({
    required this.prayerId,
    this.isFavorite = false,
    this.weeklyGoal,
  });

  NaflUserPrefEntity toEntity() => NaflUserPrefEntity(
        prayerId: prayerId,
        isFavorite: isFavorite,
        weeklyGoal: weeklyGoal,
      );

  factory NaflUserPrefModel.fromEntity(NaflUserPrefEntity entity) =>
      NaflUserPrefModel(
        prayerId: entity.prayerId,
        isFavorite: entity.isFavorite,
        weeklyGoal: entity.weeklyGoal,
      );

  Map<String, dynamic> toJson() => {
        'prayerId': prayerId,
        'isFavorite': isFavorite,
        'weeklyGoal': weeklyGoal,
      };

  factory NaflUserPrefModel.fromJson(Map<String, dynamic> json) =>
      NaflUserPrefModel(
        prayerId: json['prayerId'] as String,
        isFavorite: json['isFavorite'] as bool? ?? false,
        weeklyGoal: json['weeklyGoal'] as int?,
      );
}

class NaflUserPrefModelAdapter extends TypeAdapter<NaflUserPrefModel> {
  @override
  final int typeId = 27;

  @override
  NaflUserPrefModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NaflUserPrefModel(
      prayerId: fields[0] as String,
      isFavorite: fields[1] as bool? ?? false,
      weeklyGoal: fields[2] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, NaflUserPrefModel obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.prayerId)
      ..writeByte(1)
      ..write(obj.isFavorite)
      ..writeByte(2)
      ..write(obj.weeklyGoal);
  }
}
