import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../providers/habit_form_provider.dart';
import '../providers/habit_provider.dart';
import '../utils/habit_theme.dart';
import '../widgets/habit_archived_notice.dart';
import '../widgets/habit_category_selector.dart';
import '../widgets/habit_confirmation_dialog.dart';
import '../widgets/habit_form_section.dart';
import '../widgets/habit_frequency_selector.dart';
import '../widgets/habit_header.dart';
import '../widgets/habit_icon_color_picker.dart';
import '../widgets/habit_motivational_banner.dart';
import '../widgets/habit_save_button.dart';
import '../widgets/habit_text_input_field.dart';

class AddEditHabitScreen extends ConsumerStatefulWidget {
  final String? habitId;

  const AddEditHabitScreen({super.key, this.habitId});

  @override
  ConsumerState<AddEditHabitScreen> createState() => _AddEditHabitScreenState();
}

class _AddEditHabitScreenState extends ConsumerState<AddEditHabitScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _descController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _descController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final notifier = ref.read(habitFormProvider.notifier);
      if (widget.habitId != null) {
        await notifier.loadHabit(widget.habitId!);
        final current = ref.read(habitFormProvider);
        _nameController.text = current.name;
        _descController.text = current.description ?? '';
      } else {
        notifier.reset();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    final formState = ref.read(habitFormProvider);
    if (!formState.isDirty) return true;
    return HabitConfirmationDialog.showDiscardDialog(context);
  }

  Future<void> _handleSave() async {
    final notifier = ref.read(habitFormProvider.notifier);
    final savedId = await notifier.save();

    if (savedId != null && mounted) {
      final isEdit = widget.habitId != null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit
                ? 'Habit updated successfully!'
                : 'Habit created successfully!',
          ),
          backgroundColor: AppColors.habitPrimary,
        ),
      );
      Navigator.of(context).pop(savedId);
    }
  }

  Future<void> _handleArchive(bool shouldArchive) async {
    final habitId = widget.habitId;
    if (habitId == null) return;

    final repo = ref.read(habitRepositoryProvider);
    if (shouldArchive) {
      await repo.archiveHabit(habitId);
    } else {
      await repo.unarchiveHabit(habitId);
    }
    await ref.read(habitsListProvider.notifier).loadHabits();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(shouldArchive ? 'Habit archived' : 'Habit unarchived'),
          backgroundColor: AppColors.habitPrimary,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleDelete() async {
    final habitId = widget.habitId;
    if (habitId == null) return;

    final confirm = await HabitConfirmationDialog.showDeleteDialog(context);
    if (confirm && mounted) {
      final repo = ref.read(habitRepositoryProvider);
      await repo.deleteHabit(habitId);
      await ref.read(habitsListProvider.notifier).loadHabits();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Habit deleted'),
            backgroundColor: AppColors.error,
          ),
        );
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(habitFormProvider);
    final notifier = ref.read(habitFormProvider.notifier);
    final homeState = ref.watch(homeStateProvider);

    final isEditMode = widget.habitId != null;
    final title = isEditMode ? 'Edit Habit' : 'Add New Habit';

    // Mode-aware background matching App design system
    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female &&
        homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    final habitTheme = HabitTheme(bgMode);

    return PopScope(
      canPop: !formState.isDirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        bottomNavigationBar: SafeArea(
          child: Container(
            color: habitTheme.sheetBackground,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.floatingNavBarContentPadding - 30,
            ),
            child: HabitSaveButton(
              isSaving: formState.isSaving,
              onSave: _handleSave,
              backgroundColor: habitTheme.primaryAccent,
            ),
          ),
        ),
        body: ModuleBackground(
          mode: bgMode,
          headerContent: HabitHeader(
            title: title,
            isEditMode: isEditMode,
            isArchived: formState.isArchived,
            onBack: () async {
              final shouldPop = await _onWillPop();
              if (shouldPop && context.mounted) {
                Navigator.of(context).pop();
              }
            },
            onToggleArchive: () => _handleArchive(!formState.isArchived),
            onDelete: _handleDelete,
          ),
          bodyContent: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.floatingNavBarContentPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Motivational Banner ──
                const HabitMotivationalBanner(),

                const SizedBox(height: AppSpacing.lg - 4),

                // ── Archived Badge (If viewing archived habit) ──
                if (formState.isArchived) const HabitArchivedNotice(),

                // ── 1. Habit Name (Required) ──
                HabitFormSection(
                  label: 'Habit Name',
                  counterText: '${_nameController.text.length}/50',
                  errorText: formState.errors['name'],
                  child: HabitTextInputField(
                    fieldKey: const Key('habit_name_field'),
                    controller: _nameController,
                    hintText: 'e.g. Read Quran',
                    maxLength: 50,
                    hasError: formState.errors['name'] != null,
                    onChanged: (val) {
                      setState(() {});
                      notifier.setName(val);
                    },
                  ),
                ),

                const SizedBox(height: AppSpacing.md + 2),

                // ── 2. Description (Optional) ──
                HabitFormSection(
                  label: 'Description (Optional)',
                  counterText: '${_descController.text.length}/200',
                  child: HabitTextInputField(
                    fieldKey: const Key('habit_description_field'),
                    controller: _descController,
                    hintText: 'Why are you creating this habit?',
                    maxLength: 200,
                    maxLines: 3,
                    onChanged: (val) {
                      setState(() {});
                      notifier.setDescription(val);
                    },
                  ),
                ),

                const SizedBox(height: AppSpacing.md + 2),

                // ── 3. Icon & Color ──
                HabitFormSection(
                  label: 'Icon & Color',
                  child: HabitIconColorPicker(
                    selectedIconCodePoint: formState.iconCodePoint,
                    selectedColorValue: formState.colorValue,
                    onIconSelected: notifier.setIcon,
                    onColorSelected: notifier.setColor,
                  ),
                ),

                const SizedBox(height: AppSpacing.md + 2),

                // ── 4. Category ──
                HabitFormSection(
                  label: 'Category',
                  child: HabitCategorySelector(
                    selectedCategory: formState.category,
                    onCategoryChanged: notifier.setCategory,
                  ),
                ),

                const SizedBox(height: AppSpacing.md + 2),

                // ── 5. Frequency ──
                HabitFormSection(
                  label: 'Frequency',
                  child: HabitFrequencySelector(
                    selectedFrequency: formState.frequency,
                    onFrequencyChanged: notifier.setFrequency,
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
