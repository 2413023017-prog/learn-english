import 'package:flutter/material.dart';

/// Centralized Color System for LEARN ENGLISH
class AppColors {
  // Brand Primary (Deep Royal Blue)
  static const Color primary = Color(0xFF0F2942);
  static const Color primaryLight = Color(0xFF1E3A8A);
  static const Color primaryDark = Color(0xFF0A1C2E);

  // Brand Secondary (Sky Blue)
  static const Color secondary = Color(0xFF0284C7);
  static const Color secondaryLight = Color(0xFF38BDF8);
  static const Color secondaryDark = Color(0xFF0369A1);

  // Accent & Gamification (Warm Tangerine & Amber)
  static const Color accent = Color(0xFFF59E0B);
  static const Color accentOrange = Color(0xFFF97316);
  static const Color accentLight = Color(0xFFFEF3C7);

  // Feedback Colors
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);

  // Neutral Colors (Light Theme)
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderFocused = Color(0xFF0284C7);

  // Text Colors (Light Theme)
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textLight = Color(0xFFFFFFFF);

  // Dark Theme Palette
  static const Color darkBackground = Color(0xFF0B132B);
  static const Color darkSurface = Color(0xFF1C2541);
  static const Color darkSurfaceVariant = Color(0xFF243054);
  static const Color darkBorder = Color(0xFF3A4B75);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  // CEFR Level Color Badges
  static Color getLevelColor(String level) {
    switch (level.toUpperCase()) {
      case 'A1':
        return const Color(0xFF10B981); // Emerald
      case 'A2':
        return const Color(0xFF06B6D4); // Cyan
      case 'B1':
        return const Color(0xFF3B82F6); // Blue
      case 'B2':
        return const Color(0xFF8B5CF6); // Purple
      case 'C1':
        return const Color(0xFFEC4899); // Pink
      case 'C2':
        return const Color(0xFFF59E0B); // Amber Gold
      default:
        return const Color(0xFF64748B);
    }
  }
}
