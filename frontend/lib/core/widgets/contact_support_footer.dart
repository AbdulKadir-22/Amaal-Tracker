import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/localization/app_strings_localized.dart';
import '../../app/theme/app_colors.dart';

class ContactSupportFooter extends StatelessWidget {
  static const String _contactUrl =
      'https://amaal-tracker.neargrab.in/contact';

  final LocalizedStrings localized;

  const ContactSupportFooter({
    super.key,
    required this.localized,
  });

  Future<void> _openContactPage(BuildContext context) async {
    final uri = Uri.parse(_contactUrl);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        _showError(context);
      }
    } catch (_) {
      if (context.mounted) _showError(context);
    }
  }

  void _showError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Could not open $_contactUrl'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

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
            onPressed: () => _openContactPage(context),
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