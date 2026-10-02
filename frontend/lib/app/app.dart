import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import '../constants/app/app_strings.dart';
import 'widgets/day_rollover_lifecycle.dart';

class AmaalApp extends ConsumerWidget {
  const AmaalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
