import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amaal_tracker/app/theme/app_colors.dart';
import 'package:amaal_tracker/constants/app/app_strings.dart';
import '../../../domain/entities/nafl_log_entity.dart';
import '../../../domain/entities/nafl_prayer_entity.dart';
import '../../helpers/nafl_icon_helper.dart';
import '../../providers/nafl_provider.dart';
import 'nafl_rakat_stepper.dart';

class NaflLogSheet extends ConsumerStatefulWidget {
  final NaflPrayerEntity prayer;
  final NaflLogEntity? existingLog;
  final bool showNoteField;

  const NaflLogSheet({
    super.key,
    required this.prayer,
    this.existingLog,
    this.showNoteField = true,
  });

  static Future<void> show(
    BuildContext context, {
    required NaflPrayerEntity prayer,
    NaflLogEntity? existingLog,
    bool showNoteField = true,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: NaflLogSheet(
          prayer: prayer,
          existingLog: existingLog,
          showNoteField: showNoteField,
        ),
      ),
    );
  }

  @override
  ConsumerState<NaflLogSheet> createState() => _NaflLogSheetState();
}

class _NaflLogSheetState extends ConsumerState<NaflLogSheet> {
  late int _selectedRakat;
  late TextEditingController _noteController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedRakat = widget.existingLog?.rakat ?? widget.prayer.defaultRakat;
    _noteController = TextEditingController(text: widget.existingLog?.note ?? '');
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    setState(() => _isSaving = true);
    try {
      final noteText = _noteController.text.trim();
      await ref.read(naflActionProvider).logPrayer(
            prayerId: widget.prayer.id,
            rakat: _selectedRakat,
            note: noteText.isNotEmpty ? noteText : null,
          );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingLog != null
                  ? '${widget.prayer.name} log updated'
                  : '${widget.prayer.name} marked as completed',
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
    final bool isUpdating = widget.existingLog != null;
    final iconData = NaflIconHelper.getIcon(widget.prayer.iconKey);
    final iconColor = NaflIconHelper.getIconColor(widget.prayer.iconKey);
    final iconBgColor = NaflIconHelper.getIconBgColor(widget.prayer.iconKey);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top drag handle
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header Row
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(iconData, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.prayer.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurfaceStrong,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isUpdating
                          ? 'Update your log for today'
                          : AppStrings.naflMarkPrayerCompleted,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.onSurfaceMuted,
                  size: 22,
                ),
                splashRadius: 20,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Stepper + Optional Note Row / Column
          if (widget.showNoteField) ...[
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
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurfaceStrong,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: NaflRakatStepper(
                          value: _selectedRakat,
                          min: widget.prayer.minRakat,
                          max: widget.prayer.maxRakat,
                          step: widget.prayer.rakatStep,
                          onChanged: (val) => setState(() => _selectedRakat = val),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Note Field
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        AppStrings.naflAddNoteOptional,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurfaceStrong,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 50,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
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
          ] else ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppStrings.naflRakatCompleted,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceStrong,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Rakats (${widget.prayer.rakatLabel})',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                      NaflRakatStepper(
                        value: _selectedRakat,
                        min: widget.prayer.minRakat,
                        max: widget.prayer.maxRakat,
                        step: widget.prayer.rakatStep,
                        onChanged: (val) => setState(() => _selectedRakat = val),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 24),

          // Full-width dark green button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _handleSave,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(
                      Icons.check_circle_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
              label: Text(
                _isSaving
                    ? AppStrings.loading
                    : (isUpdating
                        ? AppStrings.naflUpdateLog
                        : AppStrings.naflMarkAsCompleted),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F3823),
                disabledBackgroundColor: const Color(0xFF0F3823).withValues(alpha: 0.6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
