import 'package:material_ui/material_ui.dart';

/// Centralized color palette and gradients for the CSE HUB design system.
///
/// Design direction: Modern university technology ecosystem with
/// dark navy & deep blue primary surfaces accented by purple and cyan.
abstract final class AppColors {
  // Core dark navy surfaces
  static const Color navyDeep = Color(0xFF070D1F);
  static const Color navySurface = Color(0xFF0E1730);
  static const Color navyCard = Color(0xFF152242);
  static const Color navyElevated = Color(0xFF1C2D54);
  static const Color navyBorder = Color(0xFF283C6A);

  // Light mode surfaces
  static const Color lightBackground = Color(0xFFF3F6FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFDCE4F5);

  // Brand primary & accents
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color electricBlue = Color(0xFF3B82F6);
  static const Color accentPurple = Color(0xFF7C3AED);
  static const Color accentViolet = Color(0xFF9333EA);
  static const Color accentCyan = Color(0xFF06B6D4);
  static const Color neonCyan = Color(0xFF22D3EE);

  // Semantic colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);

  // Text colors
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF1D4ED8), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF0F1D45), Color(0xFF1E3A8A), Color(0xFF5B21B6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cyanBlueGradient = LinearGradient(
    colors: [Color(0xFF0284C7), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient purpleCyanGradient = LinearGradient(
    colors: [Color(0xFF6D28D9), Color(0xFF0891B2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
