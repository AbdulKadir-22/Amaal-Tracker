import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/zikr_entity.dart';

class AddZikrSheet extends ConsumerStatefulWidget {
  const AddZikrSheet({super.key});

  @override
  ConsumerState<AddZikrSheet> createState() => _AddZikrSheetState();
}

class _AddZikrSheetState extends ConsumerState<AddZikrSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _arabicController = TextEditingController();
  final _targetCountController = TextEditingController(text: '100');
  final _reminderLabelController = TextEditingController();

  TimeOfDay _selectedTime = const TimeOfDay(hour: 7, minute: 0);
  final List<String> _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final Set<String> _selectedDays = {'Mon', 'Tue', 'Wed', 'Thu', 'Fri'};

  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _arabicController.dispose();
    _targetCountController.dispose();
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
    final arabic = _arabicController.text.trim();
    final targetCount = int.tryParse(_targetCountController.text.trim()) ?? 100;
    final reminderLabel = _reminderLabelController.text.trim();

    setState(() {
      _isSubmitting = true;
    });

    try {
      final newZikr = ZikrEntity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        arabic: arabic.isNotEmpty ? arabic : null,
        targetCount: targetCount,
        currentCount: 0,
        reminderTime: _formatTimeOfDay(_selectedTime),
        repeatDays: _selectedDays.toList(),
        reminderLabel: reminderLabel.isNotEmpty ? reminderLabel : null,
        createdAt: DateTime.now(),
        isCustom: true,
      );

      await ref.read(zikrStateNotifierProvider.notifier).addCustomZikr(newZikr);

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add dhikr: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: 24 + bottomInset,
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
                  const Text(
                    'Add New Custom Dhikr',
                    style: TextStyle(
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
                      child: const Icon(
                        Icons.info_outline_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Create a dhikr that\'s meaningful to you',
                            style: TextStyle(
                              color: AppColors.onSurfaceStrong,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Set a target and we\'ll help you stay consistent.',
                            style: TextStyle(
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
              _buildFieldLabel('Dhikr Title', isRequired: true),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                style: const TextStyle(color: AppColors.onSurfaceStrong, fontSize: 14),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a title for your dhikr';
                  }
                  return null;
                },
                decoration: _inputDecoration(
                  hintText: 'e.g. SubhanAllah, Alhamdulillah',
                  suffixIcon: _buildBadgeIcon('ع'),
                ),
              ),
              const SizedBox(height: 14),

              // ── Dhikr in Arabic (Optional) ──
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

              // ── Target Count ──
              _buildFieldLabel('Target Count'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _targetCountController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AppColors.onSurfaceStrong, fontSize: 14),
                validator: (val) {
                  if (val != null && val.isNotEmpty) {
                    final num = int.tryParse(val);
                    if (num == null || num <= 0) {
                      return 'Please enter a valid count';
                    }
                  }
                  return null;
                },
                decoration: _inputDecoration(
                  hintText: 'e.g. 100, 500, 1000',
                  suffixIcon: Container(
                    padding: const EdgeInsets.all(8),
                    child: const Icon(
                      Icons.track_changes_rounded,
                      color: AppColors.primaryMedium,
                      size: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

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

              // ── Repeat Day Toggle Buttons ──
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
                  hintText: 'e.g. Morning, After Fajr',
                  suffixIcon: Container(
                    padding: const EdgeInsets.all(8),
                    child: const Icon(
                      Icons.local_offer_outlined,
                      color: AppColors.primaryMedium,
                      size: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // ── Primary Button: + Add Dhikr Reminder ──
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
                          children: const [
                            Icon(Icons.add_rounded, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Add Dhikr Reminder',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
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
