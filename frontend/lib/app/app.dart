import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import '../constants/app/app_strings.dart';
import '../core/notifications/notification_service.dart';
import 'widgets/day_rollover_lifecycle.dart';
import 'di/providers.dart';

class AmaalApp extends ConsumerStatefulWidget {
  const AmaalApp({super.key});

  @override
  ConsumerState<AmaalApp> createState() => _AmaalAppState();
}

class _AmaalAppState extends ConsumerState<AmaalApp> {
  @override
  void initState() {
    super.initState();
    _setupNotifications();
  }

  void _setupNotifications() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final notifService = NotificationService();
      await notifService.init();

      // Setup tap navigation handler
      notifService.onNotificationTapped = (payload) {
        // Materialize fired alerts immediately on notification tap
        ref.read(notificationSchedulerProvider).reconcileDeliveredHistory();

        if (payload.route.isNotEmpty) {
          try {
            if (payload.route == '/zikr/counter' && payload.entityId != null) {
              AppRouter.router.push(
                payload.route,
                extra: payload.entityId,
              );
            } else {
              AppRouter.router.push(payload.route);
            }
          } catch (_) {
            if (payload.route == '/zikr/counter' && payload.entityId != null) {
              AppRouter.router.go(
                payload.route,
                extra: payload.entityId,
              );
            } else {
              AppRouter.router.go(payload.route);
            }
          }
        }
      };

      // Check if launched from notification tap while app was terminated
      final launchPayload = await notifService.getLaunchNotificationPayload();
      if (launchPayload != null && launchPayload.route.isNotEmpty) {
        try {
          if (launchPayload.route == '/zikr/counter' && launchPayload.entityId != null) {
            AppRouter.router.push(
              launchPayload.route,
              extra: launchPayload.entityId,
            );
          } else {
            AppRouter.router.push(launchPayload.route);
          }
        } catch (_) {
          if (launchPayload.route == '/zikr/counter' && launchPayload.entityId != null) {
            AppRouter.router.go(
              launchPayload.route,
              extra: launchPayload.entityId,
            );
          } else {
            AppRouter.router.go(launchPayload.route);
          }
        }
      }

      // Initial schedule / top-up
      if (mounted) {
        ref.read(notificationSchedulerProvider).rescheduleAllDebounced();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: AppRouter.router,
      builder: (context, child) => DayRolloverLifecycle(
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
