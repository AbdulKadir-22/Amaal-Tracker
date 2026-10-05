import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';

class DuaDetailActions extends StatelessWidget {
  final VoidCallback? onInfo;
  final int recitationCount;
  final VoidCallback? onIncrementCounter;
  final bool isFavorited;
  final VoidCallback? onToggleFavorite;
  final VoidCallback? onShare;

  const DuaDetailActions({
    super.key,
    this.onInfo,
    required this.recitationCount,
    this.onIncrementCounter,
    this.isFavorited = false,
    this.onToggleFavorite,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Info Button
          InkWell(
            onTap: onInfo,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.info_outline_rounded,
                color: Color(0xFF6B7C73),
                size: 24,
              ),
            ),
          ),

          // Center Large Recitation Counter Button
          GestureDetector(
            onTap: onIncrementCounter,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: RamadanColors.primaryDark,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: RamadanColors.primaryDark.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '$recitationCount',
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),

          // Favorite Heart Button
          InkWell(
            onTap: onToggleFavorite,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: Icon(
                isFavorited ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFavorited ? Colors.redAccent : const Color(0xFF6B7C73),
                size: 24,
              ),
            ),
          ),

          // Share Circle Button
          InkWell(
            onTap: onShare,
            borderRadius: BorderRadius.circular(28),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF236544),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF236544).withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.share_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
