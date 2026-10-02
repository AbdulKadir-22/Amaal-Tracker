import 'package:hive/hive.dart';
import 'prayer_component_entry.dart';
import 'prayer_status.dart';
import 'prayer_type.dart';

class PrayerEntry {
  final String id;
  final DateTime date;
  final PrayerType prayerType;
  final PrayerStatus status;
  final DateTime scheduledTime;
  final DateTime? completedAt;
  final List<PrayerComponentEntry> components;
  final bool isReminderEnabled;
  final bool isDirty;
  final DateTime updatedAt;

  const PrayerEntry({
    required this.id,
    required this.date,
    required this.prayerType,
    required this.status,
    required this.scheduledTime,
    this.completedAt,
    this.components = const [],
    this.isReminderEnabled = true,
    this.isDirty = true,
    required this.updatedAt,
  });

  /// True when the prayer counts as performed for daily progress and streak
  /// purposes — offered on time ([PrayerStatus.completed]) or made up later
  /// ([PrayerStatus.qadha]).
  bool get isPerformed =>
      status == PrayerStatus.completed || status == PrayerStatus.qadha;

  PrayerEntry copyWith({
    String? id,
    DateTime? date,
    PrayerType? prayerType,
    PrayerStatus? status,
    DateTime? scheduledTime,
    DateTime? completedAt,
    List<PrayerComponentEntry>? components,
    bool? isReminderEnabled,
    bool? isDirty,
    DateTime? updatedAt,
  }) {
    return PrayerEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      prayerType: prayerType ?? this.prayerType,
      status: status ?? this.status,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      completedAt: completedAt ?? this.completedAt,
      components: components ?? this.components,
      isReminderEnabled: isReminderEnabled ?? this.isReminderEnabled,
      isDirty: isDirty ?? this.isDirty,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'prayerType': prayerType.name,
        'status': status.name,
        'scheduledTime': scheduledTime.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'components': components.map((c) => c.toJson()).toList(),
        'isReminderEnabled': isReminderEnabled,
        'isDirty': isDirty,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory PrayerEntry.fromJson(Map<String, dynamic> json) => PrayerEntry(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        prayerType: PrayerType.values.byName(json['prayerType'] as String),
        status: PrayerStatus.values.byName(json['status'] as String),
        scheduledTime: DateTime.parse(json['scheduledTime'] as String),
        completedAt: json['completedAt'] != null
            ? DateTime.parse(json['completedAt'] as String)
            : null,
        components: (json['components'] as List?)
                ?.map((e) =>
                    PrayerComponentEntry.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        isReminderEnabled: json['isReminderEnabled'] as bool? ?? true,
        isDirty: json['isDirty'] as bool? ?? true,
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}

class PrayerEntryAdapter extends TypeAdapter<PrayerEntry> {
  @override
  final int typeId = 23;

  @override
  PrayerEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PrayerEntry(
      id: fields[0] as String,
      date: DateTime.parse(fields[1] as String),
      prayerType: fields[2] as PrayerType,
      status: fields[3] as PrayerStatus,
      scheduledTime: DateTime.parse(fields[4] as String),
      completedAt: fields[5] != null ? DateTime.parse(fields[5] as String) : null,
      components: (fields[6] as List?)?.cast<PrayerComponentEntry>() ?? const [],
      isDirty: fields[7] as bool? ?? true,
      updatedAt: DateTime.parse(fields[8] as String),
      isReminderEnabled: fields[9] as bool? ?? true,
    );
  }

  @override
  void write(BinaryWriter writer, PrayerEntry obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date.toIso8601String())
      ..writeByte(2)
      ..write(obj.prayerType)
      ..writeByte(3)
      ..write(obj.status)
      ..writeByte(4)
      ..write(obj.scheduledTime.toIso8601String())
      ..writeByte(5)
      ..write(obj.completedAt?.toIso8601String())
      ..writeByte(6)
      ..write(obj.components)
      ..writeByte(7)
      ..write(obj.isDirty)
      ..writeByte(8)
      ..write(obj.updatedAt.toIso8601String())
      ..writeByte(9)
      ..write(obj.isReminderEnabled);
  }
}
