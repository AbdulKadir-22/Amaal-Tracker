import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../providers/habit_form_provider.dart';
import '../providers/habit_provider.dart';
import '../widgets/habit_form_section.dart';
import '../widgets/habit_frequency_selector.dart';
import '../widgets/habit_icon_color_picker.dart';
import '../widgets/habit_motivational_banner.dart';

class AddEditHabitScreen extends ConsumerStatefulWidget {
  final String? habitId;

  const AddEditHabitScreen({
    super.key,
    this.habitId,
  });

  @override
  ConsumerState<AddEditHabitScreen> createState() => _AddEditHabitScreenState();
}

class _AddEditHabitScreenState extends ConsumerState<AddEditHabitScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _descController;

  static const List<String> _categories = [
    'Personal',
    'Spiritual',
    'Health',
    'Learning',
    'Other',
  ];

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

    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Discard changes?',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'You have unsaved changes. Are you sure you want to discard them?',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep Editing'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFD9534F),
            ),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return shouldDiscard ?? false;
  }

  Future<void> _handleSave() async {
    final notifier = ref.read(habitFormProvider.notifier);
    final savedId = await notifier.save();

    if (savedId != null && mounted) {
      final isEdit = widget.habitId != null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit ? 'Habit updated successfully!' : 'Habit created successfully!',
          ),
          backgroundColor: const Color(0xFF185538),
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
          content: Text(
            shouldArchive ? 'Habit archived' : 'Habit unarchived',
          ),
          backgroundColor: const Color(0xFF185538),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleDelete() async {
    final habitId = widget.habitId;
    if (habitId == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Delete Habit',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Are you sure you want to delete this habit and all its logged history? This cannot be undone.',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFD9534F),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final repo = ref.read(habitRepositoryProvider);
      await repo.deleteHabit(habitId);
      await ref.read(habitsListProvider.notifier).loadHabits();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Habit deleted'),
            backgroundColor: Color(0xFFD9534F),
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

    // Mode-aware background matching Dua module
    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female &&
        homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    final Color sheetColor = switch (bgMode) {
      HomeBackgroundMode.ramadan => AppColors.homeBackgroundRamadan,
      HomeBackgroundMode.menstrual => AppColors.homeBackgroundMenstrual,
      HomeBackgroundMode.defaultMode => const Color(0xFFFBFBF6),
    };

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
            color: sheetColor,
            padding: const EdgeInsets.fromLTRB(
              16,
              8,
              16,
              AppSpacing.floatingNavBarContentPadding - 30,
            ),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                key: const Key('save_habit_button'),
                onPressed: formState.isSaving ? null : _handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF185538),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                      const Color(0xFF185538).withValues(alpha: 0.5),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: formState.isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        'Save Habit',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        ),
        body: ModuleBackground(
          mode: bgMode,
          headerContent: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              children: [
                IconButton(
                  onPressed: () async {
                    final shouldPop = await _onWillPop();
                    if (shouldPop && context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (isEditMode)
                  PopupMenuButton<String>(
                    icon: const Icon(
                      Icons.more_horiz_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (value) {
                      if (value == 'archive') {
                        _handleArchive(!formState.isArchived);
                      } else if (value == 'delete') {
                        _handleDelete();
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'archive',
                        child: Row(
                          children: [
                            Icon(
                              formState.isArchived
                                  ? Icons.unarchive_outlined
                                  : Icons.archive_outlined,
                              size: 18,
                              color: const Color(0xFF185538),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              formState.isArchived ? 'Unarchive' : 'Archive',
                              style: GoogleFonts.inter(fontSize: 13.5),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: Color(0xFFD9534F),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Delete',
                              style: GoogleFonts.inter(
                                fontSize: 13.5,
                                color: const Color(0xFFD9534F),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  const SizedBox(width: 48), // Balance back button spacing
              ],
            ),
          ),
          bodyContent: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              16.0,
              16.0,
              16.0,
              AppSpacing.floatingNavBarContentPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Motivational Banner ──
                const HabitMotivationalBanner(),

                const SizedBox(height: 20),

                // ── Archived Badge (If viewing archived habit) ──
                if (formState.isArchived) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3CD),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFFEEBA)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 16,
                          color: Color(0xFF856404),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'This habit is currently archived',
                          style: GoogleFonts.inter(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF856404),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // ── 1. Habit Name (Required) ──
                HabitFormSection(
                  label: 'Habit Name',
                  counterText: '${_nameController.text.length}/50',
                  errorText: formState.errors['name'],
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: formState.errors['name'] != null
                            ? const Color(0xFFD9534F)
                            : const Color(0xFFD5E3D8),
                        width: 1,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    child: TextField(
                      key: const Key('habit_name_field'),
                      controller: _nameController,
                      maxLength: 50,
                      onChanged: (val) {
                        setState(() {});
                        notifier.setName(val);
                      },
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFF17352B),
                      ),
                      decoration: const InputDecoration(
                        hintText: 'e.g. Read Quran',
                        hintStyle: TextStyle(
                          color: Color(0xFF8FA399),
                          fontSize: 13.5,
                        ),
                        border: InputBorder.none,
                        counterText: '',
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // ── 2. Description (Optional) ──
                HabitFormSection(
                  label: 'Description (Optional)',
                  counterText: '${_descController.text.length}/200',
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFFD5E3D8),
                        width: 1,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    child: TextField(
                      key: const Key('habit_description_field'),
                      controller: _descController,
                      maxLines: 3,
                      maxLength: 200,
                      onChanged: (val) {
                        setState(() {});
                        notifier.setDescription(val);
                      },
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFF17352B),
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Why are you creating this habit?',
                        hintStyle: TextStyle(
                          color: Color(0xFF8FA399),
                          fontSize: 13.5,
                        ),
                        border: InputBorder.none,
                        counterText: '',
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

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

                const SizedBox(height: 18),

                // ── 4. Category ──
                HabitFormSection(
                  label: 'Category',
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFFD5E3D8),
                        width: 1,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: formState.category,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF53665D),
                        ),
                        onChanged: (val) {
                          if (val != null) notifier.setCategory(val);
                        },
                        items: _categories.map((cat) {
                          return DropdownMenuItem<String>(
                            value: cat,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.person_outline_rounded,
                                  size: 18,
                                  color: Color(0xFF1E5B3A),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  cat,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF17352B),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // ── 5. Frequency ──
                HabitFormSection(
                  label: 'Frequency',
                  child: HabitFrequencySelector(
                    selectedFrequency: formState.frequency,
                    onFrequencyChanged: notifier.setFrequency,
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
