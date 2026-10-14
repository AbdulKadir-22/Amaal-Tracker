import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/reading_session_entity.dart';

/// Single item in the Reading Progress Recent Sessions timeline.
///
/// Features a vertical timeline connecting consecutive sessions,
/// session details (Surah name, page, juz, ayah range), timestamp,
/// and a chevron trailing action.
class RecentSessionTimelineItem extends StatelessWidget {
  final ReadingSessionEntity session;
  final String surahName;
  final String dateLabel;
  final String timeLabel;
  final String pageLabel;
  final String juzLabel;
  final String ayahLabel;
  final int? pageNumber;
  final int? juzNumber;
  final bool isLast;
  final VoidCallback onTap;

  const RecentSessionTimelineItem({
    super.key,
    required this.session,
    required this.surahName,
    required this.dateLabel,
    required this.timeLabel,
    required this.pageLabel,
    required this.juzLabel,
    required this.ayahLabel,
    this.pageNumber,
    this.juzNumber,
    this.isLast = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pageNum = pageNumber;
    final juzNum = juzNumber;
    final startAyah = session.startAyah;
    final endAyah = session.endAyah;

    final parts = <String>[];
    if (pageNum != null && pageNum > 0) {
      parts.add('$pageLabel $pageNum');
    }
    if (juzNum != null && juzNum > 0) {
      parts.add('$juzLabel $juzNum');
    }
    if (startAyah == endAyah) {
      parts.add('$ayahLabel $startAyah');
    } else {
      parts.add('$ayahLabel $startAyah – $endAyah');
    }

    final subtitle = parts.join(' • ');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timeline Column (Circle + Dotted Line)
            SizedBox(
              width: 36,
              child: Column(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      color: Color(0xFF16A34A),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: CustomPaint(
                        size: const Size(2, double.infinity),
                        painter: _DottedLinePainter(
                          color: const Color(0xFFCDE7D5),
                          dotRadius: 1.5,
                          spacing: 4,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            surahName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurfaceStrong,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.onSurfaceMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    // Timestamp & Chevron
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          dateLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          timeLabel,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: Color(0xFF94A3B8),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  final Color color;
  final double dotRadius;
  final double spacing;

  _DottedLinePainter({
    required this.color,
    required this.dotRadius,
    required this.spacing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final double startY = dotRadius + 2;
    final double endY = size.height - 2;
    double currentY = startY;

    final double centerX = size.width / 2;

    while (currentY < endY) {
      canvas.drawCircle(Offset(centerX, currentY), dotRadius, paint);
      currentY += (dotRadius * 2) + spacing;
    }
  }

  @override
  bool shouldRepaint(covariant _DottedLinePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.dotRadius != dotRadius ||
        oldDelegate.spacing != spacing;
  }
}
