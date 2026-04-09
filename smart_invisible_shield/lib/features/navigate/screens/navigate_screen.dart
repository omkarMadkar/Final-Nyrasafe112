import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:smart_invisible_shield/core/theme/app_colors.dart';
import 'package:smart_invisible_shield/core/theme/app_typography.dart';
import 'package:smart_invisible_shield/core/theme/app_spacing.dart';
import 'package:smart_invisible_shield/core/widgets/safety_card.dart';
import 'package:smart_invisible_shield/services/location_service.dart';

class NavigateScreen extends StatefulWidget {
  const NavigateScreen({super.key});

  @override
  State<NavigateScreen> createState() => _NavigateScreenState();
}

class _NavigateScreenState extends State<NavigateScreen> {
  bool _showSOS = false;
  // final bool _showHeadingHome = false;
  final LocationService _locationService = LocationService();
  final Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  Set<Marker> _markers = {};
  bool _isManualMoving = false;
  Timer? _moveDebounce;

  @override
  void initState() {
    super.initState();
    _initMarkers();
    _locationService.onLocationUpdate = (lat, lng) async {
       if (mounted && !_isManualMoving) {
         try {
           final GoogleMapController controller = await _controller.future;
           controller.animateCamera(CameraUpdate.newCameraPosition(
             CameraPosition(target: LatLng(lat, lng), zoom: 15.5)
           ));
         } catch (_) {}
       }
    };
  }

