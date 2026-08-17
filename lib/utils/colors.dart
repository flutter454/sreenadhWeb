// lib/utils/colors.dart
// Centralized color constants for the portfolio theme

import 'package:flutter/material.dart';

/// App-wide color palette — Modern Dark UI
class AppColors {
  AppColors._();

  // ── Background ──────────────────────────────────────────────
  // New premium dark palette
  static const Color backgroundTop    = Color(0xFF080511);
  static const Color backgroundCenter = Color(0xFF1A1235);
  static const Color backgroundBottom = Color(0xFF05030B);
  static const Color backgroundEdge   = Color(0xFF020106);

  // Retain legacy names for safety (they will reference the gradient)
  static const Color background    = backgroundTop;
  static const Color cardBg        = backgroundCenter;
  static const Color sectionBg     = backgroundBottom;

  // Glow colors
  static const Color centralGlow   = Color(0xFF3D1F75); // Purple glow (opacity applied in widget)
  static const Color cornerGlow    = Color(0xFF3D1F75);

  // ── Brand ───────────────────────────────────────────────────
  static const Color primary       = Color(0xFF00E5FF); // Cyan highlight
  static const Color accent        = Color(0xFF64FFDA); // Teal accent
  static const Color secondary     = Color(0xFF1E1E2E); // Dark panel

  // ── Text ────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFFE2E8F0); // Near-white
  static const Color textSecondary = Color(0xFF94A3B8); // Muted slate
  static const Color textMuted     = Color(0xFF475569); // Faint

  // ── Borders / Dividers ──────────────────────────────────────
  static const Color borderColor   = Color(0xFF334155); // Subtle border
  static const Color glowColor     = Color(0x3300E5FF); // Glow (30% cyan)

  // ── Social Icon Colors ──────────────────────────────────────
  static const Color githubColor   = Color(0xFF94A3B8);
  static const Color linkedinColor = Color(0xFF0A66C2);
  static const Color whatsappColor = Color(0xFF25D366);
  static const Color emailColor    = Color(0xFFEA4335);

  // ── Gradient ────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [backgroundTop, backgroundCenter, backgroundBottom, backgroundEdge],
    stops: [0.0, 0.4, 0.8, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
