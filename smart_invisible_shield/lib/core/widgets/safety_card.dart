import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class SafetyCard extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;
  final BorderSide? borderSide;
  final VoidCallback? onTap;
  final double? borderRadius;

  const SafetyCard({
    super.key,
    required this.child,
    this.backgroundColor,
    this.padding,
    this.borderSide,
    this.onTap,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor ?? AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(borderRadius ?? AppSpacing.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius ?? AppSpacing.cardRadius),
        child: Container(
          padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius ?? AppSpacing.cardRadius),
            border: Border.all(
              color: borderSide?.color ?? AppColors.border.withOpacity(0.5),
              width: borderSide?.width ?? 0.5,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