  void _initMarkers() {
    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId('police_station'),
          position: const LatLng(23.7511, 90.3789), // Dhanmondi Police Station
          infoWindow: const InfoWindow(title: 'Dhanmondi Police Station', snippet: 'Open 24/7'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ),
        Marker(
          markerId: const MarkerId('labaid'),
          position: const LatLng(23.7485, 90.3850), // Labaid Hospital
          infoWindow: const InfoWindow(title: 'Labaid Hospital', snippet: 'Emergency Services'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
        Marker(
          markerId: const MarkerId('square'),
          position: const LatLng(23.7505, 90.3810), // Square Hospital
          infoWindow: const InfoWindow(title: 'Square Hospital', snippet: 'Emergency Services'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet),
        ),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSOS) {
      return _SOSActiveView(
        onCancel: () => setState(() => _showSOS = false),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.lg),
                    _buildMapPlaceholder(),
                    const SizedBox(height: AppSpacing.lg),
                    _buildHeadingHomeCard(),
                    const SizedBox(height: AppSpacing.lg),
                    _buildSOSButton(),
                    const SizedBox(height: AppSpacing.xxl),
                    _buildSafeRouteInfo(),
                    const SizedBox(height: AppSpacing.lg),
                    _buildNearbyPlaces(),
                    const SizedBox(height: AppSpacing.huge),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.lg,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Navigate',
                  style: AppTypography.headlineMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Safe routes & real-time tracking',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryGreenSurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.my_location_rounded,
                color: AppColors.primaryGreen, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _buildMapPlaceholder() {
    return Stack(
      children: [
        Container(
          height: 240,
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border.withOpacity(0.5)),
          ),
          child: GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: CameraPosition(
              target: LatLng(_locationService.currentLat, _locationService.currentLng),
              zoom: 15.0,
            ),
            onMapCreated: (GoogleMapController controller) {
              if (!_controller.isCompleted) {
                _controller.complete(controller);
              }
            },
            onCameraMoveStarted: () {
              setState(() => _isManualMoving = true);
              _moveDebounce?.cancel();
            },
            onCameraIdle: () {
              _moveDebounce = Timer(const Duration(seconds: 5), () {
                if (mounted) setState(() => _isManualMoving = false);
              });
            },
            gestureRecognizers: {
              Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
            markers: _markers,
          ),
        ),
        Positioned(
          top: 12,
          left: 12,
          child: FloatingActionButton.small(
            onPressed: _openInGoogleMaps,
            backgroundColor: Colors.white,
            foregroundColor: AppColors.primaryGreen,
            elevation: 4,
            child: const Icon(Icons.navigation_rounded),
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4),
              ],
            ),
            child: Text(
              'LIVE',
              style: AppTypography.labelSmall.copyWith(
                color: _isManualMoving ? Colors.grey : AppColors.criticalRed,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openInGoogleMaps() async {
    final lat = _locationService.currentLat;
    final lng = _locationService.currentLng;
    final url = 'google.navigation:q=$lat,$lng';
    final fallbackUrl = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    
    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      } else {
        await launchUrl(Uri.parse(fallbackUrl), mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Could not launch Google Maps: $e');
    }
  }

  Widget _buildHeadingHomeCard() {
    return SafetyCard(
      onTap: () => _showHeadingHomeSheet(context),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primaryGreenSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.home_rounded,
                color: AppColors.primaryGreen, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Heading Home',
                  style: AppTypography.titleMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Set destination & ETA for auto-monitoring',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.textTertiary, size: 24),
        ],
      ),
    );
  }

  Widget _buildSOSButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: () => setState(() => _showSOS = true),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.criticalRed,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: AppColors.criticalRed.withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emergency_rounded, size: 24),
            const SizedBox(width: 10),
            Text(
              'SOS Emergency',
              style: AppTypography.buttonText.copyWith(
                color: Colors.white,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSafeRouteInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SafeRoute AI',
          style: AppTypography.titleLarge.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SafetyCard(
          child: Column(
            children: [
              _safetyZoneRow('Green Zone', 'Safe area, well-lit, patrolled',
                  AppColors.safeGreen),
              const Divider(height: 20),
              _safetyZoneRow('Amber Zone', 'Moderate risk, stay alert',
                  AppColors.warningOrange),
              const Divider(height: 20),
              _safetyZoneRow('Red Zone', 'High risk, avoid if possible',
                  AppColors.criticalRed),
            ],
          ),
        ),
      ],
    );
  }

  Widget _safetyZoneRow(String title, String desc, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                desc,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNearbyPlaces() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nearby Safe Points',
          style: AppTypography.titleLarge.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _nearbyPlaceCard(
          Icons.local_police_rounded,
          'Dhanmondi Police Station',
          '0.8 km • Open 24/7',
          AppColors.routeBlue,
        ),
        const SizedBox(height: 8),
        _nearbyPlaceCard(
          Icons.local_hospital_rounded,
          'Labaid Hospital',
          '1.2 km • Emergency services',
          AppColors.primaryGreen,
        ),
        const SizedBox(height: 8),
        _nearbyPlaceCard(
          Icons.local_pharmacy_rounded,
          'Square Hospital',
          '2.1 km • Emergency services',
          AppColors.communityPurple,
        ),
      ],
    );
  }

  Widget _nearbyPlaceCard(
      IconData icon, String name, String detail, Color color) {
    return SafetyCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  detail,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Navigate',
              style: AppTypography.labelSmall.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showHeadingHomeSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Heading Home',
              style: AppTypography.headlineSmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'We\'ll monitor your journey and auto-trigger SOS if you don\'t check in by your ETA.',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              decoration: InputDecoration(
                labelText: 'Destination',
                hintText: 'Enter your destination',
                prefixIcon: const Icon(Icons.location_on,
                    color: AppColors.primaryGreen),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: 'Expected Arrival Time',
                hintText: 'e.g., 30 minutes',
                prefixIcon: const Icon(Icons.access_time,
                    color: AppColors.primaryGreen),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Start Monitoring',
                  style: AppTypography.buttonText.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _SOSActiveView extends StatefulWidget {
  final VoidCallback onCancel;

  const _SOSActiveView({required this.onCancel});

  @override
  State<_SOSActiveView> createState() => _SOSActiveViewState();
}

class _SOSActiveViewState extends State<_SOSActiveView>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _countdownController;
  int _countdown = 10;
  Timer? _timer;
  bool _sosActivated = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _countdownController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..forward();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _countdown--;
          if (_countdown <= 0) {
            _timer?.cancel();
            _sosActivated = true;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _countdownController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          _sosActivated ? AppColors.criticalRed : const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              child: Row(
                children: [
                  Text(
                    _sosActivated ? 'SOS ACTIVE' : 'SOS Countdown',
                    style: AppTypography.headlineSmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (_sosActivated)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'LIVE',
                            style: AppTypography.labelSmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        return Container(
                          width: 200 + (_pulseController.value * 20),
                          height: 200 + (_pulseController.value * 20),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.05),
                            border: Border.all(
                              color: Colors.white
                                  .withOpacity(0.1 + _pulseController.value * 0.1),
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Container(
                              width: 160,
                              height: 160,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.1),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: _sosActivated
                                    ? Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.emergency_rounded,
                                            color: Colors.white,
                                            size: 48,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'SOS SENT',
                                            style: AppTypography.titleMedium
                                                .copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Text(
                                        '$_countdown',
                                        style: AppTypography.statNumber.copyWith(
                                          color: Colors.white,
                                          fontSize: 72,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    if (_sosActivated) ...[
                      Text(
                        'Help is on the way',
                        style: AppTypography.titleLarge.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Location shared • Contacts alerted • Recording started',
                        style: AppTypography.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      // Status indicators
                      _sosStatusRow(Icons.location_on, '3 contacts notified',
                          true),
                      _sosStatusRow(Icons.mic, 'Audio recording active',
                          true),
                      _sosStatusRow(Icons.gps_fixed, 'Live location sharing',
                          true),
                      _sosStatusRow(Icons.people, '5 nearby users alerted',
                          true),
                    ] else ...[
                      Text(
                        'SOS will activate in $_countdown seconds',
                        style: AppTypography.titleMedium.copyWith(
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tap Cancel to abort',
                        style: AppTypography.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: widget.onCancel,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _sosActivated
                        ? AppColors.criticalRed
                        : AppColors.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  child: Text(
                    _sosActivated ? 'I\'m Safe — Cancel SOS' : 'Cancel',
                    style: AppTypography.buttonText.copyWith(
                      color: _sosActivated
                          ? AppColors.criticalRed
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _sosStatusRow(IconData icon, String text, bool active) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 40),
      child: Row(
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.8), size: 18),
          const SizedBox(width: 12),
          Text(
            text,
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white.withOpacity(0.8),
            ),
          ),
          const Spacer(),
          Icon(
            active ? Icons.check_circle : Icons.hourglass_top,
            color: active ? Colors.greenAccent : Colors.white54,
            size: 18,
          ),
        ],
      ),
    );
  }
}


