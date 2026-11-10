import 'package:hive/hive.dart';

@HiveType(typeId: 71)
class ScheduledNotificationLedgerModel extends HiveObject {
  @HiveField(0)
  final int notificationId;

  @HiveField(1)
  final DateTime fireAt;

  @HiveField(2)
  final String title;

  @HiveField(3)
  final String body;

  @HiveField(4)
  final int categoryIndex;

  @HiveField(5)
  final int subtypeIndex;

  @HiveField(6)
  final String route;

  @HiveField(7)
  final String? payloadJson;

  ScheduledNotificationLedgerModel({
    required this.notificationId,
    required this.fireAt,
    required this.title,
    required this.body,
    required this.categoryIndex,
    required this.subtypeIndex,
    required this.route,
    this.payloadJson,
  });

  ScheduledNotificationLedgerModel copyWith({
    int? notificationId,
    DateTime? fireAt,
    String? title,
    String? body,
    int? categoryIndex,
    int? subtypeIndex,
    String? route,
    String? payloadJson,
  }) {
    return ScheduledNotificationLedgerModel(
      notificationId: notificationId ?? this.notificationId,
      fireAt: fireAt ?? this.fireAt,
      title: title ?? this.title,
      body: body ?? this.body,
      categoryIndex: categoryIndex ?? this.categoryIndex,
      subtypeIndex: subtypeIndex ?? this.subtypeIndex,
      route: route ?? this.route,
      payloadJson: payloadJson ?? this.payloadJson,
    );
  }
}

class ScheduledNotificationLedgerModelAdapter
    extends TypeAdapter<ScheduledNotificationLedgerModel> {
  @override
  final int typeId = 71;

  @override
  ScheduledNotificationLedgerModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ScheduledNotificationLedgerModel(
      notificationId: fields[0] as int,
      fireAt: fields[1] as DateTime,
      title: fields[2] as String,
      body: fields[3] as String,
      categoryIndex: fields[4] as int,
      subtypeIndex: fields[5] as int,
      route: fields[6] as String,
      payloadJson: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ScheduledNotificationLedgerModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.notificationId)
      ..writeByte(1)
      ..write(obj.fireAt)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.body)
      ..writeByte(4)
      ..write(obj.categoryIndex)
      ..writeByte(5)
      ..write(obj.subtypeIndex)
      ..writeByte(6)
      ..write(obj.route)
      ..writeByte(7)
      ..write(obj.payloadJson);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScheduledNotificationLedgerModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
