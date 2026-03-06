import 'package:flutter/material.dart';

/// Design tokens extracted from Stitch project (ID: 7040521486836523910)
/// Primary: #1C74E9 | Mode: Light | Saturation: 2
class AppColors {
  AppColors._();

  // ─── Primary Brand ───────────────────────────────────────────────────────
  static const Color primary = Color(0xFF1C74E9);
  static const Color primaryLight = Color(0xFF4E94F0);
  static const Color primaryDark = Color(0xFF1458B8);
  static const Color primaryContainer = Color(0xFFD6E8FF);
  static const Color onPrimary = Colors.white;

  // ─── Secondary ───────────────────────────────────────────────────────────
  static const Color secondary = Color(0xFF0D47A1);
  static const Color secondaryContainer = Color(0xFFBBDEFB);
  static const Color onSecondary = Colors.white;

  // ─── Status Colors ────────────────────────────────────────────────────────
  static const Color success = Color(0xFF2E7D32);
  static const Color successLight = Color(0xFF4CAF50);
  static const Color successContainer = Color(0xFFE8F5E9);
  static const Color onSuccess = Colors.white;

  static const Color warning = Color(0xFFE65100);
  static const Color warningLight = Color(0xFFFF9800);
  static const Color warningContainer = Color(0xFFFFF3E0);

  static const Color error = Color(0xFFB00020);
  static const Color errorLight = Color(0xFFCF6679);
  static const Color errorContainer = Color(0xFFFFDAD6);

  // ─── Online / Offline ─────────────────────────────────────────────────────
  static const Color online = Color(0xFF2E7D32);
  static const Color offline = Color(0xFF757575);

  // ─── Delivery Status Colors ───────────────────────────────────────────────
  static const Color statusPending = Color(0xFFE65100);
  static const Color statusAccepted = Color(0xFF1C74E9);
  static const Color statusPickup = Color(0xFF7B1FA2);
  static const Color statusDelivering = Color(0xFF00838F);
  static const Color statusCompleted = Color(0xFF2E7D32);

  // ─── Neutral / Surface ───────────────────────────────────────────────────
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Colors.white;
  static const Color surfaceVariant = Color(0xFFEEF2F7);
  static const Color outline = Color(0xFFDDE3EE);
  static const Color outlineVariant = Color(0xFFEEF2F7);

  // ─── Text ─────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF0D1117);
  static const Color textSecondary = Color(0xFF4A5568);
  static const Color textTertiary = Color(0xFF718096);
  static const Color textDisabled = Color(0xFFBEC8D9);
  static const Color textOnPrimary = Colors.white;

  // ─── Gold Tier ─────────────────────────────────────────────────────────────
  static const Color goldTier = Color(0xFFFFAB00);
  static const Color goldTierLight = Color(0xFFFFF3E0);

  // ─── Shadow ───────────────────────────────────────────────────────────────
  static const Color shadow = Color(0x0A000000);
  static const Color shadowMedium = Color(0x14000000); // ~0.08 opacity
}
