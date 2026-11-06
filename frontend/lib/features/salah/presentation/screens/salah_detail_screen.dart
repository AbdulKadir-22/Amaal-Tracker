import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/providers.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/utils/date_time_formatter.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../salah_labels.dart';
import '../../data/models/prayer_component_entry.dart';
import '../../data/models/prayer_entry.dart';
import '../../data/models/prayer_status.dart';
import '../../data/models/prayer_type.dart';
import '../widgets/prayer_component_card.dart';
import '../widgets/prayer_stat_tile.dart';
import '../widgets/prayer_status_pill.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/module_background.dart';

/// Prayer Detail Screen (Phase 3)
/// Allows user to mark prayer as Completed or Qadha, toggle sub-components (Sunnah/Fard rakats & Jamaah),
/// and toggle prayer reminder settings. Writes directly to Hive and recomputes streak automatically.
class SalahDetailScreen extends ConsumerStatefulWidget {
  final String salahName;

  const SalahDetailScreen({
    super.key,
    required this.salahName,
  });

  @override
  ConsumerState<SalahDetailScreen> createState() => _SalahDetailScreenState();
}

class _SalahDetailScreenState extends ConsumerState<SalahDetailScreen> {
  List<PrayerComponentEntry>? _localComponents;
  bool? _isReminderEnabled;
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeStateProvider);
    final salahState = ref.watch(salahStateNotifierProvider);

    // Period mode derivation
    final bool isPeriodMode = (homeState.gender == Gender.female &&
            homeState.isMenstrualModeActive) ||
        (salahState.todayPrayers.isNotEmpty &&
            salahState.todayPrayers.every((p) => p.status == PrayerStatus.exempted));

    // Find entry matching salahName parameter
    PrayerEntry? entry;
    for (final p in salahState.todayPrayers) {
      if (p.prayerType.name.toLowerCase() == widget.salahName.toLowerCase()) {
        entry = p;
        break;
      }
    }

    // Fallback if entry not yet loaded in list
    entry ??= _buildFallbackEntry(widget.salahName);

    // Initialize local mutable components if not set
    _localComponents ??= List<PrayerComponentEntry>.from(entry.components);
    _isReminderEnabled ??= entry.isReminderEnabled;

    final effectiveStatus =
        isPeriodMode ? PrayerStatus.exempted : entry.status;

    // Component rakats calculation & Fard completion check
    int completedRakats = 0;
    int totalRakats = 0;
    bool isFardhCompleted = true;
    for (final c in _localComponents!) {
      totalRakats += c.totalRakats;
      completedRakats += c.completedRakats;
      if (!c.isSunnah && c.completedRakats < c.totalRakats) {
        isFardhCompleted = false;
      }
    }

    final bool isCompleteButtonDisabled = isPeriodMode ||
        effectiveStatus == PrayerStatus.completed ||
        effectiveStatus == PrayerStatus.exempted ||
        !isFardhCompleted;
    final bool isQadhaButtonDisabled = isPeriodMode ||
        effectiveStatus == PrayerStatus.completed ||
        effectiveStatus == PrayerStatus.qadha ||
        effectiveStatus == PrayerStatus.exempted;

    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (isPeriodMode) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    final Color headerTextColor = bgMode != HomeBackgroundMode.defaultMode
        ? Colors.white
        : Colors.white;
    final Color headerSubtextColor = bgMode == HomeBackgroundMode.menstrual
        ? MenstrualColors.menstrualTextPrimary
        : bgMode == HomeBackgroundMode.ramadan
            ? RamadanColors.textPrimary
            : const Color(0xFFD1FAE5);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ModuleBackground(
        mode: bgMode,
        headerContent: Padding(
          padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
          child: _buildTopAppBar(context, entry, homeState.gender, bgMode, headerTextColor, headerSubtextColor),
        ),
        bodyContent: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  16.0,
                  8.0,
                  16.0,
                  AppSpacing.floatingNavBarContentPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sub-header Card with Scheduled Time & Quranic Ayah
                    _buildSubHeaderCard(entry, effectiveStatus, homeState.gender),

                    const SizedBox(height: 16),

                    // Salah Components Section
                    Text(
                      'Salah Components',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: headerTextColor,
                      ),
                    ),
                    const SizedBox(height: 10),

                    ..._localComponents!.asMap().entries.map((item) {
                      final idx = item.key + 1;
                      final comp = item.value;
                      String? customLabel;

                      if (entry!.prayerType == PrayerType.dhuhr) {
                        if (idx == 1) customLabel = '1. Sunnah (4 Rakats - Before Fard)';
                        if (idx == 2) customLabel = '2. Fard (4 Rakats - Obligatory)';
                        if (idx == 3) customLabel = '3. Sunnah (2 Rakats - After Fard)';
                        if (idx == 4) customLabel = '4. Nafl (2 Rakats)';
                      } else if (entry.prayerType == PrayerType.maghrib) {
                        if (idx == 1) customLabel = '1. Fard (3 Rakats - Obligatory)';
                        if (idx == 2) customLabel = '2. Sunnah (2 Rakats - After Fard)';
                        if (idx == 3) customLabel = '3. Nafl (2 Rakats)';
                      } else if (entry.prayerType == PrayerType.isha) {
                        if (idx == 1) customLabel = '1. Sunnah Ghair Muakkadah (4 Rakats)';
                        if (idx == 2) customLabel = '2. Fard (4 Rakats - Obligatory)';
                        if (idx == 3) customLabel = '3. Sunnah (2 Rakats - After Fard)';
                        if (idx == 4) customLabel = '4. Nafl (2 Rakats)';
                        if (idx == 5) customLabel = '5. Witr Wajib (3 Rakats)';
                        if (idx == 6) customLabel = '6. Nafl (2 Rakats)';
                      }

                      final isFemale = homeState.gender == Gender.female;

                      return PrayerComponentCard(
                        index: idx,
                        component: comp,
                        labelOverride: customLabel,
                        showJamaahSelector: !isFemale,
                        onCompletedChanged: (completed) {
                          setState(() {
                            _localComponents![item.key] = comp.copyWith(
                              completedRakats: completed ? comp.totalRakats : 0,
                            );
                          });
                        },
                        onPerformedAloneChanged: (performedAlone) {
                          setState(() {
                            _localComponents![item.key] = comp.copyWith(
                              performedAlone: performedAlone,
                            );
                          });
                        },
                      );
                    }),

                    const SizedBox(height: 12),

                    // Stats Row
                    PrayerStatsRow(
                      completedRakats: completedRakats,
                      totalRakats: totalRakats,
                      streakDays: salahState.streakResult.currentStreak,
                    ),

                    const SizedBox(height: 14),

                    // Prayer Reminder Row
                    _buildReminderCard(entry, homeState.gender),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            // Bottom Action Buttons
            _buildBottomActionBar(entry, isCompleteButtonDisabled, isQadhaButtonDisabled, homeState.gender),
          ],
        ),
      ),
    );
  }

  Widget _buildTopAppBar(
    BuildContext context,
    PrayerEntry entry,
    Gender gender,
    HomeBackgroundMode bgMode,
    Color titleColor,
    Color subtitleColor,
  ) {
    final displayName = prayerDisplayName(entry.prayerType, null, entry.date, gender);
    final subtitle = _getPrayerSubtitle(entry.prayerType);
    final bool isDark = bgMode != HomeBackgroundMode.defaultMode;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      child: Row(
        children: [
          // Back Button
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? Colors.white.withValues(alpha: 0.12) : AppColors.surface,
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.2) : AppColors.surfaceBorder,
                ),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: isDark ? Colors.white : AppColors.onSurface,
                size: 18,
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Prayer Icon Circle
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark ? Colors.white.withValues(alpha: 0.15) : AppColors.surfaceCream,
              border: isDark ? null : Border.all(color: AppColors.goldBorder),
            ),
            child: Icon(
              iconForPrayer(entry.prayerType),
              color: AppColors.accentGold,
              size: 20,
            ),
          ),

          const SizedBox(width: 10),

          // Title & Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  displayName,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: subtitleColor,
                  ),
                ),
              ],
            ),
          ),

          // Notification Bell Button
          GestureDetector(
            onTap: () => context.push(RouteNames.notificationsPath),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? Colors.white.withValues(alpha: 0.12) : AppColors.surface,
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.2) : AppColors.surfaceBorder,
                ),
              ),
              child: Icon(
                Icons.notifications_outlined,
                color: isDark ? Colors.white : AppColors.onSurface,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubHeaderCard(PrayerEntry entry, PrayerStatus status, Gender gender) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top Row: Icon + Prayer Name + Status Pill
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFE8F5E9),
                ),
                child: Icon(
                  iconForPrayer(entry.prayerType),
                  color: const Color(0xFF2E7D32),
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prayerDisplayName(entry.prayerType, null, entry.date, gender),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    Text(
                      _getPrayerSubtitle(entry.prayerType),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              PrayerStatusPill(status: status),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          const SizedBox(height: 12),

          // Bottom Half: Scheduled Time (left) & Quranic Ayah (right)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Scheduled Time
              Expanded(
                flex: 4,
                child: Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      color: Color(0xFF9CA3AF),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateTimeFormatter.time(entry.scheduledTime),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const Text(
                          "Today's Time",
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Container(
                height: 50,
                width: 1,
                color: const Color(0xFFF3F4F6),
                margin: const EdgeInsets.symmetric(horizontal: 8),
              ),

              // Quranic Ayah Card
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'إِنَّ الصَّلَاةَ كَانَتْ عَلَى الْمُؤْمِنِينَ كِتَابًا مَّوْقُوتًا',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                        fontFamily: 'Amiri',
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                    SizedBox(height: 3),
                    Text(
                      '"Indeed, prayer is a duty prescribed upon the believers at fixed times."',
                      style: TextStyle(
                        fontSize: 10,
                        fontStyle: FontStyle.italic,
                        color: Color(0xFF4B5563),
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '(Surah An-Nisa 4:103)',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF16A34A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard(PrayerEntry entry, Gender gender) {
    final displayName = prayerDisplayName(entry.prayerType, null, entry.date, gender);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0x0F02291B),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFF0FDF4),
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: Color(0xFF16A34A),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Prayer Reminder',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
                Text(
                  'Get reminded 10 minutes before $displayName',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _isReminderEnabled ?? true,
            activeTrackColor: const Color(0xFF16A34A),
            onChanged: (val) async {
              setState(() => _isReminderEnabled = val);
              await ref.read(salahStateNotifierProvider.notifier).updatePrayerStatus(
                    entry.id,
                    entry.status,
                    components: _localComponents,
                    isReminderEnabled: val,
                  );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(
    PrayerEntry entry,
    bool isCompleteDisabled,
    bool isQadhaDisabled,
    Gender gender,
  ) {
    final displayName = prayerDisplayName(entry.prayerType, null, entry.date, gender);

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 12,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Row(
        children: [
          // 1. Primary Complete Button
          Expanded(
            flex: 6,
            child: ElevatedButton(
              onPressed: (isCompleteDisabled || _isSaving)
                  ? null
                  : () => _handleStatusUpdate(entry, PrayerStatus.completed, gender),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                disabledBackgroundColor: const Color(0xFFE5E7EB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_outline_rounded, size: 18),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Complete $displayName Prayer',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 10),

          // 2. Secondary Mark as Qadha Button
          Expanded(
            flex: 5,
            child: OutlinedButton(
              onPressed: (isQadhaDisabled || _isSaving)
                  ? null
                  : () => _handleStatusUpdate(entry, PrayerStatus.qadha, gender),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFD97706),
                disabledForegroundColor: const Color(0xFF9CA3AF),
                side: BorderSide(
                  color: isQadhaDisabled ? const Color(0xFFE5E7EB) : const Color(0xFFD97706),
                  width: 1.5,
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.access_time_rounded, size: 16),
                  SizedBox(width: 6),
                  Text(
                    'Mark as Qadah',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
  }

  Future<void> _handleStatusUpdate(PrayerEntry entry, PrayerStatus newStatus, Gender gender) async {
    final nameStr = prayerDisplayName(entry.prayerType, null, entry.date, gender);
    setState(() => _isSaving = true);
    try {
      await ref.read(salahStateNotifierProvider.notifier).updatePrayerStatus(
            entry.id,
            newStatus,
            components: _localComponents,
            isReminderEnabled: _isReminderEnabled,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              newStatus == PrayerStatus.completed
                  ? '$nameStr Prayer marked as Completed!'
                  : '$nameStr Prayer marked as Qadha.',
            ),
            backgroundColor: newStatus == PrayerStatus.completed
                ? const Color(0xFF16A34A)
                : const Color(0xFFD97706),
            duration: const Duration(seconds: 1),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating prayer: $e')),
        );
      }
    }
  }

  PrayerEntry _buildFallbackEntry(String salahName) {
    final now = DateTime.now();
    final type = PrayerType.values.firstWhere(
      (t) => t.name.toLowerCase() == salahName.toLowerCase(),
      orElse: () => PrayerType.fajr,
    );

    return PrayerEntry(
      id: '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}_${type.name}',
      date: DateTime(now.year, now.month, now.day),
      prayerType: type,
      status: PrayerStatus.notStarted,
      scheduledTime: now,
      components: const [
        PrayerComponentEntry(isSunnah: true, totalRakats: 2, completedRakats: 0, performedAlone: true),
        PrayerComponentEntry(isSunnah: false, totalRakats: 2, completedRakats: 0, performedAlone: true),
      ],
      updatedAt: now,
    );
  }

  String _getPrayerSubtitle(PrayerType type) {
    switch (type) {
      case PrayerType.fajr:
        return 'First Prayer of the Day';
      case PrayerType.dhuhr:
        return 'Second Prayer of the Day';
      case PrayerType.asr:
        return 'Third Prayer of the Day';
      case PrayerType.maghrib:
        return 'Fourth Prayer of the Day';
      case PrayerType.isha:
        return 'Fifth Prayer of the Day';
    }
  }

}
