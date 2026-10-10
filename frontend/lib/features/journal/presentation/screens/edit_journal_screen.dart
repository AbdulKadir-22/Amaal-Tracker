import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/di/providers.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../features/home/presentation/providers/home_state_provider.dart';
import '../../../../features/home/presentation/widgets/home_background.dart';
import '../providers/journal_form_provider.dart';
import '../utils/journal_theme.dart';
import '../widgets/reflection_chip.dart';

class EditJournalScreen extends ConsumerStatefulWidget {
  final String journalId;
  const EditJournalScreen({super.key, required this.journalId});

  @override
  ConsumerState<EditJournalScreen> createState() => _EditJournalScreenState();
}

class _EditJournalScreenState extends ConsumerState<EditJournalScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  final _reflectionController = TextEditingController();
  late DateTime _selectedDate;

  static const List<String> _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  String get _formattedDate =>
      '${_selectedDate.day} ${_months[_selectedDate.month - 1]} ${_selectedDate.year}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      ref.read(journalFormNotifierProvider.notifier).setDate(picked);
    }
  }

  @override
  void initState() {
    super.initState();
    final listState = ref.read(journalListNotifierProvider);
    final journal   = listState.journals.firstWhere((j) => j.id == widget.journalId);

    _selectedDate      = journal.date;
    _titleController   = TextEditingController(text: journal.title);
    _contentController = TextEditingController(text: journal.content);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(journalFormNotifierProvider.notifier);
      notifier.reset(date: journal.date);
      notifier.setTitle(journal.title);
      notifier.setContent(journal.content);
      for (final refText in journal.keyReflections) {
        notifier.addReflection(refText);
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _reflectionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ── Mode resolution ────────────────────────────────────────────────
    final homeState   = ref.watch(homeStateProvider);
    final isFemale    = homeState.gender == Gender.female;
    final isMenstrual = isFemale && homeState.isMenstrualModeActive;
    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (isMenstrual) {
      bgMode = HomeBackgroundMode.menstrual;
    }
    final theme = JournalTheme(bgMode);

    final formState    = ref.watch(journalFormNotifierProvider);
    final notifier     = ref.read(journalFormNotifierProvider.notifier);
    final listState    = ref.watch(journalListNotifierProvider);
    final listNotifier = ref.read(journalListNotifierProvider.notifier);
    final journal      = listState.journals.firstWhere((j) => j.id == widget.journalId);

    ref.listen<JournalFormState>(journalFormNotifierProvider, (previous, next) {
      if (next.isSaved && !(previous?.isSaved ?? false)) {
        listNotifier.loadJournals();
        context.pop();
      } else if (next.error != null && next.error != previous?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!), backgroundColor: Colors.red),
        );
      }
    });

    return Scaffold(
      backgroundColor: theme.sheetBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primaryMedium,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Edit Journal',
              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
            ),
            Text(
              'Update your journal entry',
              style: TextStyle(color: Color(0xFFD1FAE5), fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz_rounded, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Date picker ──────────────────────────────────────────────
            _SectionLabel('Date', theme: theme),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                decoration: BoxDecoration(
                  color: theme.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.cardBorder),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 17, color: theme.accent),
                    const SizedBox(width: 10),
                    Text(
                      _formattedDate,
                      style: TextStyle(
                        color: theme.titleText,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.keyboard_arrow_down_rounded, color: theme.subtext, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Title ────────────────────────────────────────────────────
            _SectionLabel('Title', theme: theme, icon: Icons.edit_outlined),
            const SizedBox(height: 8),
            _StyledTextField(
              controller: _titleController,
              hintText: 'Give your entry a title...',
              onChanged: notifier.setTitle,
              theme: theme,
              maxLines: 1,
              maxLength: 100,
            ),
            const SizedBox(height: 20),

            // ── Journal Entry ────────────────────────────────────────────
            _SectionLabel('Journal Entry', theme: theme, icon: Icons.edit_outlined),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${_contentController.text.length}/2000',
                style: TextStyle(fontSize: 11, color: theme.subtext),
              ),
            ),
            const SizedBox(height: 4),
            _StyledTextField(
              controller: _contentController,
              hintText: 'Write your thoughts, reflections...',
              onChanged: notifier.setContent,
              theme: theme,
              maxLines: 10,
              maxLength: 2000,
            ),
            const SizedBox(height: 20),

            // ── Key Reflections ───────────────────────────────────────────
            Row(
              children: [
                Icon(Icons.check_circle_outline_rounded, size: 16, color: theme.accent),
                const SizedBox(width: 6),
                Text(
                  'Key Reflections',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: theme.titleText,
                  ),
                ),
                Text(
                  ' (Optional)',
                  style: TextStyle(fontSize: 12, color: theme.subtext),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Existing reflections
            ...formState.keyReflections.asMap().entries.map((entry) => ReflectionChip(
                  text: entry.value,
                  theme: theme,
                  onDelete: () => notifier.removeReflection(entry.key),
                )),

            // Add new reflection
            Container(
              decoration: BoxDecoration(
                color: theme.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.cardBorder),
              ),
              child: TextField(
                controller: _reflectionController,
                style: TextStyle(color: theme.titleText, fontSize: 14),
                decoration: InputDecoration(
                  hintText: '+ Add another point',
                  hintStyle: TextStyle(color: theme.subtext.withValues(alpha: 0.6), fontSize: 14),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(14),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.add_circle_rounded, color: theme.accent),
                    onPressed: () {
                      notifier.addReflection(_reflectionController.text);
                      _reflectionController.clear();
                    },
                  ),
                ),
                onSubmitted: (val) {
                  notifier.addReflection(val);
                  _reflectionController.clear();
                },
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Update
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.accent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: formState.isLoading
                    ? null
                    : () => notifier.updateJournal(journal),
                child: formState.isLoading
                    ? const SizedBox(
                        width: 22, height: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Text(
                        'Update Journal',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
              ),
              const SizedBox(height: 10),
              // Delete
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  minimumSize: const Size(double.infinity, 48),
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  listNotifier.deleteJournal(journal.id);
                  context.go(RouteNames.journalListPath);
                },
                child: const Text(
                  'Delete Journal',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Shared local widgets
// ---------------------------------------------------------------------------

class _SectionLabel extends StatelessWidget {
  final String text;
  final JournalTheme theme;
  final IconData? icon;
  const _SectionLabel(this.text, {required this.theme, this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: theme.accent),
          const SizedBox(width: 6),
        ],
        Text(
          text,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: theme.titleText),
        ),
      ],
    );
  }
}

class _StyledTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final JournalTheme theme;
  final int maxLines;
  final int maxLength;

  const _StyledTextField({
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.theme,
    required this.maxLines,
    required this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: theme.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.cardBorder),
          ),
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            maxLines: maxLines,
            style: TextStyle(color: theme.titleText, fontSize: 14, height: 1.5),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(color: theme.subtext.withValues(alpha: 0.6), fontSize: 14),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(14),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${controller.text.length}/$maxLength',
              style: TextStyle(fontSize: 11, color: theme.subtext),
            ),
          ),
        ),
      ],
    );
  }
}
