import 'package:flutter/material.dart';
import '../../app/localization/app_strings_localized.dart';
import '../../app/theme/app_colors.dart';

class ContactSupportFooter extends StatelessWidget {
  final LocalizedStrings localized;
  final String supportEmail;

  const ContactSupportFooter({
    super.key,
    required this.localized,
    this.supportEmail = 'support@amaaltracker.app',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${localized.needHelp} ',
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 13.5,
            ),
          ),
          TextButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${localized.contactSupport}: $supportEmail'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(
              Icons.headset_mic_outlined,
              size: 16,
              color: AppColors.accentGold,
            ),
            label: Text(
              localized.contactSupport,
              style: const TextStyle(
                color: AppColors.accentGold,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}
