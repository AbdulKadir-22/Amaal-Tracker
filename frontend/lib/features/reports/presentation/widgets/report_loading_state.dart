import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

/// Skeleton loading placeholder for the Reports screen.
///
/// Mirrors the shape of the overview card, ibadah progress section, and trend chart
/// with a gentle pulsing animation (no blocking full-screen spinner).
class ReportLoadingState extends StatefulWidget {
  const ReportLoadingState({super.key});

  @override
  State<ReportLoadingState> createState() => _ReportLoadingStateState();
}

class _ReportLoadingStateState extends State<ReportLoadingState>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _opacityAnimation = Tween<double>(begin: 0.35, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _opacityAnimation,
      builder: (context, child) {
        final opacity = _opacityAnimation.value;

        return Column(
          children: [
            // 1. Overview Card Skeleton
            _buildCardSkeleton(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _shimmerBox(width: 140, height: 18, opacity: opacity),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      // Ring circle skeleton
                      _shimmerCircle(size: 96, opacity: opacity),
                      const SizedBox(width: AppSpacing.md),
                      // Three stat tiles skeletons
                      Expanded(child: _shimmerTile(opacity: opacity)),
                      const SizedBox(width: 6),
                      Expanded(child: _shimmerTile(opacity: opacity)),
                      const SizedBox(width: 6),
                      Expanded(child: _shimmerTile(opacity: opacity)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // 2. Ibadah Progress Section Skeleton
            _buildCardSkeleton(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _shimmerBox(width: 130, height: 18, opacity: opacity),
                      _shimmerBox(width: 70, height: 14, opacity: opacity),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ...List.generate(5, (index) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            _shimmerBox(
                              width: 36,
                              height: 36,
                              radius: 10,
                              opacity: opacity,
                            ),
                            const SizedBox(width: 12),
                            _shimmerBox(
                              width: 50,
                              height: 14,
                              opacity: opacity,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _shimmerBox(
                                width: double.infinity,
                                height: 8,
                                radius: 4,
                                opacity: opacity,
                              ),
                            ),
                            const SizedBox(width: 12),
                            _shimmerBox(
                              width: 40,
                              height: 14,
                              opacity: opacity,
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // 3. Trend Chart Skeleton
            _buildCardSkeleton(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _shimmerBox(width: 140, height: 18, opacity: opacity),
                      _shimmerBox(width: 80, height: 14, opacity: opacity),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    height: 120,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(
                        7,
                        (index) => _shimmerBox(
                          width: 24,
                          height: (index % 3 + 1) * 35.0,
                          radius: 12,
                          opacity: opacity,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCardSkeleton({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.surfaceBorder.withValues(alpha: 0.6),
          width: 1,
        ),
      ),
      child: child,
    );
  }

  Widget _shimmerBox({
    required double width,
    required double height,
    double radius = 6,
    required double opacity,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0).withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  Widget _shimmerCircle({required double size, required double opacity}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0).withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _shimmerTile({required double opacity}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9).withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          _shimmerCircle(size: 20, opacity: opacity),
          const SizedBox(height: 6),
          _shimmerBox(width: 24, height: 14, opacity: opacity),
          const SizedBox(height: 4),
          _shimmerBox(width: 32, height: 10, opacity: opacity),
        ],
      ),
    );
  }
}
