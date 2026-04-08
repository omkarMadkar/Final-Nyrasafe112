import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';

enum SafetyStatus { safe, warning, critical, high }

class StatusBadge extends StatelessWidget {
  final SafetyStatus status;
  final String? label;
  final double? fontSize;

  const StatusBadge({
    super.key,
    required this.status,
    this.label,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == SafetyStatus.safe)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(right: 6),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          Text(
            label ?? _defaultLabel,
            style: AppTypography.labelMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: fontSize,
            ),
          ),
        ],
      ),
    );
  }

  Color get _backgroundColor {
    switch (status) {
      case SafetyStatus.safe:
        return AppColors.safeGreen;
      case SafetyStatus.warning:
        return AppColors.warningOrange;
      case SafetyStatus.critical:
        return AppColors.criticalRed;
      case SafetyStatus.high:
        return AppColors.highAlertOrange;
    }
  }

  String get _defaultLabel {
    switch (status) {
      case SafetyStatus.safe:
        return 'Safe';
      case SafetyStatus.warning:
        return 'Warning';
      case SafetyStatus.critical:
        return 'Critical';
      case SafetyStatus.high:
        return 'High';
    }
  }
}

class VerifiedBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const VerifiedBadge({
    super.key,
    this.label = 'Verified',
    this.color = AppColors.safeGreen,
    this.icon = Icons.check_circle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class ActiveBadge extends StatelessWidget {
  const ActiveBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.criticalRed.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
        border: Border.all(color: AppColors.criticalRed.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.criticalRed,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            'Active',
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.criticalRed,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
