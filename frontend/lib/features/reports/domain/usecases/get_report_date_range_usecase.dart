import '../models/report_date_range.dart';
import '../models/report_period.dart';

/// Pure use case for constructing and navigating calendar [ReportDateRange]s.
///
/// Business rules:
/// - Navigation never ventures into the future: [next] returns `null` when [range.canGoNext] is false.
/// - Ranges are strictly normalized to local midnight (00:00).
class GetReportDateRangeUseCase {
  const GetReportDateRangeUseCase();

  /// Creates a calendar-correct [ReportDateRange] for [period] anchored on [anchor].
  ///
  /// [weekStartDay] defaults to [DateTime.monday] to mirror design specifications.
  ReportDateRange call(
    ReportPeriod period,
    DateTime anchor, {
    int weekStartDay = DateTime.monday,
  }) {
    return ReportDateRange.forPeriod(
      period,
      anchor,
      weekStartDay: weekStartDay,
    );
  }

  /// Returns the immediately preceding [ReportDateRange] of the same period.
  ReportDateRange previous(
    ReportDateRange range, {
    int weekStartDay = DateTime.monday,
  }) {
    return range.previous(weekStartDay: weekStartDay);
  }

  /// Returns the immediately succeeding [ReportDateRange] of the same period.
  ///
  /// Returns `null` if navigating forward would reach beyond [today] (normalized),
  /// honoring the business rule that reports must never navigate into the future.
  ReportDateRange? next(
    ReportDateRange range, {
    DateTime? today,
    int weekStartDay = DateTime.monday,
  }) {
    if (!range.canGoNext(today: today, weekStartDay: weekStartDay)) {
      return null;
    }
    return range.next(weekStartDay: weekStartDay);
  }
}
