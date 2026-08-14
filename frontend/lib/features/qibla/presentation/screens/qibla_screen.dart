import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/providers.dart';
import '../../../../app/localization/app_strings_localized.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../constants/assets/image_assets.dart';
import '../../utils/qibla_calculator.dart';
import '../widgets/qibla_compass.dart';
import '../widgets/qibla_info_card.dart';
import '../widgets/qibla_location_card.dart';

/// Offline-first Qibla Direction Screen for Amaal Tracker.
///
/// Features magnetometer compass heading via [FlutterCompass],
/// device location via [Geolocator], spherical Qibla calculation,
/// custom-painted vector compass dial, and clean resource disposal.
class QiblaScreen extends ConsumerStatefulWidget {
  const QiblaScreen({super.key});

  @override
  ConsumerState<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends ConsumerState<QiblaScreen> {
  StreamSubscription<CompassEvent>? _compassSubscription;

  double _deviceHeading = 0.0;
  double _qiblaBearing = 294.0; // Default fallback angle if location pending

  String _locationText = 'Fetching location...';
  String _accuracyText = 'High';
  bool _isLoadingLocation = true;
  bool _isSensorAvailable = true;
  bool _hasLocationPermission = true;

  @override
  void initState() {
    super.initState();
    _initLocationAndCompass();
  }

  Future<void> _initLocationAndCompass() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        setState(() {
          _locationText = 'Location services disabled';
          _isLoadingLocation = false;
        });
      }
      _initCompassStream();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          setState(() {
            _hasLocationPermission = false;
            _locationText = 'Location permission denied';
            _isLoadingLocation = false;
          });
        }
        _initCompassStream();
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        setState(() {
          _hasLocationPermission = false;
          _locationText = 'Location permission permanently denied';
          _isLoadingLocation = false;
        });
      }
      _initCompassStream();
      return;
    }

    await _fetchCurrentLocation();
    _initCompassStream();
  }

  Future<void> _fetchCurrentLocation() async {
    if (!mounted) return;
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      // Try last known location first for instantaneous fix
      final lastPosition = await Geolocator.getLastKnownPosition();
      if (lastPosition != null && mounted) {
        final bearing = QiblaCalculator.calculateQiblaBearing(
          lastPosition.latitude,
          lastPosition.longitude,
        );
        setState(() {
          _qiblaBearing = bearing;
          _locationText =
              '${lastPosition.latitude.toStringAsFixed(2)}° N, ${lastPosition.longitude.toStringAsFixed(2)}° E';
          _hasLocationPermission = true;
          _isLoadingLocation = false;
        });
      }

      // Fetch current position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final bearing = QiblaCalculator.calculateQiblaBearing(
        position.latitude,
        position.longitude,
      );

      if (mounted) {
        setState(() {
          _qiblaBearing = bearing;
          _locationText =
              '${position.latitude.toStringAsFixed(2)}° N, ${position.longitude.toStringAsFixed(2)}° E';
          _hasLocationPermission = true;
          _isLoadingLocation = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          if (_locationText.startsWith('Fetching')) {
            _locationText = 'Current Location';
          }
          _isLoadingLocation = false;
        });
      }
    }
  }

  void _initCompassStream() {
    _compassSubscription?.cancel();
    _compassSubscription = FlutterCompass.events?.listen(
      (event) {
        if (!mounted) return;
        final heading = event.heading;
        if (heading != null) {
          setState(() {
            _deviceHeading = heading;
            _isSensorAvailable = true;

            final accuracy = event.accuracy;
            if (accuracy != null) {
              if (accuracy > 15) {
                _accuracyText = 'High';
              } else if (accuracy > 5) {
                _accuracyText = 'Medium';
              } else {
                _accuracyText = 'Low';
              }
            }
          });
        }
      },
      onError: (error) {
        if (!mounted) return;
        setState(() {
          _isSensorAvailable = false;
        });
      },
    );
  }

  @override
  void dispose() {
    _compassSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = ref.watch(languageProvider);
    final localized = LocalizedStrings.of(currentLanguage);

    final angleDiff = (_deviceHeading - _qiblaBearing).abs() % 360;
    final isFacingQibla = angleDiff < 8 || (360 - angleDiff) < 8;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF7),
      body: Directionality(
        textDirection:
            currentLanguage.isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ── 1. Light Background Image (menstrual-bg) ──
            Positioned.fill(
              child: Image.asset(
                ImageAssets.qiblaBg,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Container(color: const Color(0xFFFFFDF7)),
              ),
            ),

            // ── 2. Main Content ──
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  children: [
                    // Top App Bar
                    const SizedBox(height: AppSpacing.xs),
                    _buildAppBar(context, localized),
                    const SizedBox(height: AppSpacing.sm),

                    // Sensor / Permission Banner if unavailable
                    if (!_isSensorAvailable)
                      _buildBanner(
                        icon: Icons.compass_calibration_rounded,
                        text: localized.sensorUnavailable,
                        color: const Color(0xFFEF4444),
                      )
                    else if (!_hasLocationPermission)
                      _buildBanner(
                        icon: Icons.location_disabled_rounded,
                        text: localized.locationPermissionDenied,
                        color: const Color(0xFFF59E0B),
                      ),

                    const SizedBox(height: AppSpacing.sm),

                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            // Top Info Card
                            QiblaInfoCard(
                              qiblaBearing: _qiblaBearing,
                              isFacingQibla: isFacingQibla,
                              cardPrefix: localized.qiblaCardPrefix,
                              cardSuffix: localized.qiblaCardSuffix,
                              statusText: localized.qiblaFacingStatus,
                            ),

                            const SizedBox(height: AppSpacing.lg),

                            // Central Interactive Compass
                            QiblaCompass(
                              qiblaBearing: _qiblaBearing,
                              deviceHeading: _deviceHeading,
                            ),

                            const SizedBox(height: AppSpacing.lg),

                            // Location & Accuracy Card
                            QiblaLocationCard(
                              locationText: _locationText,
                              accuracyText: _accuracyText,
                              isLoadingLocation: _isLoadingLocation,
                              onRefresh: _fetchCurrentLocation,
                            ),

                            const SizedBox(height: AppSpacing.xl),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, LocalizedStrings localized) {
    return Row(
      children: [
        // Back Button
        InkWell(
          onTap: () => context.pop(),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: AppColors.primaryMedium.withAlpha(30)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x10000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.primaryDark,
              size: 20,
            ),
          ),
        ),

        const SizedBox(width: AppSpacing.md),

        // Title & Subtitle
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                localized.qiblaTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                ),
              ),
              Text(
                localized.qiblaSubTitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF53665D),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBanner({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
