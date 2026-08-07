import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import '../constants/app/app_strings.dart';

class AmaalApp extends StatelessWidget {
  const AmaalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProviderScope(
      child: _AmaalAppRoot(),
    );
  }
}

class _AmaalAppRoot extends StatelessWidget {
  const _AmaalAppRoot();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: AppRouter.router,
    );
  }
}
