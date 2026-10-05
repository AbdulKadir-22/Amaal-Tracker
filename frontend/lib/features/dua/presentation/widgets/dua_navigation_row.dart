import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';

class DuaNavigationRow extends StatelessWidget {
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onListTap;
  final bool hasPrevious;
  final bool hasNext;

  const DuaNavigationRow({
    super.key,
    this.onPrevious,
    this.onNext,
    this.onListTap,
    this.hasPrevious = true,
    this.hasNext = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // ── Previous Button ──
        Expanded(
          child: Opacity(
            opacity: hasPrevious ? 1.0 : 0.4,
            child: InkWell(
              onTap: hasPrevious ? onPrevious : null,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: RamadanColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.chevron_left_rounded,
                      color: AppColors.onSurface,
                      size: 20,
                    ),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        'Previous',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        const SizedBox(width: 10),

        // ── List Icon Center Button ──
        InkWell(
          onTap: onListTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: RamadanColors.border),
            ),
            child: const Icon(
              Icons.format_list_bulleted_rounded,
              color: AppColors.onSurface,
              size: 20,
            ),
          ),
        ),

        const SizedBox(width: 10),

        // ── Next Button ──
        Expanded(
          child: Opacity(
            opacity: hasNext ? 1.0 : 0.4,
            child: InkWell(
              onTap: hasNext ? onNext : null,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: RamadanColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        'Next',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.onSurface,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
