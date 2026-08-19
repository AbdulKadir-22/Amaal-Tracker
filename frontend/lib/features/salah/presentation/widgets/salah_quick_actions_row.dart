import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// Container with 4 quick action tiles (Qadha Prayers, Make Du'a, Read Qur'an, Add Note).
class SalahQuickActionsRow extends StatelessWidget {
  final VoidCallback onQadhaTap;
  final VoidCallback onDuaTap;
  final VoidCallback onQuranTap;
  final VoidCallback onNoteTap;

  const SalahQuickActionsRow({
    super.key,
    required this.onQadhaTap,
    required this.onDuaTap,
    required this.onQuranTap,
    required this.onNoteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8F6),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: const Color(0x0F02291B),
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              // 1. Qadha Prayers
              Expanded(
                child: _QuickActionItem(
                  icon: Icons.assignment_outlined,
                  iconColor: const Color(0xFF16A34A),
                  bgColor: const Color(0xFFECFDF5),
                  line1: 'Qadha',
                  line2: 'Prayers',
                  onTap: onQadhaTap,
                ),
              ),
              const SizedBox(width: 8),

              // 2. Make Du'a
              Expanded(
                child: _QuickActionItem(
                  icon: Icons.auto_awesome_rounded,
                  iconColor: const Color(0xFFEA580C),
                  bgColor: const Color(0xFFFFF7ED),
                  line1: 'Make',
                  line2: "Du'a",
                  onTap: onDuaTap,
                ),
              ),
              const SizedBox(width: 8),

              // 3. Read Qur'an
              Expanded(
                child: _QuickActionItem(
                  icon: Icons.menu_book_rounded,
                  iconColor: const Color(0xFF059669),
                  bgColor: const Color(0xFFECFDF5),
                  line1: 'Read',
                  line2: "Qur'an",
                  onTap: onQuranTap,
                ),
              ),
              const SizedBox(width: 8),

              // 4. Add Note
              Expanded(
                child: _QuickActionItem(
                  icon: Icons.edit_note_rounded,
                  iconColor: const Color(0xFF9333EA),
                  bgColor: const Color(0xFFF3E8FF),
                  line1: 'Add',
                  line2: 'Note',
                  onTap: onNoteTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String line1;
  final String line2;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.line1,
    required this.line2,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0x0F000000),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
              const SizedBox(height: 6),
              Text(
                line1,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                  height: 1.1,
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                line2,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                  height: 1.1,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
