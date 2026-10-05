import 'package:flutter/material.dart';

/// Purple notification banner explaining Period Mode exemptions with a dismiss button.
class PeriodModeBanner extends StatelessWidget {
  final VoidCallback onDismiss;

  const PeriodModeBanner({
    super.key,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF4FF),
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(
          color: const Color(0xFFF5D0FE),
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFF472B6),
            ),
            child: const Icon(
              Icons.female_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Days marked in purple are exempted due to Menstrual Period Mode. Salah is disabled during this time.',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF701A75),
                height: 1.3,
              ),
            ),
          ),
          GestureDetector(
            onTap: onDismiss,
            child: const Padding(
              padding: EdgeInsets.all(4.0),
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: Color(0xFF701A75),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
