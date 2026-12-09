import 'package:flutter/material.dart';
import 'package:smart_invisible_shield/core/theme/app_colors.dart';
import 'package:smart_invisible_shield/core/theme/app_typography.dart';
import 'package:smart_invisible_shield/core/theme/app_spacing.dart';
import 'package:smart_invisible_shield/core/widgets/safety_card.dart';
import 'package:smart_invisible_shield/core/widgets/status_badge.dart';
import 'package:smart_invisible_shield/core/widgets/alert_tag.dart';
import 'package:smart_invisible_shield/data/demo_data.dart';
import 'package:smart_invisible_shield/data/models/app_models.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  int _selectedFilter = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal),
                child: Column(
                  children: [
                    const SizedBox(height: AppSpacing.lg),
                    _buildSummaryCard(),
                    const SizedBox(height: AppSpacing.lg),
                    _buildFilters(),
                    const SizedBox(height: AppSpacing.lg),
                    _buildAlertsList(),
                    const SizedBox(height: AppSpacing.huge),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: AppSpacing.screenHorizontal,
        right: AppSpacing.screenHorizontal,
        bottom: 20,
      ),
      decoration: const BoxDecoration(
        gradient: AppColors.alertsHeaderGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(0),
          bottomRight: Radius.circular(0),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: const Icon(Icons.arrow_back_ios,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active Alerts',
                  style: AppTypography.headlineSmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Real-time safety updates',
                  style: AppTypography.bodySmall.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          _buildHeaderAction(Icons.search_rounded),
          const SizedBox(width: 8),
          _buildHeaderAction(Icons.map_rounded),
        ],
      ),
    );
  }

  Widget _buildHeaderAction(IconData icon) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.criticalRed,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }

  Widget _buildSummaryCard() {
    return SafetyCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatColumn('8', 'Active Alerts', AppColors.criticalRed),
          Container(
            width: 1,
            height: 40,
            color: AppColors.divider,
          ),
          _buildStatColumn('3', 'High Priority', AppColors.warningOrange),
          Container(
            width: 1,
            height: 40,
            color: AppColors.divider,
          ),
          _buildStatColumn('215', 'Women Helped', AppColors.primaryGreen),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.statNumber.copyWith(
            color: color,
            fontSize: 28,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.statLabel.copyWith(fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        _buildFilterChip('All Alerts', 8, 0),
        _buildFilterChip('Nearby (<1 km)', 3, 1, icon: Icons.location_on),
      ],
    );
  }

  Widget _buildFilterChip(String label, int count, int index,
      {IconData? icon}) {
    final isSelected = _selectedFilter == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryGreenSurface : Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
          border: Border.all(
            color:
                isSelected ? AppColors.primaryGreen : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon,
                  size: 14,
                  color: isSelected
                      ? AppColors.primaryGreen
                      : AppColors.textSecondary),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTypography.labelMedium.copyWith(
                color: isSelected
                    ? AppColors.primaryGreen
                    : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryGreen
                    : AppColors.textTertiary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: AppTypography.labelSmall.copyWith(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertsList() {
    final alerts = DemoData.alerts;
    final filtered = _selectedFilter == 1
        ? alerts.where((a) => a.distanceKm < 1).toList()
        : alerts;

    return Column(
      children: filtered
          .map((alert) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _DetailedAlertCard(alert: alert),
              ))
          .toList(),
    );
  }
}

class _DetailedAlertCard extends StatelessWidget {
  final AlertModel alert;

  const _DetailedAlertCard({required this.alert});

  @override
  Widget build(BuildContext context) {
    return SafetyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row with icon, title, severity badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _iconBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_alertIcon, color: _iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            alert.title,
                            style: AppTypography.titleMedium.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        _buildSeverityTag(),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.access_time,
                                size: 13, color: AppColors.textTertiary),
                            const SizedBox(width: 4),
                            Text(
                              alert.timeAgo,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.location_on,
                                size: 13, color: AppColors.textTertiary),
                            const SizedBox(width: 4),
                            Text(
                              alert.distanceText,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Description
          Text(
            alert.description,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),

          // Location row with Navigate button
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.backgroundPrimary,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Row(
              children: [
                Icon(Icons.location_on_outlined,
                    size: 18, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        alert.location,
                        style: AppTypography.titleSmall.copyWith(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        alert.locationDetail,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.navigation_rounded,
                          color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'Navigate',
                        style: AppTypography.labelSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Status badges & reporter
          Row(
            children: [
              if (alert.isActive) ...[
                const ActiveBadge(),
                const SizedBox(width: 10),
              ],
              if (alert.isVerified) ...[
                const VerifiedBadge(),
                const SizedBox(width: 10),
              ],
              const Spacer(),
              Text(
                'by ${alert.reportedBy}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Stats row
          Row(
            children: [
              if (alert.womenAffected > 0) ...[
                Icon(Icons.people_outline,
                    size: 14, color: AppColors.textTertiary),
                const SizedBox(width: 4),
                Text(
                  '${alert.womenAffected} women affected',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(width: 14),
              ],
              Icon(Icons.visibility_outlined,
                  size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Text(
                '${alert.views}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(width: 14),
              Icon(Icons.chat_bubble_outline,
                  size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Text(
                '${alert.comments}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),

          const Divider(height: 24),

          // Action row
          Row(
            children: [
              Icon(Icons.thumb_up_outlined,
                  size: 16, color: AppColors.textTertiary),
              const SizedBox(width: 6),
              Text(
                '${alert.upvotes}',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(width: 20),
              Text(
                'View Details →',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.primaryGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Icon(Icons.share_outlined,
                  size: 18, color: AppColors.textTertiary),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSeverityTag() {
    switch (alert.severity) {
      case AlertSeverity.critical:
        return AlertTag.critical();
      case AlertSeverity.high:
        return AlertTag.high();
      case AlertSeverity.medium:
        return AlertTag.medium();
      case AlertSeverity.low:
        return AlertTag.low();
    }
  }

  IconData get _alertIcon {
    switch (alert.type) {
      case AlertType.harassment:
        return Icons.warning_amber_rounded;
      case AlertType.suspicious:
        return Icons.remove_red_eye_outlined;
      case AlertType.construction:
        return Icons.construction_rounded;
      case AlertType.lighting:
        return Icons.lightbulb_outline_rounded;
      case AlertType.theft:
        return Icons.report_outlined;
      case AlertType.other:
        return Icons.info_outline_rounded;
    }
  }

  Color get _iconColor {
    switch (alert.severity) {
      case AlertSeverity.critical:
        return AppColors.criticalRed;
      case AlertSeverity.high:
        return AppColors.highAlertOrange;
      case AlertSeverity.medium:
        return AppColors.warningOrange;
      case AlertSeverity.low:
        return AppColors.primaryGreen;
    }
  }

  Color get _iconBgColor {
    switch (alert.severity) {
      case AlertSeverity.critical:
        return AppColors.alertCardRed;
      case AlertSeverity.high:
        return AppColors.alertCardOrange;
      case AlertSeverity.medium:
        return AppColors.alertCardOrange;
      case AlertSeverity.low:
        return AppColors.alertCardGreen;
    }
  }
}
