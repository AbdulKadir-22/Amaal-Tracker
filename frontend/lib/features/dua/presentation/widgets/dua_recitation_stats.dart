import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DuaRecitationStats extends StatelessWidget {
  final int streakDays;
  final DateTime? lastRecitedAt;
  final VoidCallback? onShare;

  const DuaRecitationStats({
    super.key,
    required this.streakDays,
    this.lastRecitedAt,
    this.onShare,
  });

  String _formatLastRecited(DateTime? dt) {
    if (dt == null) return 'Not recited yet';
    final local = dt.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final recitedDate = DateTime(local.year, local.month, local.day);

    final hour = local.hour > 12 ? local.hour - 12 : (local.hour == 0 ? 12 : local.hour);
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    final timeStr = '$hour:$minute $period';

    if (recitedDate == today) {
      return 'Today, $timeStr';
    } else if (recitedDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday, $timeStr';
    } else {
      return '${local.day}/${local.month}/${local.year}, $timeStr';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F7F4),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE4EDE6)),
      ),
      child: Row(
        children: [
          // Section 1: Streak
          Expanded(
            child: Row(
              children: [
                const Text('🔥', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Streak',
                        style: GoogleFonts.inter(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6B7C73),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$streakDays Days',
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF17352B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Container(width: 1, height: 32, color: const Color(0xFFDCE6DF)),

          // Section 2: You Recited This
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                children: [
                  const Icon(
                    Icons.volunteer_activism_outlined,
                    color: Color(0xFF236544),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'You recited this',
                          style: GoogleFonts.inter(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF6B7C73),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatLastRecited(lastRecitedAt),
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF17352B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Container(width: 1, height: 32, color: const Color(0xFFDCE6DF)),

          // Section 3: Share
          InkWell(
            onTap: onShare,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Share',
                    style: GoogleFonts.inter(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF6B7C73),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Dua',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF236544),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
