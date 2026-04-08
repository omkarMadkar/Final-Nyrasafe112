import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Brand Colors (from design reference)
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color primaryGreenLight = Color(0xFF4CAF50);
  static const Color primaryGreenSurface = Color(0xFFE8F5E9);
  static const Color primaryGreenDark = Color(0xFF1B5E20);

  // Safety Status Colors
  static const Color safeGreen = Color(0xFF4CAF50);
  static const Color warningOrange = Color(0xFFFF9800);
  static const Color criticalRed = Color(0xFFE53935);
  static const Color highAlertOrange = Color(0xFFFF6D00);

  // Feature Colors
  static const Color communityPurple = Color(0xFF9C27B0);
  static const Color communityPurpleLight = Color(0xFFF3E5F5);
  static const Color navigateGreen = Color(0xFF2E7D32);
  static const Color checkInCoral = Color(0xFFEF5350);
  static const Color checkInCoralLight = Color(0xFFFFEBEE);
  static const Color routeBlue = Color(0xFF1565C0);
  static const Color routeBlueLight = Color(0xFFE3F2FD);

  // Alert Card Backgrounds
  static const Color alertCardOrange = Color(0xFFFFF3E0);
  static const Color alertCardRed = Color(0xFFFFEBEE);
  static const Color alertCardGreen = Color(0xFFE8F5E9);

  // Neutral Colors
  static const Color backgroundPrimary = Color(0xFFF5F5F5);
  static const Color backgroundSecondary = Color(0xFFFFFFFF);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color divider = Color(0xFFE5E7EB);
  static const Color border = Color(0xFFE0E0E0);

  // Star Rating
  static const Color starGold = Color(0xFFFFB300);

  // Dark Mode
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkCard = Color(0xFF2C2C2C);
  static const Color darkTextPrimary = Color(0xFFE0E0E0);
  static const Color darkTextSecondary = Color(0xFF9E9E9E);

  // Gradient for header
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2E7D32), Color(0xFF388E3C)],
  );

  // Active Alerts header gradient
  static const LinearGradient alertsHeaderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
  );
}
