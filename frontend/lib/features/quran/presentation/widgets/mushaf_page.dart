import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/ayah_entity.dart';
import '../../domain/entities/surah_entity.dart';
import '../utils/quran_formatters.dart';
import 'ayah_end_marker.dart';
import 'mushaf_border_painter.dart';

class MushafPage extends StatefulWidget {
  final int pageNumber;
  final List<AyahEntity> ayahs;
  final SurahEntity? currentSurah;
  final double fontSize;
  final int? highlightedAyahNumber;
  final ValueChanged<AyahEntity> onAyahTap;
  final VoidCallback onTapBackground;
  final VoidCallback? onRetry;

  const MushafPage({
    super.key,
    required this.pageNumber,
    required this.ayahs,
    this.currentSurah,
    this.fontSize = 22.0,
    this.highlightedAyahNumber,
    required this.onAyahTap,
    required this.onTapBackground,
    this.onRetry,
  });

  @override
  State<MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends State<MushafPage> {
  final Map<int, TapGestureRecognizer> _recognizers = {};

  @override
  void dispose() {
    for (final recognizer in _recognizers.values) {
      recognizer.dispose();
    }
    _recognizers.clear();
    super.dispose();
  }

  TapGestureRecognizer _getRecognizer(AyahEntity ayah) {
    if (!_recognizers.containsKey(ayah.id)) {
      final recognizer = TapGestureRecognizer()
        ..onTap = () {
          widget.onAyahTap(ayah);
        };
      _recognizers[ayah.id] = recognizer;
    }
    return _recognizers[ayah.id]!;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.ayahs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 40, color: AppColors.onSurfaceMuted),
            const SizedBox(height: 12),
            Text('Page ${widget.pageNumber} could not be loaded'),
            const SizedBox(height: 12),
            if (widget.onRetry != null)
              ElevatedButton(
                onPressed: widget.onRetry,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryMedium),
                child: const Text('Retry', style: TextStyle(color: Colors.white)),
              ),
          ],
        ),
      );
    }

    final firstAyah = widget.ayahs.first;
    final juzNumber = firstAyah.juz;
    final surahName = widget.currentSurah?.nameTransliteration ?? 'Surah ${firstAyah.surahId}';
    final arabicSurahName = widget.currentSurah?.nameArabic ?? '';

    // Check if any surah begins on this page (ayahNumber == 1)
    final startingAyahs = widget.ayahs.where((a) => a.ayahNumber == 1).toList();

    return GestureDetector(
      onTap: widget.onTapBackground,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
        decoration: BoxDecoration(
          color: const Color(0xFFFDFBF7), // Warm authentic page background
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: CustomPaint(
          painter: const MushafBorderPainter(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Strip (Juz, Page number, Surah)
                _buildHeaderStrip(juzNumber, widget.pageNumber, surahName, arabicSurahName),
                const SizedBox(height: 8),

                // Surah / Bismillah banners if surah begins on this page
                if (startingAyahs.isNotEmpty)
                  ...startingAyahs.map((startAyah) => _buildSurahBanner(startAyah)),

                // Main justified continuous RTL text body
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text.rich(
                        TextSpan(
                          children: _buildAyahSpans(),
                        ),
                        textAlign: TextAlign.justify,
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderStrip(int juz, int page, String surahEn, String surahAr) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F4EB),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFD6CEB8), width: 0.8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Juz
          Text(
            'Juz $juz',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4A5543),
            ),
          ),
          // Page
          Text(
            'Page $page',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF333333),
            ),
          ),
          // Surah
          Text(
            surahAr.isNotEmpty ? surahAr : surahEn,
            style: const TextStyle(
              fontFamily: 'AmiriQuran',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF4A5543),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSurahBanner(AyahEntity startAyah) {
    final surah = widget.currentSurah;
    final isAlFatihah = startAyah.surahId == 1;
    final isAtTawbah = startAyah.surahId == 9;

    return Column(
      children: [
        // Surah Header Banner
        Container(
          margin: const EdgeInsets.symmetric(vertical: 4.0),
          padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 12.0),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF6EC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFC7B376), width: 1.2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${surah?.ayahCount ?? ""} Ayahs',
                style: const TextStyle(fontSize: 11, color: Color(0xFF5A6650), fontWeight: FontWeight.w600),
              ),
              Text(
                surah?.nameArabic ?? 'سورة ${startAyah.surahId}',
                style: const TextStyle(
                  fontFamily: 'AmiriQuran',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3524),
                ),
              ),
              Text(
                surah?.revelationType ?? '',
                style: const TextStyle(fontSize: 11, color: Color(0xFF5A6650), fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),

        // Bismillah Banner (except Surah 1 & Surah 9)
        if (!isAlFatihah && !isAtTawbah)
          Container(
            margin: const EdgeInsets.only(bottom: 6.0),
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            alignment: Alignment.center,
            child: const Text(
              'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
              style: TextStyle(
                fontFamily: 'AmiriQuran',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3524),
              ),
            ),
          ),
      ],
    );
  }

  List<InlineSpan> _buildAyahSpans() {
    final spans = <InlineSpan>[];

    for (final ayah in widget.ayahs) {
      final isHighlighted = widget.highlightedAyahNumber == ayah.ayahNumber;
      final recognizer = _getRecognizer(ayah);

      final arabicText = QuranFormatters.formatAyahArabic(
        ayah.textArabic,
        surahId: ayah.surahId,
        ayahNumber: ayah.ayahNumber,
      );

      // Ayah Arabic text span
      spans.add(
        TextSpan(
          text: '$arabicText ',
          recognizer: recognizer,
          style: TextStyle(
            fontFamily: 'AmiriQuran',
            fontSize: widget.fontSize,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
            backgroundColor: isHighlighted ? const Color(0xFFD6DBA5) : Colors.transparent,
            height: 2.1,
            letterSpacing: -0.2,
          ),
        ),
      );

      // Ayah End marker (ornament circle with ayah number)
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: GestureDetector(
            onTap: () => widget.onAyahTap(ayah),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.0),
              child: AyahEndMarker(
                ayahNumber: ayah.ayahNumber,
                size: widget.fontSize * 1.15,
                borderColor: const Color(0xFF6B7256),
                textColor: const Color(0xFF2E3A2F),
              ),
            ),
          ),
        ),
      );

      // Small trailing spacer between ayahs
      spans.add(const TextSpan(text: ' '));
    }

    return spans;
  }
}
