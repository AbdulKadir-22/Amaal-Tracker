import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/models/quran_completion_result.dart';

class SurahProgressCarousel extends StatefulWidget {
  final List<SurahProgressItem> items;
  final void Function(SurahProgressItem item)? onSurahTap;

  const SurahProgressCarousel({
    super.key,
    required this.items,
    this.onSurahTap,
  });

  @override
  State<SurahProgressCarousel> createState() => _SurahProgressCarouselState();
}

class _SurahProgressCarouselState extends State<SurahProgressCarousel> {
  final ScrollController _scrollController = ScrollController();
  int _activeDot = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    const itemWidth = 160.0;
    final index = (_scrollController.offset / itemWidth).round();
    final clamped = index.clamp(0, 5);
    if (clamped != _activeDot) {
      setState(() => _activeDot = clamped);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        SizedBox(
          height: 104,
          child: ListView.separated(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: widget.items.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = widget.items[index];
              final percent = (item.percentage * 100).round();

              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => widget.onSurahTap?.call(item),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 156,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFF1F5F9),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.surahNameEnglish,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.inter(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onSurfaceStrong,
                                ),
                              ),
                            ),
                            Text(
                              '$percent%',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF16A34A),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Juz ${item.juz}',
                          style: GoogleFonts.inter(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                        // Progress Bar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: item.percentage,
                            minHeight: 4,
                            backgroundColor: const Color(0xFFF1F5F9),
                            color: const Color(0xFF16A34A),
                          ),
                        ),
                        Text(
                          'Page ${item.startPage} – Page ${item.endPage > item.startPage ? item.endPage : item.startPage}',
                          style: GoogleFonts.inter(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // Dots Indicator
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(6, (i) {
            final isActive = i == _activeDot;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              width: isActive ? 6 : 4,
              height: isActive ? 6 : 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive ? const Color(0xFF16A34A) : const Color(0xFFCBD5E1),
              ),
            );
          }),
        ),
      ],
    );
  }
}
