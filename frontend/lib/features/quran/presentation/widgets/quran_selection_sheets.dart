import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/surah_entity.dart';

abstract class QuranSelectionSheets {
  /// Opens a searchable bottom sheet with all 114 Surahs.
  static Future<void> showSurahPicker({
    required BuildContext context,
    required List<SurahEntity> surahs,
    required int currentSurahId,
    required ValueChanged<int> onSelect,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _SurahPickerSheet(
          surahs: surahs,
          currentSurahId: currentSurahId,
          onSelect: onSelect,
        );
      },
    );
  }

  /// Opens a bottom sheet to jump to any page between 1 and 604.
  static Future<void> showPagePicker({
    required BuildContext context,
    required int currentPage,
    required ValueChanged<int> onSelect,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _PagePickerSheet(
          currentPage: currentPage,
          onSelect: onSelect,
        );
      },
    );
  }

  /// Opens a bottom sheet to select from the 30 Juz.
  static Future<void> showJuzPicker({
    required BuildContext context,
    required int currentJuz,
    required ValueChanged<int> onSelect,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _JuzPickerSheet(
          currentJuz: currentJuz,
          onSelect: onSelect,
        );
      },
    );
  }
}

class _SurahPickerSheet extends StatefulWidget {
  final List<SurahEntity> surahs;
  final int currentSurahId;
  final ValueChanged<int> onSelect;

  const _SurahPickerSheet({
    required this.surahs,
    required this.currentSurahId,
    required this.onSelect,
  });

  @override
  State<_SurahPickerSheet> createState() => _SurahPickerSheetState();
}

class _SurahPickerSheetState extends State<_SurahPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<SurahEntity> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = widget.surahs;
    _searchController.addListener(_onSearch);
  }

  void _onSearch() {
    final q = _searchController.text.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filtered = widget.surahs;
      } else {
        _filtered = widget.surahs.where((s) {
          final idStr = s.id.toString();
          final eng = s.nameEnglish.toLowerCase();
          final trans = s.nameTransliteration.toLowerCase();
          final arab = s.nameArabic;
          return idStr.contains(q) ||
              eng.contains(q) ||
              trans.contains(q) ||
              arab.contains(q);
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.surfaceDivider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Select Surah',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurfaceStrong,
            ),
          ),
          const SizedBox(height: 12),
          // Search box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search Surah...',
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.onSurfaceMuted),
                filled: true,
                fillColor: AppColors.homeBackgroundDefault,
                contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              itemCount: _filtered.length,
              separatorBuilder: (context, index) => const Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: AppColors.surfaceBorder,
              ),
              itemBuilder: (context, index) {
                final surah = _filtered[index];
                final isSelected = surah.id == widget.currentSurahId;
                return ListTile(
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryMedium
                          : AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${surah.id}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : AppColors.primaryMedium,
                      ),
                    ),
                  ),
                  title: Text(
                    surah.nameTransliteration,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected ? AppColors.primaryMedium : AppColors.onSurfaceStrong,
                    ),
                  ),
                  subtitle: Text(
                    '${surah.nameEnglish} • ${surah.ayahCount} Ayahs',
                    style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceMuted),
                  ),
                  trailing: Text(
                    surah.nameArabic,
                    style: const TextStyle(
                      fontFamily: 'AmiriQuran',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryMedium,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    widget.onSelect(surah.id);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PagePickerSheet extends StatefulWidget {
  final int currentPage;
  final ValueChanged<int> onSelect;

  const _PagePickerSheet({
    required this.currentPage,
    required this.onSelect,
  });

  @override
  State<_PagePickerSheet> createState() => _PagePickerSheetState();
}

class _PagePickerSheetState extends State<_PagePickerSheet> {
  final TextEditingController _pageController = TextEditingController();
  String? _error;

  void _submit() {
    final page = int.tryParse(_pageController.text.trim());
    if (page == null || page < 1 || page > 604) {
      setState(() => _error = 'Enter a page between 1 and 604');
      return;
    }
    Navigator.pop(context);
    widget.onSelect(page);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        top: 16,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.surfaceDivider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Go to Page (1 - 604)',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurfaceStrong,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _pageController,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Page (current: ${widget.currentPage})',
                    errorText: _error,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onSubmitted: (_) => _submit(),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryMedium,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Go', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _JuzPickerSheet extends StatelessWidget {
  final int currentJuz;
  final ValueChanged<int> onSelect;

  const _JuzPickerSheet({
    required this.currentJuz,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.surfaceDivider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Select Juz (1 - 30)',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurfaceStrong,
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.1,
              ),
              itemCount: 30,
              itemBuilder: (context, index) {
                final juzNum = index + 1;
                final isSelected = juzNum == currentJuz;
                return InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    onSelect(juzNum);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryMedium
                          : AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryMedium
                            : AppColors.surfaceBorder,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$juzNum',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : AppColors.primaryMedium,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
