import 'package:flutter/material.dart';

/// Impy color palette. Light + dark, neon accents.
abstract final class AppColors {
  // Light
  static const lightBackground = Color(0xFFF8FAFC);
  static const lightSurface = Colors.white;

  // Dark
  static const darkBackground = Color(0xFF09090B);
  static const darkSurface = Color(0xFF18181B);
  static const darkText = Color(0xFFF8FAFC);

  // Brand
  static const primaryLight = Color(0xFF6366F1);
  static const accentLight = Color(0xFF8B5CF6);
  static const primaryDark = Color(0xFF818CF8);
  static const accentDark = Color(0xFFA78BFA);

  // Semantic
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFEF4444);

  // Gradients
  static const heroGradient = [Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFFEC4899)];
  static const imposterGradient = [Color(0xFFEF4444), Color(0xFFF97316)];
  static const crewGradient = [Color(0xFF22C55E), Color(0xFF14B8A6)];
}
