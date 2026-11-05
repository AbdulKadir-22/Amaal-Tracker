import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../di/providers.dart';

/// Re-checks the day whenever the app returns to the foreground.
///
/// Timers do not fire while the process is suspended, so without this a phone
/// that slept through midnight would keep showing yesterday's date, prayers
/// and progress. Mounted once around the whole router.
class DayRolloverLifecycle extends ConsumerStatefulWidget {
  final Widget child;

  const DayRolloverLifecycle({super.key, required this.child});

  @override
  ConsumerState<DayRolloverLifecycle> createState() =>
      _DayRolloverLifecycleState();
}

class _DayRolloverLifecycleState extends ConsumerState<DayRolloverLifecycle>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(dayRolloverProvider.notifier).checkForRollover();
      ref.read(notificationSchedulerProvider).rescheduleAllDebounced();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
