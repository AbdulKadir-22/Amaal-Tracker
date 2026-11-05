import 'package:flutter/material.dart';
import 'package:amaal_tracker/app/theme/app_colors.dart';

class NaflRakatStepper extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  const NaflRakatStepper({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    this.step = 2,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool canDecrease = min != max && value - step >= min;
    final bool canIncrease = min != max && value + step <= max;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Decrease button
        InkWell(
          onTap: canDecrease ? () => onChanged(value - step) : null,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: canDecrease ? const Color(0xFFF1F5F9) : const Color(0xFFF8FAFC),
              border: Border.all(
                color: canDecrease ? const Color(0xFFCBD5E1) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Icon(
              Icons.remove_rounded,
              size: 20,
              color: canDecrease ? AppColors.onSurface : const Color(0xFF94A3B8),
            ),
          ),
        ),

        // Value text
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Text(
            '$value',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurfaceStrong,
            ),
          ),
        ),

        // Increase button
        InkWell(
          onTap: canIncrease ? () => onChanged(value + step) : null,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: canIncrease ? const Color(0xFF1E5E3D) : const Color(0xFF94A3B8),
            ),
            child: const Icon(
              Icons.add_rounded,
              size: 20,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
