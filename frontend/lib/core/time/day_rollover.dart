import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Time from [now] until the next local midnight.
///
/// Local-time arithmetic, so the device's own timezone (including daylight
/// saving shifts) is what defines the day boundary — no timezone package.
Duration untilNextMidnight(DateTime now) {
  return DateTime(now.year, now.month, now.day + 1).difference(now);
}

/// Emits the current local date, changing when the clock passes 12 AM.
///
/// A single shared instance drives every day-scoped reload in the app: the
/// providers that depend on it are rebuilt when [state] changes, which is what
/// makes Home and Salah roll over without a restart.
class DayRolloverNotifier extends StateNotifier<DateTime> {
  DayRolloverNotifier({DateTime Function() clock = DateTime.now})
      : _clock = clock,
        super(startOfDay(clock())) {
    _schedule();
  }

  final DateTime Function() _clock;
  Timer? _timer;
  bool _disposed = false;

  /// The current local day, normalised to midnight.
  DateTime get today => state;

  /// Re-reads the clock and notifies if the day changed.
  ///
  /// Call this when the app returns to the foreground: timers do not run while
  /// the process is suspended, so a phone left asleep across midnight would
  /// otherwise stay on yesterday.
  void checkForRollover() {
    final currentDay = startOfDay(_clock());
    if (currentDay != state) state = currentDay;
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    if (_disposed) return;
    // +1s guard so the timer never fires a hair before the boundary.
    _timer = Timer(
      untilNextMidnight(_clock()) + const Duration(seconds: 1),
      checkForRollover,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }

  /// Normalises [dateTime] to local midnight.
  static DateTime startOfDay(DateTime dateTime) =>
      DateTime(dateTime.year, dateTime.month, dateTime.day);
}
