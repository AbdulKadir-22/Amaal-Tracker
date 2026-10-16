import 'package:flutter/material.dart';
import '../../../domain/models/badge_category.dart';
import '../../../domain/models/share_card_data.dart';
import '../../../domain/models/share_options.dart';
import '../../models/share_card_theme.dart';
import '../achievements/hexagon_badge_widget.dart';

/// Renders the 4:5 aspect ratio shareable progress card.
/// Wraps text scaler to 1.0 to ensure exports are strictly consistent
/// across different devices and user accessibility text scales.
class ShareableCardPreview extends StatelessWidget {
  final GlobalKey boundaryKey;
  final ShareCardData cardData;
  final ShareOptions options;
  final ShareCardTheme theme;

  const ShareableCardPreview({
    super.key,
    required this.boundaryKey,
    required this.cardData,
    required this.options,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    // Lock textScaler inside card preview to 1.0 for pixel-perfect export parity
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: const TextScaler.linear(1.0),
      ),
      child: RepaintBoundary(
        key: boundaryKey,
        child: AspectRatio(
          aspectRatio: 4 / 5,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: theme.backgroundGradient,
              image: theme.backgroundImage != null
                  ? DecorationImage(
                      image: AssetImage(theme.backgroundImage!),
                      fit: BoxFit.cover,
                    )
                  : null,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A000000),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  // Decorative bottom arch/silhouette overlay
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 90,
                    child: CustomPaint(
                      painter: _CardBottomSilhouettePainter(
                        color: theme.accentColor.withValues(alpha: 0.12),
                      ),
                    ),
                  ),

                  // Main Card Content
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header: App Brand + Quote
                        _buildHeader(),
                        const Spacer(flex: 1),

                        // Stats Panel (Salah, Quran, Dhikr, Habits)
                        if (options.hasAnyIbadahSelected) ...[
                          _buildStatsPanel(),
                          const SizedBox(height: 10),
                        ],

                        // Streaks Section
                        if (options.includeStreak) ...[
                          _buildStreakRow(),
                          const SizedBox(height: 10),
                        ],

                        // Achievements Section (if selected & available)
                        if (options.includeAchievements && cardData.recentBadges.isNotEmpty) ...[
                          _buildAchievementsRow(),
                          const SizedBox(height: 10),
                        ],

                        const Spacer(flex: 2),

                        // Footer Quote & Flourish
                        _buildFooter(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // App Icon Mark
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.mosque_rounded,
              color: Color(0xFF1B4332),
              size: 24,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Amaal Tracker',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: theme.primaryTextColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'My Ibadah Journey',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: theme.secondaryTextColor,
              ),
            ),
          ],
        ),
        const Spacer(),
        // Inspirational Quote
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 140),
          child: Text(
            '"Consistent steps towards a better me and a closer connection with Allah."',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 9.5,
              fontStyle: FontStyle.italic,
              height: 1.25,
              color: theme.quoteTextColor,
            ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsPanel() {
    final activeTiles = <Widget>[];

    if (options.includeSalah) {
      activeTiles.add(
        _buildStatTile(
          icon: Icons.mosque_outlined,
          value: cardData.salahText,
          label: 'Salah',
        ),
      );
    }
    if (options.includeQuran) {
      activeTiles.add(
        _buildStatTile(
          icon: Icons.menu_book_rounded,
          value: cardData.quranPagesText,
          label: 'Quran Pages',
        ),
      );
    }
    if (options.includeDhikr) {
      activeTiles.add(
        _buildStatTile(
          icon: Icons.flare_rounded,
          value: cardData.dhikrCountText,
          label: 'Dhikr',
        ),
      );
    }
    if (options.includeHabits) {
      activeTiles.add(
        _buildStatTile(
          icon: Icons.bar_chart_rounded,
          value: cardData.habitsText,
          label: 'Habits',
        ),
      );
    }

    if (activeTiles.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: theme.panelBackgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.panelBorderColor, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: activeTiles.map((tile) => Expanded(child: tile)).toList(),
      ),
    );
  }

  Widget _buildStatTile({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 20,
          color: theme.statValueColor,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: theme.statValueColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 9.5,
            fontWeight: FontWeight.w500,
            color: theme.statLabelColor,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildStreakRow() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: theme.streakCardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.streakCardBorderColor, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Current Streak
          Expanded(
            child: Row(
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: Color(0xFFE76F51),
                  size: 24,
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${cardData.currentStreak} Days',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: theme.statValueColor,
                      ),
                    ),
                    Text(
                      'Current Streak',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 9.5,
                        color: theme.statLabelColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            height: 28,
            width: 1,
            color: theme.streakCardBorderColor,
          ),
          const SizedBox(width: 12),
          // Longest Streak
          Expanded(
            child: Row(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  color: Color(0xFFD4AF37),
                  size: 24,
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${cardData.longestStreak} Days',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: theme.statValueColor,
                      ),
                    ),
                    Text(
                      'Longest Streak',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 9.5,
                        color: theme.statLabelColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsRow() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: theme.streakCardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.streakCardBorderColor, width: 1),
      ),
      child: Row(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: cardData.recentBadges.take(3).map((badge) {
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: HexagonBadgeWidget(
                  icon: _iconForCategory(badge.definition.category),
                  isEarned: badge.isEarned,
                  size: 28,
                ),
              );
            }).toList(),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '${cardData.totalBadgesCount} Badges Earned',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: theme.statValueColor,
              ),
            ),
          ),
          const Icon(
            Icons.workspace_premium_rounded,
            size: 16,
            color: Color(0xFFD4AF37),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Golden Diamond / Star Flourish
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 24, height: 1, color: theme.accentColor.withValues(alpha: 0.5)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Icon(
                Icons.auto_awesome,
                size: 10,
                color: theme.accentColor,
              ),
            ),
            Container(width: 24, height: 1, color: theme.accentColor.withValues(alpha: 0.5)),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Small steps. A bigger journey with Allah.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: theme.footerTextColor,
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _CardBottomSilhouettePainter extends CustomPainter {
  final Color color;

  _CardBottomSilhouettePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(0, size.height * 0.45);

    // Left small dome
    path.quadraticBezierTo(
      size.width * 0.12,
      size.height * 0.15,
      size.width * 0.25,
      size.height * 0.45,
    );

    // Left minaret spire
    path.lineTo(size.width * 0.32, size.height * 0.1);
    path.lineTo(size.width * 0.35, size.height * 0.4);

    // Center grand dome
    path.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.0,
      size.width * 0.65,
      size.height * 0.4,
    );

    // Right minaret spire
    path.lineTo(size.width * 0.68, size.height * 0.1);
    path.lineTo(size.width * 0.75, size.height * 0.45);

    // Right small dome
    path.quadraticBezierTo(
      size.width * 0.88,
      size.height * 0.15,
      size.width,
      size.height * 0.45,
    );

    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CardBottomSilhouettePainter oldDelegate) =>
      oldDelegate.color != color;
}

IconData _iconForCategory(BadgeCategory category) {
  switch (category) {
    case BadgeCategory.salah:
      return Icons.mosque_rounded;
    case BadgeCategory.quran:
      return Icons.menu_book_rounded;
    case BadgeCategory.dhikr:
      return Icons.flare_rounded;
    case BadgeCategory.consistency:
      return Icons.local_fire_department_rounded;
    case BadgeCategory.special:
      return Icons.nights_stay_rounded;
    case BadgeCategory.all:
      return Icons.workspace_premium_rounded;
  }
}
