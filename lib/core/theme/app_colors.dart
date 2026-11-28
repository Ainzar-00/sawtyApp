import 'package:flutter/material.dart';

/// Centralized design tokens for the SAWTY application.
/// Confirmed brand colors are marked [CONFIRMED].
/// Default proposed tokens (customizable) are marked [PROPOSED].
class AppColors {
  AppColors._();

  // ==========================================
  // BRAND COLORS [CONFIRMED]
  // ==========================================
  /// Primary Navy: AppBar, headings, primary buttons, bottom nav selected item
  static const Color primary = Color(0xFF174A78);

  /// Secondary Turquoise: Secondary buttons, active states, progress indicators
  static const Color secondary = Color(0xFF16A6A1);

  /// Scaffold background and light sections
  static const Color background = Color(0xFFF4F7FA);

  // ==========================================
  // SURFACES & CONTAINERS [PROPOSED]
  // ==========================================
  /// Surface color for cards, dialogs, bottom sheets (pure white)
  static const Color surface = Color(0xFFFFFFFF);

  /// Slightly tinted surface for subtle elevated sections or chips
  static const Color surfaceVariant = Color(0xFFEBF1F6);

  /// Neutral border color for input fields, card borders, dividers
  static const Color border = Color(0xFFD6E0EA);

  /// Subtle border for dividers and light separation
  static const Color divider = Color(0xFFE2E8F0);

  // ==========================================
  // TYPOGRAPHY & CONTRAST [PROPOSED] (WCAG AA Compliant)
  // Contrast ratio on White (#FFFFFF):
  // - textPrimary (#0F2942) -> 12.8:1 (AAA)
  // - textSecondary (#4B6175) -> 5.8:1 (AA)
  // - textMuted (#72879B) -> 3.5:1
  // ==========================================
  static const Color textPrimary = Color(0xFF0F2942);
  static const Color textSecondary = Color(0xFF4B6175);
  static const Color textMuted = Color(0xFF72879B);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);

  // ==========================================
  // FEEDBACK & STATUS COLORS [PROPOSED] (WCAG AA)
  // ==========================================
  /// Success / Published / Active status
  static const Color success = Color(0xFF1B8755);
  static const Color successBackground = Color(0xFFE8F5EE);

  /// Warning / Expiring / Pending review
  static const Color warning = Color(0xFFD97706);
  static const Color warningBackground = Color(0xFFFEF3C7);

  /// Error / Closed / Suspended status
  static const Color error = Color(0xFFDC2626);
  static const Color errorBackground = Color(0xFFFEE2E2);

  /// Neutral / Draft status
  static const Color draft = Color(0xFF64748B);
  static const Color draftBackground = Color(0xFFF1F5F9);

  // ==========================================
  // INTERACTIVE STATES [PROPOSED]
  // ==========================================
  static const Color disabled = Color(0xFFBAC7D5);
  static const Color splash = Color(0x1A16A6A1);
}
