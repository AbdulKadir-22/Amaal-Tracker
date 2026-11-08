import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/widgets/module_background.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../home/presentation/providers/home_state_provider.dart';
import '../../../home/presentation/widgets/home_background.dart';
import '../providers/profile_state_provider.dart';
import '../widgets/profile_avatar.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _dobController;

  Gender? _selectedGender;
  String? _selectedCountry;
  bool _isLoading = false;

  final List<String> _countries = [
    'India',
    'Saudi Arabia',
    'United Arab Emirates',
    'Pakistan',
    'Indonesia',
    'Malaysia',
    'United Kingdom',
    'United States',
    'Canada',
    'Turkey',
    'Egypt',
  ];

  DateTime? _selectedDob;

  @override
  void initState() {
    super.initState();
    final profileState = ref.read(profileStateNotifierProvider);
    final authState = ref.read(authStateNotifierProvider);

    String initialName = '';
    String initialEmail = '';
    String initialDob = '';

    if (profileState is ProfileLoaded) {
      initialName = profileState.profile.name;
      initialEmail = profileState.profile.email;
      _selectedGender = profileState.profile.gender;
      _selectedCountry = profileState.profile.country;
      _selectedDob = profileState.profile.dateOfBirth;
      if (_selectedDob != null) {
        final months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        initialDob =
            '${_selectedDob!.day} ${months[_selectedDob!.month - 1]} ${_selectedDob!.year}';
      }
    } else if (authState is AuthAuthenticated) {
      initialName = authState.user.name;
      initialEmail = authState.user.email;
      _selectedGender = authState.user.gender;
      _selectedCountry = authState.user.country;
      _selectedDob = authState.user.dateOfBirth;
      if (_selectedDob != null) {
        final months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        initialDob =
            '${_selectedDob!.day} ${months[_selectedDob!.month - 1]} ${_selectedDob!.year}';
      }
    } else if (authState is AuthGuest) {
      initialName = authState.name;
      _selectedGender = authState.gender;
      initialEmail = '';
    }

    _nameController = TextEditingController(text: initialName);
    _emailController = TextEditingController(text: initialEmail);
    _dobController = TextEditingController(text: initialDob);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _pickDateOfBirth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1930),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.emeraldDeep,
              onPrimary: Colors.white,
              onSurface: AppColors.onSurfaceStrong,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      setState(() {
        _selectedDob = picked;
        _dobController.text =
            '${picked.day} ${months[picked.month - 1]} ${picked.year}';
      });
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final success = await ref
        .read(profileStateNotifierProvider.notifier)
        .updateProfile(
          name: _nameController.text.trim(),
          gender: _selectedGender,
          dateOfBirth: _selectedDob,
          country: _selectedCountry,
        );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
          backgroundColor: AppColors.emeraldDeep,
        ),
      );
      context.pop();
    } else {
      final profileState = ref.read(profileStateNotifierProvider);
      final errorMsg = profileState is ProfileError
          ? profileState.message
          : 'Failed to update profile. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 2.0),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.onSurfaceStrong,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
    );
  }

  Widget _buildIconPrefix(IconData icon) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 10, 12, 10),
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.emeraldDeep.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        icon,
        size: 18,
        color: AppColors.emeraldDeep,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required IconData icon,
    String? hintText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      hintText: hintText,
      hintStyle: const TextStyle(
        color: AppColors.onSurfaceMuted,
        fontSize: 14,
      ),
      prefixIcon: _buildIconPrefix(icon),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.surfaceBorder, width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.surfaceBorder, width: 1.2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.surfaceBorder, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.emeraldDeep, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeStateProvider);
    final authState = ref.watch(authStateNotifierProvider);
    final currentLanguage = ref.watch(languageProvider);
    final localized = LocalizedStrings.of(currentLanguage);
    final isGuest = authState is AuthGuest;

    HomeBackgroundMode bgMode = HomeBackgroundMode.defaultMode;
    if (homeState.isRamadanMode) {
      bgMode = HomeBackgroundMode.ramadan;
    } else if (homeState.gender == Gender.female &&
        homeState.isMenstrualModeActive) {
      bgMode = HomeBackgroundMode.menstrual;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ModuleBackground(
        mode: bgMode,
        headerContent: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => context.pop(),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                      width: 1.2,
                    ),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Edit Profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      fontFamily: 'serif',
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Update your information',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        bodyContent: Container(
          decoration: const BoxDecoration(
            color: Color(0xFFFBFDFB),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Avatar ──
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 20),
                      child: ProfileAvatar(
                        radius: 54,
                        gender: _selectedGender,
                        showEditBadge: false,
                      ),
                    ),
                  ),

                  // ── Name Field ──
                  _buildFieldLabel('Name'),
                  TextFormField(
                    controller: _nameController,
                    style: const TextStyle(
                      color: AppColors.onSurfaceStrong,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: _inputDecoration(
                      icon: Icons.person_outline_rounded,
                      hintText: 'Enter your name',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  // ── Email Address (Read-only / Guest mode) ──
                  if (isGuest) ...[
                    _buildFieldLabel('Account Status'),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.surfaceBorder, width: 1.2),
                      ),
                      child: Row(
                        children: [
                          _buildIconPrefix(Icons.person_outline_rounded),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localized.guestModeBadge,
                                  style: const TextStyle(
                                    color: AppColors.onSurfaceStrong,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  localized.guestNoEmail,
                                  style: const TextStyle(
                                    color: AppColors.onSurfaceMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    _buildFieldLabel('Email Address'),
                    TextFormField(
                      controller: _emailController,
                      enabled: false,
                      style: const TextStyle(
                        color: AppColors.onSurfaceStrong,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: _inputDecoration(
                        icon: Icons.mail_outline_rounded,
                        hintText: 'Not set',
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),

                  // ── Date of Birth ──
                  _buildFieldLabel('Date of Birth'),
                  GestureDetector(
                    onTap: _pickDateOfBirth,
                    child: AbsorbPointer(
                      child: TextFormField(
                        controller: _dobController,
                        style: const TextStyle(
                          color: AppColors.onSurfaceStrong,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: _inputDecoration(
                          icon: Icons.calendar_today_outlined,
                          hintText: 'Select date of birth',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // ── Gender ──
                  _buildFieldLabel('Gender'),
                  Row(
                    children: [
                      _buildGenderPill(
                        label: 'Male',
                        icon: Icons.male_rounded,
                        isSelected: _selectedGender == Gender.male,
                        onTap: () => setState(() => _selectedGender = Gender.male),
                      ),
                      const SizedBox(width: 8),
                      _buildGenderPill(
                        label: 'Female',
                        icon: Icons.female_rounded,
                        isSelected: _selectedGender == Gender.female,
                        onTap: () => setState(() => _selectedGender = Gender.female),
                      ),
                      const SizedBox(width: 8),
                      _buildGenderPill(
                        label: 'Prefer not to say',
                        icon: Icons.person_outline_rounded,
                        isSelected: _selectedGender == null,
                        onTap: () => setState(() => _selectedGender = null),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // ── Country Dropdown ──
                  _buildFieldLabel('Country'),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.surfaceBorder,
                        width: 1.2,
                      ),
                    ),
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedCountry,
                      hint: const Text(
                        'Select country',
                        style: TextStyle(
                          color: AppColors.onSurfaceMuted,
                          fontSize: 14,
                        ),
                      ),
                      style: const TextStyle(
                        color: AppColors.onSurfaceStrong,
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5,
                      ),
                      decoration: InputDecoration(
                        prefixIcon: _buildIconPrefix(Icons.location_on_outlined),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      icon: const Padding(
                        padding: EdgeInsets.only(right: 14),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                      items: _countries.map((c) {
                        return DropdownMenuItem<String>(
                          value: c,
                          child: Text(
                            c,
                            style: const TextStyle(
                              color: AppColors.onSurfaceStrong,
                              fontWeight: FontWeight.w600,
                              fontSize: 14.5,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() => _selectedCountry = val);
                      },
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── Save Changes CTA Button ──
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF043826),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                        elevation: 2,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Save Changes',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGenderPill({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.emeraldDeep.withValues(alpha: 0.08)
                : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected ? AppColors.emeraldDeep : AppColors.surfaceBorder,
              width: isSelected ? 1.6 : 1.2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSelected ? AppColors.emeraldDeep : AppColors.onSurfaceMuted,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.emeraldDeep
                        : AppColors.onSurfaceMuted,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
