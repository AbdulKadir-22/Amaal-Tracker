import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/permissions/permission_service.dart';
import '../../domain/entities/zikr_entity.dart';
import '../../domain/entities/zikr_reminder_entity.dart';

class AddZikrSheet extends ConsumerStatefulWidget {
  final bool isReminderMode;
  final ZikrReminderEntity? existingReminder;
  final String? initialTitle;
  final String? initialDescription;
  final String? initialTime;

  const AddZikrSheet({
    super.key,
    this.isReminderMode = false,
    this.existingReminder,
    this.initialTitle,
    this.initialDescription,
    this.initialTime,
  });

  @override
  ConsumerState<AddZikrSheet> createState() => _AddZikrSheetState();
}

class _AddZikrSheetState extends ConsumerState<AddZikrSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _arabicController = TextEditingController();
  final _targetCountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _reminderLabelController = TextEditingController();

  TimeOfDay _selectedTime = const TimeOfDay(hour: 7, minute: 0);
  final List<String> _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  late Set<String> _selectedDays;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedDays = {'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'};

    if (widget.existingReminder != null) {
      final rem = widget.existingReminder!;
      _titleController.text = rem.title;
      _descriptionController.text = rem.description ?? '';
      _reminderLabelController.text = rem.label ?? '';
      _selectedDays = Set.from(rem.repeatDays.isEmpty ? _weekDays : rem.repeatDays);
      _selectedTime = _parseTimeOfDay(rem.time) ?? _selectedTime;
    } else {
      if (widget.initialTitle != null) _titleController.text = widget.initialTitle!;
      if (widget.initialDescription != null) _descriptionController.text = widget.initialDescription!;
      if (widget.initialTime != null) {
        _selectedTime = _parseTimeOfDay(widget.initialTime!) ?? _selectedTime;
      }
    }
  }

  TimeOfDay? _parseTimeOfDay(String timeStr) {
    try {
      final parts = timeStr.trim().split(' ');
      if (parts.length != 2) return null;
      final timeComp = parts[0].split(':');
      var hour = int.parse(timeComp[0]);
      final minute = int.parse(timeComp[1]);
      final period = parts[1].toUpperCase();

      if (period == 'PM' && hour < 12) hour += 12;
      if (period == 'AM' && hour == 12) hour = 0;

      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _arabicController.dispose();
    _targetCountController.dispose();
    _descriptionController.dispose();
    _reminderLabelController.dispose();
    super.dispose();
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour == 0
        ? 12
        : (time.hour > 12 ? time.hour - 12 : time.hour);
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryMedium,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.onSurfaceStrong,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _toggleDay(String day) {
    setState(() {
      if (_selectedDays.contains(day)) {
        _selectedDays.remove(day);
      } else {
        _selectedDays.add(day);
      }
    });
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    final title = _titleController.text.trim();
    final reminderLabel = _reminderLabelController.text.trim();
    final description = _descriptionController.text.trim();

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Ensure notification permission is requested if reminders are enabled
      final permService = ref.read(permissionServiceProvider);
      final currentStatus = await permService.getNotificationStatus();
      if (currentStatus != AppPermissionStatus.granted) {
        final status = await permService.requestNotificationPermission();
        if (mounted && status != AppPermissionStatus.granted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Notification permission is disabled. Please enable it in Settings to receive dhikr reminders.',
              ),
              duration: Duration(seconds: 4),
            ),
          );
        }
      }

      if (widget.isReminderMode) {
        final reminderId = widget.existingReminder?.id ??
            'rem_${DateTime.now().millisecondsSinceEpoch}';

        final reminder = ZikrReminderEntity(
          id: reminderId,
          zikrId: widget.existingReminder?.zikrId ?? 'default_subhanallah',
          title: title,
          description: description.isNotEmpty ? description : 'Daily Dhikr Reminder',
          time: _formatTimeOfDay(_selectedTime),
          repeatDays: _selectedDays.toList(),
          label: reminderLabel.isNotEmpty
              ? reminderLabel
              : (_selectedDays.length == 7 ? 'Daily' : 'Custom'),
          enabled: widget.existingReminder?.enabled ?? true,
          iconName: widget.existingReminder?.iconName ?? 'sun_horizon',
        );

        if (widget.existingReminder != null) {
          await ref.read(zikrReminderStateNotifierProvider.notifier).updateReminder(reminder);
        } else {
          await ref.read(zikrReminderStateNotifierProvider.notifier).addReminder(reminder);
        }
      } else {
        final arabic = _arabicController.text.trim();
        final targetCount = int.tryParse(_targetCountController.text.trim()) ?? 0;
        final zikrId = DateTime.now().millisecondsSinceEpoch.toString();
        final formattedTime = _formatTimeOfDay(_selectedTime);

        final newZikr = ZikrEntity(
          id: zikrId,
          title: title,
          arabic: arabic.isNotEmpty ? arabic : null,
          targetCount: targetCount,
          currentCount: 0,
          reminderTime: formattedTime,
          repeatDays: _selectedDays.toList(),
          reminderLabel: reminderLabel.isNotEmpty ? reminderLabel : null,
          createdAt: DateTime.now(),
          isCustom: true,
        );

        await ref.read(zikrStateNotifierProvider.notifier).addCustomZikr(newZikr);

        // Also persist as a ZikrReminderEntity linked to this zikr so it appears on Reminders and schedules notifications
        final newReminder = ZikrReminderEntity(
          id: 'rem_$zikrId',
          zikrId: zikrId,
          title: title,
          description: reminderLabel.isNotEmpty ? reminderLabel : 'Daily Dhikr Reminder',
          time: formattedTime,
          repeatDays: _selectedDays.toList(),
          label: reminderLabel.isNotEmpty
              ? reminderLabel
              : (_selectedDays.length == 7 ? 'Daily' : 'Custom'),
          enabled: true,
          iconName: 'sun_horizon',
        );
        await ref.read(zikrReminderStateNotifierProvider.notifier).addReminder(newReminder);
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final isEdit = widget.existingReminder != null;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: 28 + math.max(bottomPadding, bottomInset),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Drag Handle ──
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // ── Header Row ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.isReminderMode
                        ? (isEdit ? 'Edit Dhikr Reminder' : 'Add New Reminder')
                        : 'Add New Custom Dhikr',
                    style: const TextStyle(
                      color: AppColors.onSurfaceStrong,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AppColors.onSurfaceMuted),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // ── Info Banner ──
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCream,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.goldBorder.withValues(alpha: 0.6),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppColors.primaryMedium,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        widget.isReminderMode
                            ? Icons.notifications_active_outlined
                            : Icons.info_outline_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.isReminderMode
                                ? 'Stay consistent with dhikr'
                                : 'Create a dhikr that\'s meaningful to you',
                            style: const TextStyle(
                              color: AppColors.onSurfaceStrong,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.isReminderMode
                                ? 'We\'ll remind you at the best times.'
                                : 'Set a target and we\'ll help you stay consistent.',
                            style: const TextStyle(
                              color: AppColors.onSurfaceMuted,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text('🏮', style: TextStyle(fontSize: 22)),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // ── Dhikr Title (Required) ──
              _buildFieldLabel(widget.isReminderMode ? 'Reminder Title' : 'Dhikr Title', isRequired: true),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                style: const TextStyle(color: AppColors.onSurfaceStrong, fontSize: 14),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
                decoration: _inputDecoration(
                  hintText: widget.isReminderMode
                      ? 'e.g. Morning Dhikr, After Fajr'
                      : 'e.g. SubhanAllah, Alhamdulillah',
                  suffixIcon: _buildBadgeIcon('ع'),
                ),
              ),
              const SizedBox(height: 14),

              // ── Optional Fields depending on mode ──
              if (widget.isReminderMode) ...[
                _buildFieldLabel('Description (Optional)'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _descriptionController,
                  style: const TextStyle(color: AppColors.onSurfaceStrong, fontSize: 14),
                  decoration: _inputDecoration(
                    hintText: 'e.g. Start your day with remembrance',
                    suffixIcon: const Icon(Icons.description_outlined,
                        color: AppColors.primaryMedium, size: 20),
                  ),
                ),
                const SizedBox(height: 14),
              ] else ...[
                _buildFieldLabel('Dhikr in Arabic (Optional)'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _arabicController,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    color: AppColors.onSurfaceStrong,
                    fontSize: 16,
                  ),
                  decoration: _inputDecoration(
                    hintText: 'اكتب الذكر هنا (اختياري)',
                    suffixIcon: _buildBadgeIcon('ع'),
                  ),
                ),
                const SizedBox(height: 14),

                _buildFieldLabel('Target Count'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _targetCountController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppColors.onSurfaceStrong, fontSize: 14),
                  validator: (val) {
                    if (val != null && val.isNotEmpty) {
                      final num = int.tryParse(val);
                      if (num == null || num < 0) {
                        return 'Please enter a valid count';
                      }
                    }
                    return null;
                  },
                  decoration: _inputDecoration(
                    hintText: 'e.g. 100, 500 (Leave empty for no goal)',
                    suffixIcon: const Icon(
                      Icons.track_changes_rounded,
                      color: AppColors.primaryMedium,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // ── Reminder Time Picker ──
              _buildFieldLabel('Reminder Time'),
              const SizedBox(height: 6),
              InkWell(
                onTap: _selectTime,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.surfaceBorder, width: 1.2),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        color: AppColors.primaryMedium,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _formatTimeOfDay(_selectedTime),
                        style: const TextStyle(
                          color: AppColors.onSurfaceStrong,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.onSurfaceMuted,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // ── Repeat Day Toggles ──
              _buildFieldLabel('Repeat'),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: _weekDays.map((day) {
                  final isSelected = _selectedDays.contains(day);
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.0),
                      child: InkWell(
                        onTap: () => _toggleDay(day),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primaryMedium : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primaryMedium
                                  : AppColors.surfaceBorder,
                              width: 1.2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              day,
                              style: TextStyle(
                                color: isSelected ? Colors.white : AppColors.onSurfaceStrong,
                                fontSize: 11.5,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),

              // ── Reminder Label (Optional) ──
              _buildFieldLabel('Reminder Label (Optional)'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _reminderLabelController,
                style: const TextStyle(color: AppColors.onSurfaceStrong, fontSize: 14),
                decoration: _inputDecoration(
                  hintText: 'e.g. Daily, Weekdays, Morning',
                  suffixIcon: const Icon(
                    Icons.local_offer_outlined,
                    color: AppColors.primaryMedium,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // ── Primary Button ──
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryMedium,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_rounded, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              widget.isReminderMode
                                  ? (isEdit ? 'Save Reminder' : 'Add Dhikr Reminder')
                                  : 'Add Dhikr Reminder',
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text, {bool isRequired = false}) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            color: AppColors.onSurfaceStrong,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (isRequired)
          const Text(
            ' *',
            style: TextStyle(color: Colors.red, fontSize: 13.5),
          ),
      ],
    );
  }

  Widget _buildBadgeIcon(String label) {
    return Container(
      width: 32,
      height: 32,
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.primaryMedium,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        color: AppColors.onSurfaceMuted.withValues(alpha: 0.6),
        fontSize: 13,
      ),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      suffixIcon: suffixIcon,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.surfaceBorder, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryMedium, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }
}
