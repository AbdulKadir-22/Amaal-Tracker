/// Represents the time period granularity for a report.
enum ReportPeriod {
  /// Single day period.
  daily('daily'),

  /// Week period (e.g. Monday through Sunday).
  weekly('weekly'),

  /// Calendar month period (1st through last day of the month).
  monthly('monthly'),

  /// Calendar year period (Jan 1 through Dec 31).
  yearly('yearly');

  /// Stable string key used for storage and serialization.
  final String key;

  const ReportPeriod(this.key);

  /// Resolves a [ReportPeriod] from its stable string [key].
  ///
  /// Throws [ArgumentError] if the key does not match any period.
  static ReportPeriod fromKey(String key) {
    return ReportPeriod.values.firstWhere(
      (period) => period.key == key,
      orElse: () => throw ArgumentError.value(key, 'key', 'Unknown ReportPeriod key'),
    );
  }

  /// Resolves a [ReportPeriod] from its stable string [key], or returns null if not found.
  static ReportPeriod? tryFromKey(String? key) {
    if (key == null) return null;
    for (final period in ReportPeriod.values) {
      if (period.key == key) return period;
    }
    return null;
  }
}
