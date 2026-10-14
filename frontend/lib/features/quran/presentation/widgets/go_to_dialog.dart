import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/surah_entity.dart';

class GoToDialog extends StatefulWidget {
  final List<SurahEntity> surahs;
  final int currentSurahId;
  final int currentPage;
  final int currentJuz;
  final void Function(int surahId, int ayahNumber) onJumpToAyah;
  final void Function(int page) onJumpToPage;
  final void Function(int juz) onJumpToJuz;

  const GoToDialog({
    super.key,
    required this.surahs,
    required this.currentSurahId,
    required this.currentPage,
    required this.currentJuz,
    required this.onJumpToAyah,
    required this.onJumpToPage,
    required this.onJumpToJuz,
  });

  static Future<void> show(
    BuildContext context, {
    required List<SurahEntity> surahs,
    required int currentSurahId,
    required int currentPage,
    required int currentJuz,
    required void Function(int surahId, int ayahNumber) onJumpToAyah,
    required void Function(int page) onJumpToPage,
    required void Function(int juz) onJumpToJuz,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => GoToDialog(
        surahs: surahs,
        currentSurahId: currentSurahId,
        currentPage: currentPage,
        currentJuz: currentJuz,
        onJumpToAyah: onJumpToAyah,
        onJumpToPage: onJumpToPage,
        onJumpToJuz: onJumpToJuz,
      ),
    );
  }

  @override
  State<GoToDialog> createState() => _GoToDialogState();
}

class _GoToDialogState extends State<GoToDialog> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late int _selectedSurahId;
  final TextEditingController _ayahController = TextEditingController();
  final TextEditingController _pageController = TextEditingController();
  final TextEditingController _juzController = TextEditingController();

  String? _ayahError;
  String? _pageError;
  String? _juzError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _selectedSurahId = widget.currentSurahId;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _ayahController.dispose();
    _pageController.dispose();
    _juzController.dispose();
    super.dispose();
  }

  SurahEntity? get _selectedSurah {
    try {
      return widget.surahs.firstWhere((s) => s.id == _selectedSurahId);
    } catch (_) {
      return widget.surahs.isNotEmpty ? widget.surahs.first : null;
    }
  }

  void _submitAyah() {
    final ayah = int.tryParse(_ayahController.text.trim());
    final maxAyahs = _selectedSurah?.ayahCount ?? 286;
    if (ayah == null || ayah < 1 || ayah > maxAyahs) {
      setState(() => _ayahError = 'Enter 1 to $maxAyahs');
      return;
    }
    Navigator.pop(context);
    widget.onJumpToAyah(_selectedSurahId, ayah);
  }

  void _submitPage() {
    final page = int.tryParse(_pageController.text.trim());
    if (page == null || page < 1 || page > 604) {
      setState(() => _pageError = 'Enter 1 to 604');
      return;
    }
    Navigator.pop(context);
    widget.onJumpToPage(page);
  }

  void _submitJuz() {
    final juz = int.tryParse(_juzController.text.trim());
    if (juz == null || juz < 1 || juz > 30) {
      setState(() => _juzError = 'Enter 1 to 30');
      return;
    }
    Navigator.pop(context);
    widget.onJumpToJuz(juz);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        top: 14,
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
          const SizedBox(height: 14),
          const Text(
            'Go to',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurfaceStrong,
            ),
          ),
          const SizedBox(height: 14),
          TabBar(
            controller: _tabController,
            labelColor: AppColors.primaryMedium,
            unselectedLabelColor: AppColors.onSurfaceMuted,
            indicatorColor: AppColors.primaryMedium,
            indicatorWeight: 2.5,
            tabs: const [
              Tab(text: 'Ayah'),
              Tab(text: 'Page'),
              Tab(text: 'Juz'),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: TabBarView(
              controller: _tabController,
              children: [
                // Ayah jump
                _buildAyahTab(),
                // Page jump
                _buildPageTab(),
                // Juz jump
                _buildJuzTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAyahTab() {
    final maxAyahs = _selectedSurah?.ayahCount ?? 286;
    return Column(
      children: [
        if (widget.surahs.isNotEmpty)
          DropdownButtonFormField<int>(
            initialValue: _selectedSurahId,
            isExpanded: true,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: widget.surahs.map((s) {
              return DropdownMenuItem<int>(
                value: s.id,
                child: Text('${s.id}. ${s.nameTransliteration} (${s.ayahCount})'),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedSurahId = val);
            },
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _ayahController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Ayah (1 - $maxAyahs)',
                  errorText: _ayahError,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onSubmitted: (_) => _submitAyah(),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: _submitAyah,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryMedium,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Go', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPageTab() {
    return Column(
      children: [
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _pageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Page (1 - 604)',
                  errorText: _pageError,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onSubmitted: (_) => _submitPage(),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: _submitPage,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryMedium,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Go', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildJuzTab() {
    return Column(
      children: [
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _juzController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Juz (1 - 30)',
                  errorText: _juzError,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onSubmitted: (_) => _submitJuz(),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: _submitJuz,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryMedium,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Go', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ],
    );
  }
}
