import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Palette
  static const Color primary = Color(0xFF7C3AED);
  static const Color primaryLight = Color(0xFF9D5CF6);
  static const Color primaryDark = Color(0xFF5B21B6);

  static const Color secondary = Color(0xFF2563EB);
  static const Color secondaryLight = Color(0xFF3B82F6);
  static const Color secondaryDark = Color(0xFF1D4ED8);

  static const Color accent = Color(0xFF06B6D4);
  static const Color accentLight = Color(0xFF22D3EE);

  // Background
  static const Color background = Color(0xFF0F0F1A);
  static const Color backgroundSecondary = Color(0xFF13131F);
  static const Color surface = Color(0xFF1A1A2E);
  static const Color surfaceVariant = Color(0xFF16213E);
  static const Color glassBg = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);

  // Text
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF475569);
  static const Color textHint = Color(0xFF334155);

  // Status
  static const Color success = Color(0xFF22C55E);
  static const Color successBg = Color(0x1A22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color errorBg = Color(0x1AEF4444);
  static const Color warning = Color(0xFFEAB308);
  static const Color warningBg = Color(0x1AEAB308);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoBg = Color(0x1A3B82F6);

  // Track Changes
  static const Color trackAdded = Color(0xFF22C55E);
  static const Color trackAddedBg = Color(0x2022C55E);
  static const Color trackRemoved = Color(0xFFEF4444);
  static const Color trackRemovedBg = Color(0x20EF4444);
  static const Color trackPending = Color(0xFFEAB308);
  static const Color trackPendingBg = Color(0x20EAB308);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFF0F0F1A), Color(0xFF16213E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Divider
  static const Color divider = Color(0xFF1E293B);

  // Shadow
  static const Color shadow = Color(0x40000000);
  static const Color glowPurple = Color(0x407C3AED);
  static const Color glowBlue = Color(0x402563EB);
}
