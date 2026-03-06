import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typography scale using Inter (from Google Fonts)
/// Matches Stitch design system
class AppTextStyles {
  AppTextStyles._();

  static TextStyle _inter(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.textPrimary,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  // ─── Display ──────────────────────────────────────────────────────────────
  static TextStyle displayLarge = _inter(57, weight: FontWeight.w700, height: 1.12);
  static TextStyle displayMedium = _inter(45, weight: FontWeight.w700, height: 1.16);

  // ─── Headline ─────────────────────────────────────────────────────────────
  static TextStyle headlineLarge = _inter(32, weight: FontWeight.w700, height: 1.25);
  static TextStyle headlineMedium = _inter(28, weight: FontWeight.w600, height: 1.29);
  static TextStyle headlineSmall = _inter(24, weight: FontWeight.w600, height: 1.33);

  // ─── Title ────────────────────────────────────────────────────────────────
  static TextStyle titleLarge = _inter(22, weight: FontWeight.w600, height: 1.27);
  static TextStyle titleMedium = _inter(16, weight: FontWeight.w600, height: 1.5, letterSpacing: 0.15);
  static TextStyle titleSmall = _inter(14, weight: FontWeight.w600, height: 1.43, letterSpacing: 0.1);

  // ─── Body ─────────────────────────────────────────────────────────────────
  static TextStyle bodyLarge = _inter(16, weight: FontWeight.w400, height: 1.5, letterSpacing: 0.15);
  static TextStyle bodyMedium = _inter(14, weight: FontWeight.w400, height: 1.43, letterSpacing: 0.25);
  static TextStyle bodySmall = _inter(12, weight: FontWeight.w400, height: 1.33, letterSpacing: 0.4);

  // ─── Label ────────────────────────────────────────────────────────────────
  static TextStyle labelLarge = _inter(14, weight: FontWeight.w600, height: 1.43, letterSpacing: 0.1);
  static TextStyle labelMedium = _inter(12, weight: FontWeight.w600, height: 1.33, letterSpacing: 0.5);
  static TextStyle labelSmall = _inter(11, weight: FontWeight.w500, height: 1.45, letterSpacing: 0.5);

  // ─── Semantic shortcuts ───────────────────────────────────────────────────
  static TextStyle screenTitle = _inter(20, weight: FontWeight.w700, height: 1.2);
  static TextStyle sectionHeader = _inter(14, weight: FontWeight.w700, letterSpacing: 0.5, color: AppColors.textSecondary);
  static TextStyle priceText = _inter(28, weight: FontWeight.w700, color: AppColors.primary);
  static TextStyle statusBadge = _inter(11, weight: FontWeight.w700, letterSpacing: 0.6);
  static TextStyle buttonText = _inter(16, weight: FontWeight.w600, letterSpacing: 0.5);
  static TextStyle tabLabel = _inter(10, weight: FontWeight.w500, letterSpacing: 0.3);
}
