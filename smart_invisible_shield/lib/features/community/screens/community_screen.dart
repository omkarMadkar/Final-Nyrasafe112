import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:smart_invisible_shield/core/theme/app_colors.dart';
import 'package:smart_invisible_shield/core/theme/app_typography.dart';
import 'package:smart_invisible_shield/core/theme/app_spacing.dart';
import 'package:smart_invisible_shield/core/widgets/safety_card.dart';
import 'package:smart_invisible_shield/data/demo_data.dart';
import 'package:smart_invisible_shield/data/models/app_models.dart';
import 'package:smart_invisible_shield/services/location_service.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  late List<CommunityUpdate> _updates;
  final LocationService _locationService = LocationService();

  @override
  void initState() {
    super.initState();
    _updates = List.from(DemoData.communityUpdates);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.lg),
                    _buildCommunityActiveCard(),
                    const SizedBox(height: AppSpacing.xxl),
                    _buildStatsRow(),
                    const SizedBox(height: AppSpacing.xxl),
                    _buildSectionHeader('Recent Safety Updates', 'See All'),
                    const SizedBox(height: AppSpacing.md),
                    _buildUpdatesList(),
                    const SizedBox(height: AppSpacing.xxl),
                    _buildSectionHeader('Safety Resources', null),
                    const SizedBox(height: AppSpacing.md),
                    _buildResourcesGrid(),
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

  Widget _buildHeader(BuildContext context) {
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
                  'Community',
                  style: AppTypography.headlineMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Together we are stronger',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: _showAddUpdateDialog,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primaryGreenSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.add_rounded,
                  color: AppColors.primaryGreen, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddUpdateDialog() {
    final locationController = TextEditingController();
    final commentController = TextEditingController();
    double rating = 5.0;
    String safetyStatus = 'Normal';
    double? selectedLat;
    double? selectedLng;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            top: 24,
            left: 24,
            right: 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: SingleChildScrollView(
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
                'Add Safety Update',
                style: AppTypography.headlineSmall.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: locationController,
                decoration: InputDecoration(
                  labelText: 'Location',
                  hintText: 'e.g., Magarpatta City',
                  prefixIcon: const Icon(Icons.location_on, color: AppColors.primaryGreen),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.my_location, color: AppColors.routeBlue),
                    tooltip: 'Use Current Location',
                    onPressed: () {
                      setModalState(() {
                        locationController.text = _locationService.currentAddress;
                      });
                    },
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    // We will implement/push the MapPicker here.
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const _MapLocationPicker()),
                    );
                    if (result != null && result is Map<String, dynamic>) {
                      setModalState(() {
                        locationController.text = result['address'] ?? 'Selected Location';
                        selectedLat = result['lat'];
                        selectedLng = result['lng'];
                      });
                    }
                  },
                  icon: const Icon(Icons.map_rounded),
                  label: const Text('Select Location from Map'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.routeBlue,
                    side: BorderSide(color: AppColors.routeBlue.withOpacity(0.5)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: commentController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Your Update',
                  hintText: 'What is the current safety situation?',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              Text('Safety Rating', style: AppTypography.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                children: List.generate(5, (index) {
                  return IconButton(
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      index < rating ? Icons.star_rounded : Icons.star_border_rounded,
                      color: AppColors.starGold,
                      size: 30,
                    ),
                    onPressed: () {
                      setModalState(() {
                        rating = index + 1.0;
                      });
                    },
                  );
                }),
              ),
              const SizedBox(height: 16),
              Text('Safety Status', style: AppTypography.titleSmall),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                   segments: const [
                     ButtonSegment(
                       value: 'Safe',
                       label: Text('Safe', maxLines: 1, overflow: TextOverflow.ellipsis),
                       icon: Icon(Icons.check_circle_outline, size: 16),
                     ),
                     ButtonSegment(
                       value: 'Normal',
                       label: Text('Normal', maxLines: 1, overflow: TextOverflow.ellipsis),
                       icon: Icon(Icons.info_outline, size: 16),
                     ),
                     ButtonSegment(
                       value: 'Danger',
                       label: Text('Danger', maxLines: 1, overflow: TextOverflow.ellipsis),
                       icon: Icon(Icons.warning_amber_rounded, size: 16),
                     ),
                   ],
                   selected: {safetyStatus},
                   onSelectionChanged: (selected) {
                     setModalState(() {
                       safetyStatus = selected.first;
                     });
                   },
                   style: ButtonStyle(
                     backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
                       if (states.contains(MaterialState.selected)) {
                          if (safetyStatus == 'Safe') return Colors.green.withOpacity(0.2);
                          if (safetyStatus == 'Normal') return Colors.orange.withOpacity(0.2);
                          if (safetyStatus == 'Danger') return Colors.red.withOpacity(0.2);
                       }
                       return Colors.transparent;
                     }),
                   ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    if (locationController.text.isNotEmpty && commentController.text.isNotEmpty) {
                      // Attempt Geocoding if lat/lng missing
                      double lat = selectedLat ?? 18.5204;
                      double lng = selectedLng ?? 73.8567;
                      
                      if (selectedLat == null) {
                        try {
                          List<Location> locs = await locationFromAddress(locationController.text);
                          if (locs.isNotEmpty) {
                            lat = locs.first.latitude;
                            lng = locs.first.longitude;
                          }
                        } catch (_) {}
                      }

                      final newUpdate = CommunityUpdate(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        username: DemoData.currentUser.name,
                        isVerified: true,
                        rating: rating,
                        comment: commentController.text,
                        location: locationController.text,
                        latitude: lat,
                        longitude: lng,
                        safetyStatus: safetyStatus,
                        timestamp: DateTime.now(),
                        tags: [safetyStatus],
                        upvotes: 0,
                      );
                      
                      DemoData.communityUpdates.insert(0, newUpdate);
                      DemoData.saveUpdates();
                      
                      setState(() {
                        _updates = List.from(DemoData.communityUpdates);
                      });
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                         const SnackBar(content: Text('Safety update posted!')),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                         const SnackBar(content: Text('Please enter both location and your update.')),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Post Update', style: AppTypography.buttonText.copyWith(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildCommunityActiveCard() {
    return SafetyCard(
      backgroundColor: AppColors.communityPurpleLight,
      borderSide: BorderSide(color: AppColors.communityPurple.withOpacity(0.3)),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.communityPurple.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.people_rounded,
                color: AppColors.communityPurple, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Community Active',
                  style: AppTypography.titleMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '156 updates today in your area',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '47 women active nearby • 12 volunteers on duty',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.communityPurple,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.communityPurple, size: 24),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        _buildStatCard('1.2K', 'Members', Icons.group_rounded,
            AppColors.primaryGreen),
        const SizedBox(width: 10),
        _buildStatCard('89', 'Volunteers', Icons.volunteer_activism,
            AppColors.communityPurple),
        const SizedBox(width: 10),
        _buildStatCard('24/7', 'Coverage', Icons.shield_rounded,
            AppColors.routeBlue),
      ],
    );
  }

  Widget _buildStatCard(
      String value, String label, IconData icon, Color color) {
    return Expanded(
      child: SafetyCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTypography.titleLarge.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String? action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: () {},
            child: Text(
              action,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildUpdatesList() {
    return Column(
      children: _updates
          .map((update) {
            final isLiked = DemoData.likedUpdateIds.contains(update.id);
            return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _CommunityUpdateItem(
                  update: update,
                  isLiked: isLiked,
                  onUpvote: () {
                    setState(() {
                      final index = DemoData.communityUpdates.indexWhere((u) => u.id == update.id);
                      if (index != -1) {
                        if (isLiked) {
                          DemoData.likedUpdateIds.remove(update.id);
                        } else {
                          DemoData.likedUpdateIds.add(update.id);
                        }
                        DemoData.communityUpdates[index] = CommunityUpdate(
                          id: update.id,
                          username: update.username,
                          isVerified: update.isVerified,
                          rating: update.rating,
                          comment: update.comment,
                          location: update.location,
                          latitude: update.latitude,
                          longitude: update.longitude,
                          safetyStatus: update.safetyStatus,
                          timestamp: update.timestamp,
                          tags: update.tags,
                          upvotes: isLiked ? update.upvotes - 1 : update.upvotes + 1,
                        );
                        DemoData.saveUpdates();
                        _updates = List.from(DemoData.communityUpdates);
                      }
                    });
                  },
                ),
              );
          })
          .toList(),
    );
  }

  Widget _buildResourcesGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _ResourceCard(
                icon: Icons.phone_in_talk_rounded,
                title: 'Emergency\nHelpline',
                color: AppColors.criticalRed,
                number: '112',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ResourceCard(
                icon: Icons.local_police_rounded,
                title: 'Nearest\nPolice',
                color: AppColors.routeBlue,
                number: '100',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _ResourceCard(
                icon: Icons.local_hospital_rounded,
                title: 'Nearest\nHospital',
                color: AppColors.primaryGreen,
                number: '108',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ResourceCard(
                icon: Icons.support_agent_rounded,
                title: 'Women\nHelpline',
                color: AppColors.communityPurple,
                number: '181',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CommunityUpdateItem extends StatelessWidget {
  final CommunityUpdate update;
  final bool isLiked;
  final VoidCallback onUpvote;

  const _CommunityUpdateItem({
    required this.update,
    required this.isLiked,
    required this.onUpvote,
  });

  @override
  Widget build(BuildContext context) {
    return SafetyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.primaryGreenSurface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.verified_user,
                    color: AppColors.primaryGreen, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            update.username,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleSmall.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (update.isVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.verified,
                              color: AppColors.primaryGreen, size: 14),
                        ],
                      ],
                    ),
                    Text(
                      update.timeAgo,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < update.rating.floor()
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: AppColors.starGold,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.location_on,
                  size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  update.location,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            update.comment,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: update.safetyStatus == 'Safe'
                            ? Colors.green.withOpacity(0.15)
                            : update.safetyStatus == 'Danger'
                                ? Colors.red.withOpacity(0.15)
                                : Colors.orange.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: update.safetyStatus == 'Safe'
                              ? Colors.green
                              : update.safetyStatus == 'Danger'
                                  ? Colors.red
                                  : Colors.orange,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        update.safetyStatus.toUpperCase(),
                        style: AppTypography.labelSmall.copyWith(
                          color: update.safetyStatus == 'Safe'
                              ? Colors.green.shade700
                              : update.safetyStatus == 'Danger'
                                  ? Colors.red.shade700
                                  : Colors.orange.shade800,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ...update.tags.where((tag) => tag != update.safetyStatus).map(
                          (tag) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundPrimary,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusRound),
                              border: Border.all(
                                  color: AppColors.border.withOpacity(0.5)),
                            ),
                            child: Text(
                              tag,
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onUpvote,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                          size: 18, color: isLiked ? AppColors.primaryGreen : AppColors.textTertiary),
                      const SizedBox(width: 6),
                      Text(
                        '${update.upvotes}',
                        style: AppTypography.bodySmall.copyWith(
                          color: isLiked ? AppColors.primaryGreen : AppColors.textTertiary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResourceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final String number;

  const _ResourceCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.number,
  });

  @override
  Widget build(BuildContext context) {
    return SafetyCard(
      onTap: () async {
        final cleanNumber = number.replaceAll(RegExp(r'[^\d+]'), '');
        final Uri url = Uri.parse('tel:$cleanNumber');
        if (await canLaunchUrl(url)) {
          await launchUrl(url);
        } else {
          // Fallback if OS complains about canLaunchUrl but intent still works directly
          try {
            await launchUrl(url);
          } catch (_) {}
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
              Text(
                number,
                style: AppTypography.titleSmall.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _MapLocationPicker extends StatefulWidget {
  const _MapLocationPicker({super.key});
  @override
  State<_MapLocationPicker> createState() => _MapLocationPickerState();
}

class _MapLocationPickerState extends State<_MapLocationPicker> {
  LatLng _center = const LatLng(18.5146494, 73.932247);
  final Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  bool _isLoading = false;

  void _onCameraMove(CameraPosition position) {
    _center = position.target;
  }

  Future<void> _selectLocation() async {
    setState(() => _isLoading = true);
    final fallbackPos = "${_center.latitude.toStringAsFixed(4)}, ${_center.longitude.toStringAsFixed(4)}";
    final Map<String, dynamic> output = {
        'lat': _center.latitude,
        'lng': _center.longitude,
    };
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(_center.latitude, _center.longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        String address = "${place.name ?? ''}, ${place.subLocality ?? place.locality ?? ''}".replaceAll(RegExp(r'^,\s*'), '');
        if (address.endsWith(', ')) {
            address = address.substring(0, address.length - 2);
        }
        output['address'] = address.trim().isEmpty ? fallbackPos : address;
        if (mounted) Navigator.pop(context, output);
      } else {
        output['address'] = fallbackPos;
        if (mounted) Navigator.pop(context, output);
      }
    } catch (_) {
      output['address'] = fallbackPos;
      if (mounted) Navigator.pop(context, output);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pick Location'),
        backgroundColor: AppColors.backgroundPrimary,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          _isLoading
            ? const Padding(padding: EdgeInsets.all(16), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryGreen)))
            : IconButton(
                icon: const Icon(Icons.check, color: AppColors.primaryGreen),
                onPressed: _selectLocation,
              )
        ],
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _center, zoom: 15),
            onCameraMove: _onCameraMove,
            onMapCreated: (controller) => _controller.complete(controller),
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
          ),
          const Padding(
             padding: EdgeInsets.only(bottom: 35.0),
             child: Icon(Icons.location_on, size: 45, color: AppColors.criticalRed),
          ),
          Positioned(
            bottom: 30,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _selectLocation,
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
              child: const Text('Confirm Location', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          )
        ],
      ),
    );
  }
}
