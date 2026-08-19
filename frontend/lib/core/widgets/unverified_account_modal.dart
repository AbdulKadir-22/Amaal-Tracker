import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/di/providers.dart';
import '../../app/router/route_names.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

class UnverifiedAccountModal extends ConsumerStatefulWidget {
  final String email;

  const UnverifiedAccountModal({
    super.key,
    required this.email,
  });

  static Future<void> show(BuildContext context, String email) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => UnverifiedAccountModal(email: email),
    );
  }

  @override
  ConsumerState<UnverifiedAccountModal> createState() =>
      _UnverifiedAccountModalState();
}

class _UnverifiedAccountModalState
    extends ConsumerState<UnverifiedAccountModal> {
  bool _isLoading = false;

  void _onVerifyNow() async {
    setState(() => _isLoading = true);

    // Send fresh OTP verification code
    await ref
        .read(authStateNotifierProvider.notifier)
        .resendVerificationCode(email: widget.email);

    if (mounted) {
      Navigator.of(context).pop();
      context.push(RouteNames.verifyEmailPath, extra: widget.email);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xEE02291B),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0x66E5C158), width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x88000000),
              blurRadius: 28,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon Emblem
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0x33E5C158),
                border: Border.all(color: AppColors.accentGold, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x44E5C158),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: const Icon(
                Icons.mark_email_unread_rounded,
                size: 36,
                color: AppColors.accentGold,
              ),
            ),

            const SizedBox(height: 18),

            // Header Title
            Text(
              "Account Not Verified",
              style: AppTypography.headlineMedium.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 10),

            // Body text
            Text(
              "An account for ${widget.email} exists but has not been verified yet. Would you like us to send a verification code to complete your verification?",
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textMuted,
                fontSize: 13.5,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            // Action Button: Verify Now
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _onVerifyNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryMedium,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Color(0x4426B079)),
                  ),
                  elevation: 4,
                ),
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.verified_user_rounded, size: 20),
                label: Text(
                  _isLoading ? "Sending Code..." : "Verify Account Now",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Secondary Button: Cancel
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                "Cancel",
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
