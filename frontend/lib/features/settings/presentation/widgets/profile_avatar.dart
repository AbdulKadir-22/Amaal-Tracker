import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/assets/image_assets.dart';
import '../../../../constants/enums/gender.dart';

class ProfileAvatar extends StatelessWidget {
  final double radius;
  final Gender? gender;
  final VoidCallback? onEditTap;
  final bool showEditBadge;

  const ProfileAvatar({
    super.key,
    this.radius = 54,
    this.gender,
    this.onEditTap,
    this.showEditBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFemale = gender == Gender.female;
    final String imagePath = isFemale ? ImageAssets.female : ImageAssets.male;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // Outer glow/border ring
        Container(
          width: radius * 2,
          height: radius * 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFemale ? const Color(0xFFF6E7D2) : const Color(0xFFE2ECE7),
            border: Border.all(
              color: Colors.white,
              width: 3.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipOval(
            child: Padding(
              padding: EdgeInsets.all(radius * 0.01),
              child: Image.asset(
                imagePath,
                width: radius * 2,
                height: radius * 2,
                cacheWidth: (radius * 4).round(),
                cacheHeight: (radius * 4).round(),
                gaplessPlayback: true,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Icon(
                  isFemale ? Icons.female_rounded : Icons.person_rounded,
                  size: radius * 1.2,
                  color: isFemale ? const Color(0xFFB5704D) : AppColors.emeraldDeep,
                ),
              ),
            ),
          ),
        ),

        // Optional Edit Floating Badge
        if (showEditBadge && onEditTap != null)
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: onEditTap,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFE8F5E9),
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.edit_outlined,
                  size: 16,
                  color: AppColors.emeraldDeep,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
