/// Types of ibadah tracked in reports.
enum IbadahType {
  /// Daily prayers (Fardh / Sunnah / Qadha).
  salah('salah'),

  /// Quran reading progress.
  quran('quran'),

  /// Dhikr / tasbih counts.
  dhikr('dhikr'),

  /// Daily and custom duas.
  duas('duas'),

  /// Tracked habits.
  habits('habits');

  /// Stable string key for persistence and serialization.
  final String key;

  const IbadahType(this.key);

  /// Resolves an [IbadahType] from its stable string [key].
  static IbadahType fromKey(String key) {
    return IbadahType.values.firstWhere(
      (type) => type.key == key,
      orElse: () => throw ArgumentError.value(key, 'key', 'Unknown IbadahType key'),
    );
  }

  /// Resolves an [IbadahType] from its stable string [key], or returns null if not found.
  static IbadahType? tryFromKey(String? key) {
    if (key == null) return null;
    for (final type in IbadahType.values) {
      if (type.key == key) return type;
    }
    return null;
  }
}

/// Units of measurement for ibadah targets and progress.
enum IbadahUnit {
  /// Count of prayers (e.g. 4/5).
  prayers('prayers'),

  /// Count of Quran pages (e.g. 12/20 pages).
  pages('pages'),

  /// General numeric counter (e.g. 320/500).
  count('count'),

  /// Count of recited duas (e.g. 3/5).
  duas('duas'),

  /// Count of habits (e.g. 3/4).
  habits('habits');

  /// Stable string key.
  final String key;

  const IbadahUnit(this.key);

  /// Resolves an [IbadahUnit] from its stable string [key].
  static IbadahUnit fromKey(String key) {
    return IbadahUnit.values.firstWhere(
      (unit) => unit.key == key,
      orElse: () => throw ArgumentError.value(key, 'key', 'Unknown IbadahUnit key'),
    );
  }
}

/// Represents the progress of a specific [type] of ibadah within a report period.
///
/// Business rules:
/// - [completed] retains the raw completed count even during over-achievement (e.g. 600/500).
/// - [ratio] is clamped to `0.0..1.0`. When [target] <= 0, ratio is `0.0`.
/// - [percent] is clamped to `0.0..100.0`.
/// - [remaining] is `max(0, target - completed)` (never negative).
/// - [isComplete] is true when [target] > 0 and [completed] >= [target].
/// - [hasTarget] is true when [target] > 0.
class IbadahProgress {
  /// The category of ibadah.
  final IbadahType type;

  /// Number of completed units.
  final int completed;

  /// Target goal number of units.
  final int target;

  /// The unit of measurement for completed and target.
  final IbadahUnit unit;

  /// Creates an [IbadahProgress] instance.
  const IbadahProgress({
    required this.type,
    required this.completed,
    required this.target,
    required this.unit,
  });

  /// Completion ratio clamped between 0.0 and 1.0.
  ///
  /// Returns 0.0 if [target] <= 0 or [completed] <= 0.
  double get ratio {
    if (target <= 0 || completed <= 0) return 0.0;
    final r = completed / target;
    return r.clamp(0.0, 1.0);
  }

  /// Completion percentage clamped between 0.0 and 100.0.
  double get percent => ratio * 100.0;

  /// Remaining units to reach [target]. Never negative.
  int get remaining {
    if (target <= 0) return 0;
    final rem = target - completed;
    return rem < 0 ? 0 : rem;
  }

  /// Whether the progress has met or exceeded the [target].
  bool get isComplete => target > 0 && completed >= target;

  /// Whether a positive target has been specified.
  bool get hasTarget => target > 0;

  /// Creates a copy of this progress with optional field overrides.
  IbadahProgress copyWith({
    IbadahType? type,
    int? completed,
    int? target,
    IbadahUnit? unit,
  }) {
    return IbadahProgress(
      type: type ?? this.type,
      completed: completed ?? this.completed,
      target: target ?? this.target,
      unit: unit ?? this.unit,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IbadahProgress &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          completed == other.completed &&
          target == other.target &&
          unit == other.unit;

  @override
  int get hashCode =>
      type.hashCode ^ completed.hashCode ^ target.hashCode ^ unit.hashCode;

  @override
  String toString() =>
      'IbadahProgress(type: $type, completed: $completed, target: $target, unit: $unit, percent: ${percent.toStringAsFixed(1)}%)';
}
