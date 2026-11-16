import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/di/providers.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../constants/app_constants.dart';
import '../providers/auth_state_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnimation;
  late Animation<double> _fadeAnimation;
  bool? _hasExistingSession;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _progressAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
      ),
    );

    _initSessionCheck();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateBasedOnSession();
      }
    });

    _controller.forward();
  }

  void _initSessionCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final hasSession =
          await ref.read(authStateNotifierProvider.notifier).checkExistingSession();
      if (mounted) {
        setState(() {
          _hasExistingSession = hasSession;
        });
        if (_controller.isCompleted) {
          _navigateBasedOnSession();
        }
      }
    });
  }

  void _navigateBasedOnSession() {
    if (!mounted) return;
    try {
      final prefService = ref.read(preferenceServiceProvider);
      final hasCompletedOnboarding =
          prefService.getPermissionOnboardingCompleted();

      if (_hasExistingSession == true) {
        final authState = ref.read(authStateNotifierProvider);
        if (authState is AuthAuthenticated) {
          final gender = authState.user.gender;
          final hasSelectedGender = prefService.getHasExplicitlySelectedGender();
          if (gender == null || !hasSelectedGender) {
            context.go(RouteNames.chooseGenderPath);
            return;
          }
        } else if (authState is AuthGuest) {
          if (!authState.isComplete || authState.gender == null) {
            context.go(
              RouteNames.chooseGenderPath,
              extra: {'isGuest': true},
            );
            return;
          }
        }

        if (!hasCompletedOnboarding) {
          context.go(RouteNames.permissionOnboardingPath);
          return;
        }

        context.go(RouteNames.homePath);
      } else {
        context.go(RouteNames.welcomePath);
      }
    } catch (e) {
      debugPrint('Navigation error in SplashScreen: $e');
    }
  }


  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Background Image (Splash Background) - BoxFit.fill guarantees 100% width & height coverage
          Positioned.fill(
            child: Image.asset(
              ImageAssets.splashBg,
              fit: BoxFit.fill,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) => Container(
                color: AppColors.primaryDark,
              ),
            ),
          ),

          // 2. Subtle Dark Gradient Overlay for Maximum Readability
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0x66011C13),
                    Color(0x11011C13),
                    Color(0x99011C13),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),

          // 3. Foreground Content
          SafeArea(
            child: SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Spacer(flex: 2),

                      // Logo Icon Emblem
                      _buildLogoEmblem(screenSize),

                      const SizedBox(height: 20),

                      // App Title: "Amaal"
                      Text(
                        AppStrings.amaal,
                        style: AppTypography.brandAmaal,
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 4),

                      // App Subtitle: "T R A C K E R"
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0), // center tracking offset
                        child: Text(
                          AppStrings.tracker,
                          style: AppTypography.brandTracker,
                          textAlign: TextAlign.center,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Tagline: "Track. Reflect. Growth"
                      Text(
                        AppStrings.tagline,
                        style: AppTypography.tagline,
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 16),

                      // Islamic Star Ornamental Divider
                      _buildOrnamentalDivider(),

                      const Spacer(flex: 3),

                      // Loading Caption & Bar Section
                      _buildLoadingSection(),

                      const SizedBox(height: 20),

                      // Quranic Verse Quote
                      Text(
                        AppStrings.splashQuote,
                        style: AppTypography.quranQuote,
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 8),

                      // Verse Reference: "(Quran 65:3)"
                      Text(
                        AppStrings.splashQuoteRef,
                        style: AppTypography.quranRef,
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoEmblem(Size screenSize) {
    final double logoSize = (screenSize.height * 0.20).clamp(130.0, 180.0);

    return Container(
      width: logoSize,
      height: logoSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.goldGlow.withValues(alpha: 0.18),
            blurRadius: 36,
            spreadRadius: 8,
          ),
        ],
      ),
      child: Image.asset(
        IconAssets.appIconForeground,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => SvgPicture.asset(
          IconAssets.noBgLogoSvg,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _buildOrnamentalDivider() {
    return SizedBox(
      width: 240,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    AppColors.accentGold,
                  ],
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.0),
            child: IslamicStarIcon(size: 16, color: AppColors.accentGold),
          ),
          Expanded(
            child: Container(
              height: 1,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.accentGold,
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingSection() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppStrings.loading,
          style: AppTypography.loadingText,
        ),
        const SizedBox(height: 10),
        // Progress Track
        Container(
          width: 230,
          height: 7.0,
          decoration: BoxDecoration(
            color: AppColors.loadingTrackBg,
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(
              color: AppColors.loadingBarBorder,
              width: 0.8,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x44000000),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: AnimatedBuilder(
            animation: _progressAnimation,
            builder: (context, child) {
              return FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _progressAnimation.value.clamp(0.01, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.0),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFD4AF37),
                        Color(0xFFE5C158),
                        Color(0xFFF7E7A9),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentGold.withValues(alpha: 0.5),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Custom 8-pointed Islamic Star Icon (Rub El Hizb) widget
class IslamicStarIcon extends StatelessWidget {
  final double size;
  final Color color;

  const IslamicStarIcon({
    super.key,
    this.size = 16.0,
    this.color = AppColors.accentGold,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _IslamicStarPainter(color: color),
    );
  }
}

class _IslamicStarPainter extends CustomPainter {
  final Color color;

  _IslamicStarPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final halfSide = size.width / 2.6;

    // Draw First Square
    final rect1 = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: halfSide * 2, height: halfSide * 2),
      const Radius.circular(1),
    );

    // Save canvas, rotate 45 degrees, draw second square
    canvas.save();
    canvas.drawRRect(rect1, fillPaint);
    canvas.drawRRect(rect1, paint);

    canvas.translate(center.dx, center.dy);
    canvas.rotate(0.785398); // 45 degrees in radians
    canvas.translate(-center.dx, -center.dy);

    canvas.drawRRect(rect1, fillPaint);
    canvas.drawRRect(rect1, paint);
    canvas.restore();

    // Center dot
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, size.width * 0.1, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _IslamicStarPainter oldDelegate) =>
      oldDelegate.color != color;
}
