import 'package:flutter/material.dart';

/// Motivational card displayed at the bottom of the Reading Progress screen.
///
/// Features a trophy icon, encouraging message, and Quran motif matching Image B.
class ProgressMotivationalCard extends StatelessWidget {
  final String title;
  final String message;

  const ProgressMotivationalCard({
    super.key,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFDCFCE7),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          // Left Badge
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFFDCFCE7),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.emoji_events_outlined,
                color: Color(0xFF16A34A),
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Message
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF15803D),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF475569),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Right decorative book motif
          const Icon(
            Icons.menu_book_rounded,
            color: Color(0xFF22C55E),
            size: 38,
          ),
        ],
      ),
    );
  }
}
