/// Calculation formula helper shared across Reports domain models.
///
/// Ensures percentage rules are unified in one place.
/// Business rule:
/// - Skipped items are excluded from percentage calculation.
/// - Pending items count as scheduled but not yet completed. They are NOT missed.
/// - completionPercent is clamped to 0..100.
abstract class CompletionRateCalculator {
  /// Calculates the completion percentage (0.0 to 100.0).
  ///
  /// Formula: completed / (total - skipped) * 100.
  /// If countedTotal <= 0, returns 0.0. Clamped between 0.0 and 100.0.
  static double calculatePercent({
    required int completed,
    required int total,
    required int skipped,
  }) {
    final countedTotal = total - skipped;
    if (countedTotal <= 0) return 0.0;
    final percent = (completed / countedTotal) * 100.0;
    return percent.clamp(0.0, 100.0);
  }

  /// Calculates the completion ratio (0.0 to 1.0).
  ///
  /// Formula: completed / (total - skipped).
  /// If countedTotal <= 0, returns 0.0. Clamped between 0.0 and 1.0.
  static double calculateRatio({
    required int completed,
    required int total,
    required int skipped,
  }) {
    final countedTotal = total - skipped;
    if (countedTotal <= 0) return 0.0;
    final ratio = completed / countedTotal;
    return ratio.clamp(0.0, 1.0);
  }
}
