import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

class HabitTextInputField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final int maxLength;
  final int maxLines;
  final ValueChanged<String> onChanged;
  final bool hasError;
  final Key? fieldKey;

  const HabitTextInputField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.maxLength,
    this.maxLines = 1,
    required this.onChanged,
    this.hasError = false,
    this.fieldKey,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasError ? AppColors.error : RamadanColors.border,
          width: 1,
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 6,
        vertical: maxLines > 1 ? AppSpacing.sm - 2 : AppSpacing.xs,
      ),
      child: TextField(
        key: fieldKey,
        controller: controller,
        maxLength: maxLength,
        maxLines: maxLines,
        onChanged: onChanged,
        style: GoogleFonts.inter(fontSize: 14, color: AppColors.onSurface),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: RamadanColors.textMuted, fontSize: 13.5),
          border: InputBorder.none,
          counterText: '',
        ),
      ),
    );
  }
}
