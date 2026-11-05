import 'package:hive/hive.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/enums/notification_category.dart';
import '../../domain/enums/notification_subtype.dart';

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final int categoryIndex;
  final int subtypeIndex;
  final DateTime createdAt;
  final DateTime? scheduledFor;
  final bool isRead;
  final String route;
  final String? payloadJson;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.categoryIndex,
    required this.subtypeIndex,
    required this.createdAt,
    this.scheduledFor,
    this.isRead = false,
    required this.route,
    this.payloadJson,
  });

  NotificationEntity toEntity() {
    return NotificationEntity(
      id: id,
      title: title,
      body: body,
      category: NotificationCategory.values.elementAtOrNull(categoryIndex) ??
          NotificationCategory.reminder,
      subtype: NotificationSubtype.values.elementAtOrNull(subtypeIndex) ??
          NotificationSubtype.system,
      createdAt: createdAt,
      scheduledFor: scheduledFor,
      isRead: isRead,
      route: route,
      payload: payloadJson,
    );
  }

  factory NotificationModel.fromEntity(NotificationEntity entity) {
    return NotificationModel(
      id: entity.id,
      title: entity.title,
      body: entity.body,
      categoryIndex: entity.category.index,
      subtypeIndex: entity.subtype.index,
      createdAt: entity.createdAt,
      scheduledFor: entity.scheduledFor,
      isRead: entity.isRead,
      route: entity.route,
      payloadJson: entity.payload,
    );
  }
}

class NotificationModelAdapter extends TypeAdapter<NotificationModel> {
  @override
  final int typeId = 70;

  @override
  NotificationModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NotificationModel(
      id: fields[0] as String,
      title: fields[1] as String,
      body: fields[2] as String,
      categoryIndex: fields[3] as int? ?? 0,
      subtypeIndex: fields[4] as int? ?? 0,
      createdAt: fields[5] != null
          ? DateTime.parse(fields[5] as String)
          : DateTime.now(),
      scheduledFor: fields[6] != null
          ? DateTime.parse(fields[6] as String)
          : null,
      isRead: fields[7] as bool? ?? false,
      route: fields[8] as String? ?? '/notifications',
      payloadJson: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, NotificationModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.body)
      ..writeByte(3)
      ..write(obj.categoryIndex)
      ..writeByte(4)
      ..write(obj.subtypeIndex)
      ..writeByte(5)
      ..write(obj.createdAt.toIso8601String())
      ..writeByte(6)
      ..write(obj.scheduledFor?.toIso8601String())
      ..writeByte(7)
      ..write(obj.isRead)
      ..writeByte(8)
      ..write(obj.route)
      ..writeByte(9)
      ..write(obj.payloadJson);
  }
}
