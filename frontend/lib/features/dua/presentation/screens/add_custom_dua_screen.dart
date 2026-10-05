import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../constants/enums/gender.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/custom_dua_entity.dart';
import '../providers/custom_dua_form_provider.dart';
import '../providers/dua_provider.dart';
import '../widgets/dua_form_section.dart';
import '../widgets/dua_header.dart';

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
  final TextEditingController _duaTextController = TextEditingController();
  final TextEditingController _transliterationController = TextEditingController();
  final TextEditingController _translationController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();

  bool _isTranslationExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.existingDua != null) {
        final notifier = ref.read(customDuaFormProvider.notifier);
        notifier.initForEdit(widget.existingDua!);
        _titleController.text = widget.existingDua!.title;
        _duaTextController.text = widget.existingDua!.arabicText ?? '';
        _transliterationController.text = widget.existingDua!.transliteration ?? '';
        _translationController.text = widget.existingDua!.translation ?? '';
        _referenceController.text = widget.existingDua!.reference ?? '';
        if ((widget.existingDua!.translation ?? '').isNotEmpty) {
          setState(() => _isTranslationExpanded = true);
        }
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _duaTextController.dispose();
    _transliterationController.dispose();
    _translationController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(customDuaFormProvider);
    final formNotifier = ref.read(customDuaFormProvider.notifier);
    final duaState = ref.watch(duaNotifierProvider);
    final homeState = ref.watch(homeStateProvider);

    final isEditMode = widget.existingDua != null;

    // Mode-aware background
    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female && homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    final Color sheetColor = switch (bgMode) {
      HomeBackgroundMode.ramadan => AppColors.homeBackgroundRamadan,
      HomeBackgroundMode.menstrual => AppColors.homeBackgroundMenstrual,
      HomeBackgroundMode.defaultMode => RamadanColors.background,
    };

    return Scaffold(
      backgroundColor: Colors.transparent,
      // ── Sticky Save Button pinned above keyboard / nav bar ──
      bottomNavigationBar: SafeArea(
        child: Container(
          color: sheetColor,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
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
                              isEditMode ? 'Dua updated successfully!' : 'Dua saved to My Duas!',
                            ),
                            backgroundColor: AppColors.primaryLight,
                          ),
                        );
                        Navigator.of(context).pop();
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.primaryDark.withValues(alpha: 0.5),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                  : const Icon(Icons.save_outlined, size: 20, color: Colors.white),
              label: Text(
                isEditMode ? 'Update Dua' : 'Save to My Duas',
                style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),

      body: Column(
        children: [
          // ── Mode-aware Header ──
          DuaHeader(
            mode: bgMode,
            title: isEditMode ? 'Edit Dua' : 'Create Your Own Dua',
            subtitle: 'Write your dua in any language and keep it with you always.',
            showBackButton: true,
          ),

          // ── Scrollable Form Sheet ──
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: sheetColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ─── Section 1: Title (Required) ───
                    DuaFormSection(
                      icon: Icons.bookmark_border_rounded,
                      label: 'Dua Title',
                      isOptional: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: RamadanColors.border),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                            child: TextField(
                              controller: _titleController,
                              maxLength: 60,
                              onChanged: (val) => formNotifier.updateTitle(val),
                              style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurface),
                              decoration: InputDecoration(
                                hintText: 'E.g. Dua for Strength',
                                hintStyle: GoogleFonts.inter(
                                  fontSize: 13.5,
                                  color: AppColors.textMuted,
                                ),
                                border: InputBorder.none,
                                counterText: '',
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${formState.title.length}/60',
                            style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ─── Section 2: Write Your Dua in Arabic (Optional) ───
                    DuaFormSection(
                      icon: Icons.edit_outlined,
                      label: 'Dua in Arabic',
                      isOptional: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: formState.validationError != null
                                    ? RamadanColors.error
                                    : RamadanColors.border,
                                width: formState.validationError != null ? 1.5 : 1.0,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            child: TextField(
                              controller: _duaTextController,
                              maxLines: 6,
                              minLines: 4,
                              maxLength: 500,
                              // LTR direction — user can write in any language
                              textDirection: TextDirection.ltr,
                              onChanged: (val) => formNotifier.updateArabicText(val),
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                height: 1.6,
                                color: AppColors.onSurface,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Write your dua in any language...',
                                hintStyle: GoogleFonts.inter(
                                  fontSize: 13.5,
                                  color: AppColors.textMuted,
                                ),
                                border: InputBorder.none,
                                counterText: '',
                              ),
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
                                      color: RamadanColors.error,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                )
                              else
                                const Spacer(),
                              Text(
                                '${formState.arabicText.length}/500',
                                style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ─── Section: Transliteration (Optional) ───
                    DuaFormSection(
                      icon: Icons.sort_by_alpha_rounded,
                      label: 'Transliteration',
                      isOptional: true,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: RamadanColors.border),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        child: TextField(
                          controller: _transliterationController,
                          maxLines: 4,
                          minLines: 2,
                          onChanged: (val) => formNotifier.updateTransliteration(val),
                          style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurface),
                          decoration: InputDecoration(
                            hintText: 'Enter transliteration...',
                            hintStyle: GoogleFonts.inter(fontSize: 13.5, color: AppColors.textMuted),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ─── Section 3: Translation (Optional, collapsible) ───
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: RamadanColors.border),
                      ),
                      child: Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          initiallyExpanded: _isTranslationExpanded,
                          onExpansionChanged: (expanded) {
                            setState(() => _isTranslationExpanded = expanded);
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
                              color: AppColors.primaryLight,
                              size: 15,
                            ),
                          ),
                          title: Row(
                            children: [
                              Text(
                                'Add Translation / Meaning',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onSurface,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '(Optional)',
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  color: AppColors.textMuted,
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
                                  color: AppColors.onSurface,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Enter translation or meaning in any language...',
                                  hintStyle: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: AppColors.textMuted,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: RamadanColors.border),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: AppColors.primaryLight),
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

                    // ─── Section: Reference (Optional) ───
                    DuaFormSection(
                      icon: Icons.menu_book_rounded,
                      label: 'Reference',
                      isOptional: true,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: RamadanColors.border),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        child: TextField(
                          controller: _referenceController,
                          onChanged: (val) => formNotifier.updateReference(val),
                          style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurface),
                          decoration: InputDecoration(
                            hintText: 'E.g. Quran 2:201 or Hisnul Muslim',
                            hintStyle: GoogleFonts.inter(fontSize: 13.5, color: AppColors.textMuted),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ─── Section 4: Category (Required) ───
                    DuaFormSection(
                      icon: Icons.grid_view_rounded,
                      label: 'Category',
                      isOptional: false,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: RamadanColors.border),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int?>(
                            value: formState.categoryId,
                            hint: Text(
                              'Select a category',
                              style: GoogleFonts.inter(
                                fontSize: 13.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                            isExpanded: true,
                            dropdownColor: Colors.white,
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.textMuted,
                            ),
                            items: [
                              DropdownMenuItem<int?>(
                                value: null,
                                child: Text(
                                  'None (Uncategorized)',
                                  style: GoogleFonts.inter(
                                    fontSize: 13.5,
                                    color: AppColors.onSurfaceMuted,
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
                                      color: AppColors.onSurface,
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

                    // Extra bottom padding so content doesn't hide behind the sticky save button
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
