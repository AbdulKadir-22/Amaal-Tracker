import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HabitFormSection extends StatelessWidget {
  final String label;
  final String? counterText;
  final String? errorText;
  final Widget child;

  const HabitFormSection({
    super.key,
    required this.label,
    this.counterText,
    this.errorText,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1B382B),
              ),
            ),
            if (counterText != null)
              Text(
                counterText!,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF8FA399),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        child,
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Text(
            errorText!,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFFD9534F),
            ),
          ),
        ],
      ],
    );
  }
}
