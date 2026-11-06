import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';

class GuestNameModal extends ConsumerStatefulWidget {
  const GuestNameModal({super.key});

  static Future<void> show(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => const GuestNameModal(),
    );
  }

  @override
  ConsumerState<GuestNameModal> createState() => _GuestNameModalState();
}

class _GuestNameModalState extends ConsumerState<GuestNameModal> {
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isSubmitting = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _nameController.removeListener(_onTextChanged);
    _nameController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {
      _validationError = _validate(_nameController.text, isTyping: true);
    });
  }

  String? _validate(String value, {bool isTyping = false}) {
    final trimmed = value.trim();
    final localized = LocalizedStrings.of(ref.read(languageProvider));

    if (trimmed.isEmpty) {
      return isTyping ? null : localized.guestNameEmptyError;
    }

    final charCount = trimmed.runes.length;
    if (charCount < 2) {
      return localized.guestNameTooShortError;
    }
    if (charCount > 40) {
      return localized.guestNameTooLongError;
    }
    return null;
  }

  bool get _isValid {
    final trimmed = _nameController.text.trim();
    final count = trimmed.runes.length;
    return count >= 2 && count <= 40;
  }

  Future<void> _onContinue() async {
    if (_isSubmitting) return;

    final error = _validate(_nameController.text, isTyping: false);
    if (error != null) {
      setState(() => _validationError = error);
      return;
    }

    final trimmedName = _nameController.text.trim();
    setState(() => _isSubmitting = true);

    final success = await ref
        .read(authStateNotifierProvider.notifier)
        .startGuestSession(name: trimmedName);

    if (mounted) {
      setState(() => _isSubmitting = false);
      if (success) {
        Navigator.of(context).pop();
        context.push(
          RouteNames.chooseGenderPath,
          extra: {'isGuest': true},
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = ref.watch(languageProvider);
    final localized = LocalizedStrings.of(currentLanguage);
    final isRtl = currentLanguage.isRtl;

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: SingleChildScrollView(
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
                  width: 68,
                  height: 68,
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
                    Icons.person_pin_rounded,
                    size: 34,
                    color: AppColors.accentGold,
                  ),
                ),

                const SizedBox(height: 16),

                // Title
                Text(
                  localized.guestNameModalTitle,
                  style: AppTypography.headlineMedium.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                // Subtitle
                Text(
                  localized.guestNameModalSubtitle,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 20),

                // Text field
                AppTextField(
                  label: localized.guestNameLabel,
                  hintText: localized.guestNameHint,
                  controller: _nameController,
                  focusNode: _focusNode,
                  prefixIcon: Icons.badge_outlined,
                  textInputAction: TextInputAction.done,
                  errorText: _validationError,
                ),

                const SizedBox(height: 24),

                // Action Button: Continue
                AppButton.primary(
                  text: localized.continueButton,
                  icon: Icons.arrow_forward_rounded,
                  isLoading: _isSubmitting,
                  onPressed: _isValid && !_isSubmitting ? _onContinue : null,
                ),

                const SizedBox(height: 10),

                // Secondary Button: Cancel
                TextButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: Text(
                    localized.cancel,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
