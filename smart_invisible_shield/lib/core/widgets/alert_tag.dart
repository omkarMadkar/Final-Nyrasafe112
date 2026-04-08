import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';

class AlertTag extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const AlertTag({
    super.key,
    required this.label,
    required this.backgroundColor,
    this.textColor = Colors.white,
  });

  factory AlertTag.critical() => const AlertTag(
        label: 'Critical',
        backgroundColor: AppColors.criticalRed,
      );

  factory AlertTag.high() => const AlertTag(
        label: 'High',
        backgroundColor: AppColors.highAlertOrange,
      );

  factory AlertTag.medium() => const AlertTag(
        label: 'Medium',
        backgroundColor: AppColors.warningOrange,
      );

  factory AlertTag.low() => const AlertTag(
        label: 'Low',
        backgroundColor: AppColors.safeGreen,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          color: textColor,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}

class InfoTag extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? textColor;

  const InfoTag({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.backgroundPrimary,
        borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
        border: Border.all(color: AppColors.border.withOpacity(0.5)),
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          color: textColor ?? AppColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
