import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DuaFormSection extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isOptional;
  final Widget child;

  const DuaFormSection({
    super.key,
    required this.icon,
    required this.label,
    this.isOptional = true,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            // Circular Badge Icon Container
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: Color(0xFFEFF7F1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: const Color(0xFF287948),
                size: 15,
              ),
            ),

            const SizedBox(width: 10),

            // Label Title
            Flexible(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF17352B),
                ),
              ),
            ),

            if (isOptional) ...[
              const SizedBox(width: 4),
              Text(
                '(Optional)',
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF8FA399),
                ),
              ),
            ],
          ],
        ),

        const SizedBox(height: 10),

        // Slotted Child Input Component
        child,
      ],
    );
  }
}
