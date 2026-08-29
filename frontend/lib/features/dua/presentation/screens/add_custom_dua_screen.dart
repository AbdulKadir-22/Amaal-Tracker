import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/custom_dua_entity.dart';
import '../providers/custom_dua_form_provider.dart';
import '../providers/dua_provider.dart';
import '../widgets/dua_form_section.dart';
import '../widgets/dua_header.dart';
import '../widgets/dua_save_target_selector.dart';

class AddCustomDuaScreen extends ConsumerStatefulWidget {
  final CustomDuaEntity? existingDua;

  const AddCustomDuaScreen({
    super.key,
    this.existingDua,
  });

  @override
  ConsumerState<AddCustomDuaScreen> createState() => _AddCustomDuaScreenState();
}

class _AddCustomDuaScreenState extends ConsumerState<AddCustomDuaScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _arabicController = TextEditingController();
  final TextEditingController _translationController = TextEditingController();
  final TextEditingController _tagInputController = TextEditingController();

  bool _isTranslationExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.existingDua != null) {
        final notifier = ref.read(customDuaFormProvider.notifier);
        notifier.initForEdit(widget.existingDua!);
        _titleController.text = widget.existingDua!.title ?? '';
        _arabicController.text = widget.existingDua!.arabicText;
        _translationController.text = widget.existingDua!.translation ?? '';
        if ((widget.existingDua!.translation ?? '').isNotEmpty) {
          setState(() {
            _isTranslationExpanded = true;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _arabicController.dispose();
    _translationController.dispose();
    _tagInputController.dispose();
    super.dispose();
  }

  Future<void> _pickReminderTime(BuildContext context) async {
    final formNotifier = ref.read(customDuaFormProvider.notifier);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 7, minute: 15),
    );
    if (picked != null) {
      if (!context.mounted) return;
      final formattedTime = picked.format(context);
      formNotifier.updateReminderTime(formattedTime);
      // TODO: Schedule local reminder notification using notification service
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(customDuaFormProvider);
    final formNotifier = ref.read(customDuaFormProvider.notifier);
    final duaState = ref.watch(duaNotifierProvider);

    final isEditMode = widget.existingDua != null;

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Stack(
        children: [
          Column(
            children: [
              // Header
              DuaHeader(
                title: isEditMode ? 'Edit Custom Dua' : 'Create Your Own Dua',
                subtitle: 'Add your personal dua and keep it with you always.',
                showBackButton: true,
              ),

              // Form Sheet Container
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFFDF7),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Section 1: Dua Title (Optional)
                        DuaFormSection(
                          icon: Icons.bookmark_border_rounded,
                          label: 'Dua Title',
                          isOptional: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: const Color(0xFFE2E8E4)),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                child: TextField(
                                  controller: _titleController,
                                  maxLength: 60,
                                  onChanged: (val) => formNotifier.updateTitle(val),
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: const Color(0xFF17352B),
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'E.g. Dua for Strength',
                                    hintStyle: GoogleFonts.inter(
                                      fontSize: 13.5,
                                      color: const Color(0xFFA0B0A8),
                                    ),
                                    border: InputBorder.none,
                                    counterText: '',
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${formState.title.length}/60',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: const Color(0xFF8FA399),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Section 2: Write Your Dua (Required)
                        DuaFormSection(
                          icon: Icons.edit_outlined,
                          label: 'Write Your Dua',
                          isOptional: false,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: formState.validationError != null
                                        ? const Color(0xFFDC2626)
                                        : const Color(0xFFE2E8E4),
                                    width: formState.validationError != null ? 1.5 : 1.0,
                                  ),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                child: Stack(
                                  children: [
                                    TextField(
                                      controller: _arabicController,
                                      maxLines: 6,
                                      minLines: 4,
                                      maxLength: 500,
                                      textDirection: TextDirection.rtl,
                                      onChanged: (val) => formNotifier.updateArabicText(val),
                                      style: GoogleFonts.amiri(
                                        fontSize: 18,
                                        height: 1.6,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF17352B),
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Write your dua in Arabic...',
                                        hintStyle: GoogleFonts.inter(
                                          fontSize: 13.5,
                                          color: const Color(0xFFA0B0A8),
                                        ),
                                        hintTextDirection: TextDirection.ltr,
                                        border: InputBorder.none,
                                        counterText: '',
                                      ),
                                    ),
                                    const Positioned(
                                      bottom: 4,
                                      right: 4,
                                      child: Icon(
                                        Icons.keyboard_outlined,
                                        color: Color(0xFF8FA399),
                                        size: 20,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  if (formState.validationError != null)
                                    Expanded(
                                      child: Text(
                                        formState.validationError!,
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          color: const Color(0xFFDC2626),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    )
                                  else
                                    const Spacer(),
                                  Text(
                                    '${formState.arabicText.length}/500',
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      color: const Color(0xFF8FA399),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Section 3: Add Translation (Optional - Collapsible)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE2E8E4)),
                          ),
                          child: Theme(
                            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              initiallyExpanded: _isTranslationExpanded,
                              onExpansionChanged: (expanded) {
                                setState(() {
                                  _isTranslationExpanded = expanded;
                                });
                              },
                              leading: Container(
                                width: 28,
                                height: 28,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEFF7F1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.translate_rounded,
                                  color: Color(0xFF287948),
                                  size: 15,
                                ),
                              ),
                              title: Row(
                                children: [
                                  Text(
                                    'Add Translation',
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF17352B),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '(Optional)',
                                    style: GoogleFonts.inter(
                                      fontSize: 12.5,
                                      color: const Color(0xFF8FA399),
                                    ),
                                  ),
                                ],
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: TextField(
                                    controller: _translationController,
                                    maxLines: 3,
                                    minLines: 2,
                                    onChanged: (val) => formNotifier.updateTranslation(val),
                                    style: GoogleFonts.inter(
                                      fontSize: 13.5,
                                      color: const Color(0xFF17352B),
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Enter translation in English or preferred language...',
                                      hintStyle: GoogleFonts.inter(
                                        fontSize: 13,
                                        color: const Color(0xFFA0B0A8),
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: Color(0xFFE2E8E4)),
                                      ),
                                      contentPadding: const EdgeInsets.all(12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Section 4: Category (Optional)
                        DuaFormSection(
                          icon: Icons.grid_view_rounded,
                          label: 'Category',
                          isOptional: true,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFFE2E8E4)),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<int?>(
                                value: formState.categoryId,
                                hint: Text(
                                  'Select a category',
                                  style: GoogleFonts.inter(
                                    fontSize: 13.5,
                                    color: const Color(0xFFA0B0A8),
                                  ),
                                ),
                                isExpanded: true,
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: Color(0xFF8FA399),
                                ),
                                items: [
                                  DropdownMenuItem<int?>(
                                    value: null,
                                    child: Text(
                                      'None (Uncategorized)',
                                      style: GoogleFonts.inter(
                                        fontSize: 13.5,
                                        color: const Color(0xFF6B7C73),
                                      ),
                                    ),
                                  ),
                                  ...duaState.categories.map((CategoryEntity category) {
                                    return DropdownMenuItem<int?>(
                                      value: category.id,
                                      child: Text(
                                        category.name,
                                        style: GoogleFonts.inter(
                                          fontSize: 13.5,
                                          color: const Color(0xFF17352B),
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                                onChanged: (val) => formNotifier.updateCategory(val),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Section 5: Tags (Optional)
                        DuaFormSection(
                          icon: Icons.label_outline_rounded,
                          label: 'Tags',
                          isOptional: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: const Color(0xFFE2E8E4)),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _tagInputController,
                                        onSubmitted: (val) {
                                          formNotifier.addTag(val);
                                          _tagInputController.clear();
                                        },
                                        style: GoogleFonts.inter(
                                          fontSize: 13.5,
                                          color: const Color(0xFF17352B),
                                        ),
                                        decoration: InputDecoration(
                                          hintText: 'Add tags (e.g. morning, protection)...',
                                          hintStyle: GoogleFonts.inter(
                                            fontSize: 13,
                                            color: const Color(0xFFA0B0A8),
                                          ),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.add_circle_outline_rounded,
                                        color: Color(0xFF287948),
                                        size: 22,
                                      ),
                                      onPressed: () {
                                        if (_tagInputController.text.isNotEmpty) {
                                          formNotifier.addTag(_tagInputController.text);
                                          _tagInputController.clear();
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              if (formState.tags.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: formState.tags.map((tag) {
                                    return Chip(
                                      label: Text(
                                        '#$tag',
                                        style: GoogleFonts.inter(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF287948),
                                        ),
                                      ),
                                      backgroundColor: const Color(0xFFEFF7F1),
                                      deleteIcon: const Icon(
                                        Icons.close_rounded,
                                        size: 14,
                                        color: Color(0xFF287948),
                                      ),
                                      onDeleted: () => formNotifier.removeTag(tag),
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      visualDensity: VisualDensity.compact,
                                    );
                                  }).toList(),
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Section 6: Set Reminder (Optional)
                        DuaFormSection(
                          icon: Icons.notifications_none_rounded,
                          label: 'Set Reminder',
                          isOptional: true,
                          child: InkWell(
                            onTap: () => _pickReminderTime(context),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFE2E8E4)),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today_outlined,
                                    color: Color(0xFF8FA399),
                                    size: 18,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    formState.reminderTime ?? 'Select time',
                                    style: GoogleFonts.inter(
                                      fontSize: 13.5,
                                      color: formState.reminderTime != null
                                          ? const Color(0xFF17352B)
                                          : const Color(0xFFA0B0A8),
                                    ),
                                  ),
                                  const Spacer(),
                                  if (formState.reminderTime != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFF7F1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        formState.reminderTime!,
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF287948),
                                        ),
                                      ),
                                    )
                                  else
                                    const Icon(
                                      Icons.access_time_rounded,
                                      color: Color(0xFF8FA399),
                                      size: 18,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Section 7: Save to
                        DuaFormSection(
                          icon: Icons.folder_open_rounded,
                          label: 'Save to',
                          isOptional: false,
                          child: DuaSaveTargetSelector(
                            selected: formState.saveTarget,
                            onChanged: (target) => formNotifier.updateSaveTarget(target),
                          ),
                        ),

                        const SizedBox(height: 28),

                        // Save Dua Button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: formState.isSaving
                                ? null
                                : () async {
                                    final success = await formNotifier.save();
                                    if (success && context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            isEditMode
                                                ? 'Dua updated successfully!'
                                                : 'Dua saved successfully!',
                                          ),
                                          backgroundColor: const Color(0xFF287948),
                                        ),
                                      );
                                      Navigator.of(context).pop();
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF17352B),
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: formState.isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : const Icon(
                                    Icons.save_outlined,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                            label: Text(
                              isEditMode ? 'Update Dua' : 'Save Dua',
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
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
