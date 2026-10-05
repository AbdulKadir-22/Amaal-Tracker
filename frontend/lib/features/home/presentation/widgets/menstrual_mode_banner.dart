import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/home_state_provider.dart';

/// Menstrual Mode card shown on Home for female users while the cycle is *off*
/// — it is the entry point for starting one. Uses the primary emerald palette
/// so a dormant cycle does not colour the screen; the purple [MenstrualColors]
/// palette is reserved for the active state, which Home renders inline.
class MenstrualModeBanner extends ConsumerWidget {
  const MenstrualModeBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(homeStateProvider.notifier);
    final s = LocalizedStrings.of(ref.watch(languageProvider));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceBorderAccent, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon circle
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.local_florist_rounded,
              color: AppColors.emeraldDeep,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),

          // Title + description
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.homeMenstrualMode,
                  style: const TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.homeMenstrualModeSubtitle,
                  style: const TextStyle(
                    color: AppColors.onSurfaceMuted,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Switch toggle + chevron button
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Switch(
                value: false,
                onChanged: (val) => notifier.toggleMenstrualMode(val),
                activeThumbColor: AppColors.primaryMedium,
                activeTrackColor: AppColors.surfaceBorderAccent,
              ),
              GestureDetector(
                onTap: () => context.push(RouteNames.menstrualModePath),
                child: const Padding(
                  padding: EdgeInsets.all(4.0),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.onSurfaceMuted,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
