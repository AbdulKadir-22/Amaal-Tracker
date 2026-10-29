import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../constants/app/app_strings.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../domain/entities/nafl_prayer_entity.dart';
import '../helpers/nafl_icon_helper.dart';
import '../providers/nafl_provider.dart';
import '../widgets/nafl/nafl_full_guide_sheet.dart';
import '../widgets/nafl/nafl_rakat_stepper.dart';
import '../widgets/nafl/nafl_stat_card.dart';
import '../widgets/nafl/nafl_step_item.dart';
import '../widgets/nafl/nafl_weekly_progress_row.dart';

class NaflPrayerDetailsScreen extends ConsumerStatefulWidget {
  final String prayerId;

  const NaflPrayerDetailsScreen({
    super.key,
    required this.prayerId,
  });

  @override
  ConsumerState<NaflPrayerDetailsScreen> createState() =>
      _NaflPrayerDetailsScreenState();
}

class _NaflPrayerDetailsScreenState
    extends ConsumerState<NaflPrayerDetailsScreen> {
  int? _localRakat;
  late TextEditingController _noteController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveLog(NaflPrayerEntity prayer, bool isUpdating) async {
    setState(() => _isSaving = true);
    try {
      final noteText = _noteController.text.trim();
      final rakatToSave = _localRakat ?? prayer.defaultRakat;

      await ref.read(naflActionProvider).logPrayer(
            prayerId: prayer.id,
            rakat: rakatToSave,
            note: noteText.isNotEmpty ? noteText : null,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isUpdating
                  ? '${prayer.name} log updated'
                  : '${prayer.name} marked as completed',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            backgroundColor: AppColors.primaryMedium,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save log: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeStateProvider);
    final detailState = ref.watch(naflPrayerDetailProvider(widget.prayerId));

    final bool isPeriodMode =
        homeState.gender == Gender.female && homeState.isMenstrualModeActive;

    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (isPeriodMode) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    final isDark = bgMode != HomeBackgroundMode.defaultMode;

    if (detailState.isLoading && detailState.prayer == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: ModuleBackground(
          mode: bgMode,
          headerContent: _buildHeader(context, isDark),
          bodyContent: const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 60.0),
              child: CircularProgressIndicator(),
            ),
          ),
        ),
      );
    }

    final prayer = detailState.prayer;
    if (prayer == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: ModuleBackground(
          mode: bgMode,
          headerContent: _buildHeader(context, isDark),
          bodyContent: const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 60.0),
              child: Text(
                'Prayer not found',
                style: TextStyle(color: AppColors.onSurfaceMuted),
              ),
            ),
          ),
        ),
      );
    }

    // Prefill local state if not set
    _localRakat ??= detailState.todayLog?.rakat ?? prayer.defaultRakat;
    if (_noteController.text.isEmpty && detailState.todayLog?.note != null) {
      _noteController.text = detailState.todayLog!.note!;
    }

    final iconData = NaflIconHelper.getIcon(prayer.iconKey);
    final iconColor = NaflIconHelper.getIconColor(prayer.iconKey);
    final iconBgColor = NaflIconHelper.getIconBgColor(prayer.iconKey);
    final isFavorite = detailState.userPref.isFavorite;
    final isUpdating = detailState.isCompletedToday;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ModuleBackground(
        mode: bgMode,
        headerContent: Padding(
          padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
          child: _buildHeader(context, isDark),
        ),
        bodyContent: Column(
          children: [
            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16.0, 10.0, 16.0, 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── 1. Hero Card ──
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Tinted Icon Container
                              Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  color: iconBgColor,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Center(
                                  child: Icon(
                                    iconData,
                                    color: iconColor,
                                    size: 28,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),

                              // Name + Description
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      prayer.name,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.onSurfaceStrong,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      prayer.shortDescription,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.onSurfaceMuted,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Favorite Heart Toggle
                              GestureDetector(
                                onTap: () => ref
                                    .read(naflActionProvider)
                                    .toggleFavorite(prayer.id),
                                child: Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Icon(
                                    isFavorite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    color: isFavorite
                                        ? const Color(0xFFEF4444)
                                        : const Color(0xFF64748B),
                                    size: 22,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Chips Row
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0F5A38),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  prayer.recommendationLabel,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  prayer.categoryLabel,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ── 2. Three Stat Cards Row ──
                    Row(
                      children: [
                        Expanded(
                          child: NaflStatCard(
                            icon: Icons.access_time_rounded,
                            title: AppStrings.naflBestTime,
                            value: prayer.bestTimeTitle,
                            subtitle: prayer.bestTimeExample,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: NaflStatCard(
                            icon: Icons.menu_book_outlined,
                            title: AppStrings.naflRakat,
                            value: prayer.rakatLabel,
                            subtitle: 'Usually in sets of 2 rakats',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: NaflStatCard(
                            icon: Icons.insights_rounded,
                            title: AppStrings.naflVirtues,
                            value: prayer.virtuesText,
                            subtitle: null,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // ── 3. Scholarly Note Card ──
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFEF3C7)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFEF3C7),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.lightbulb_outline_rounded,
                              color: Color(0xFFB45309),
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  AppStrings.naflScholarlyNote,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF92400E),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  prayer.scholarlyNote,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    height: 1.4,
                                    color: Color(0xFF78350F),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ── 4. How to Pray Section ──
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Row(
                            children: [
                              Icon(
                                Icons.menu_book_rounded,
                                size: 18,
                                color: AppColors.onSurfaceStrong,
                              ),
                              SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  AppStrings.naflHowToPray,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSurfaceStrong,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // View Full Guide link
                        InkWell(
                          onTap: () =>
                              NaflFullGuideSheet.show(context, prayer),
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            child: Row(
                              children: [
                                Text(
                                  AppStrings.naflViewFullGuide,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0F5A38),
                                  ),
                                ),
                                SizedBox(width: 2),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 16,
                                  color: Color(0xFF0F5A38),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Numbered Steps
                    ...prayer.howToPray.asMap().entries.map((entry) {
                      final isLast =
                          entry.key == prayer.howToPray.length - 1;
                      return NaflStepItem(
                        step: entry.value,
                        isLast: isLast,
                      );
                    }),

                    const SizedBox(height: 12),

                    // ── 5. Your Progress Section ──
                    NaflWeeklyProgressRow(
                      prayerId: prayer.id,
                      prayerName: prayer.name,
                      weeklyProgress: detailState.weeklyProgress,
                      weeklyGoal: detailState.userPref.weeklyGoal,
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // ── 6. Bottom Persistent Log Sheet / Card ──
            // ── 6. Bottom Persistent Log Sheet / Card ──
SafeArea(
  top: false,
  minimum: const EdgeInsets.only(bottom: 8),
  child: Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius:
          const BorderRadius.vertical(top: Radius.circular(22)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 16,
          offset: const Offset(0, -4),
        ),
      ],
    ),
    padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top small handle
        Center(
          child: Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Title
        Text(
          'Log ${prayer.name}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.onSurfaceStrong,
          ),
        ),
        const SizedBox(height: 10),

        // Stepper & Note Row
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rakat Completed Section
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    AppStrings.naflRakatCompleted,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurfaceStrong,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: NaflRakatStepper(
                      value: _localRakat ?? prayer.defaultRakat,
                      min: prayer.minRakat,
                      max: prayer.maxRakat,
                      step: prayer.rakatStep,
                      onChanged: (val) =>
                          setState(() => _localRakat = val),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Add Note Optional
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    AppStrings.naflAddNoteOptional,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurfaceStrong,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 46,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.edit_note_rounded,
                          size: 18,
                          color: AppColors.onSurfaceMuted,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: TextField(
                            controller: _noteController,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.onSurfaceStrong,
                            ),
                            decoration: const InputDecoration(
                              hintText: AppStrings.naflNoteHint,
                              hintStyle: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF94A3B8),
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Button
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: isPeriodMode || _isSaving
                ? null
                : () => _handleSaveLog(prayer, isUpdating),
            icon: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(
                    Icons.check_circle_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
            label: Text(
              isPeriodMode
                  ? 'Disabled in Menstrual Mode'
                  : _isSaving
                      ? AppStrings.loading
                      : (isUpdating
                          ? AppStrings.naflUpdateLog
                          : AppStrings.naflMarkAsCompleted),
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F3823),
              disabledBackgroundColor:
                  const Color(0xFF0F3823).withValues(alpha: 0.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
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

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: Row(
        children: [
          // Circular Back Button
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : AppColors.surface,
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.2)
                      : AppColors.surfaceBorder,
                ),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: isDark ? Colors.white : AppColors.onSurface,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Title
          const Expanded(
            child: Text(
              'Nafl Prayer Details',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
