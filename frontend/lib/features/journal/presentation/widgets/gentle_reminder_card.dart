import 'package:flutter/material.dart';
import '../../../../core/widgets/auth_info_card.dart';

class GentleReminderCard extends StatelessWidget {
  const GentleReminderCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthInfoCard(
      text: 'This is your personal space. Be honest with yourself, reflect on your journey and let it bring you closer to Allah.',
    );
  }
}
