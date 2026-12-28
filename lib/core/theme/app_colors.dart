import 'package:flutter/material.dart';

/// Navy blue and light blue fintech color palette for Fundora.
class AppColors {
  AppColors._();

  // Brand — Navy Blue spectrum
  static const Color navyDeep = Color(0xFF071426);
  static const Color navy = Color(0xFF0B2144);
  static const Color navyMid = Color(0xFF133366);
  static const Color navySoft = Color(0xFF1E498A);

  // Brand — Light Blue / Sky spectrum
  static const Color sky = Color(0xFF38BDF8);
  static const Color skyBright = Color(0xFF7DD3FC);
  static const Color skyTint = Color(0xFFE0F2FE);
  static const Color skyBorder = Color(0xFFBAE6FD);
  static const Color azure = Color(0xFF0284C7);

  // Semantic colors
  static const Color inflow = Color(0xFF10B981);
  static const Color inflowBgLight = Color(0xFFD1FAE5);
  static const Color inflowBgDark = Color(0xFF0D2E25);

  static const Color outflow = Color(0xFFEF4444);
  static const Color outflowBgLight = Color(0xFFFEE2E2);
  static const Color outflowBgDark = Color(0xFF34161A);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningBgLight = Color(0xFFFEF3C7);
  static const Color warningBgDark = Color(0xFF33270C);

  // Neutral surfaces — Light
  static const Color lightBackground = Color(0xFFF2F6FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFE9F0FA);
  static const Color lightBorder = Color(0xFFD8E3F2);
  static const Color lightTextPrimary = Color(0xFF0A1B33);
  static const Color lightTextSecondary = Color(0xFF526581);

  // Neutral surfaces — Dark
  static const Color darkBackground = Color(0xFF061020);
  static const Color darkSurface = Color(0xFF0E1D36);
  static const Color darkSurfaceAlt = Color(0xFF15294A);
  static const Color darkBorder = Color(0xFF1F3861);
  static const Color darkTextPrimary = Color(0xFFF0F6FF);
  static const Color darkTextSecondary = Color(0xFF94A8C7);

  // Gradients
  static const LinearGradient heroCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF091B38),
      Color(0xFF12366B),
      Color(0xFF0284C7),
    ],
    stops: [0.0, 0.58, 1.0],
  );

  static const LinearGradient accentPillGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFF0284C7),
      Color(0xFF38BDF8),
    ],
  );

  static const LinearGradient lightBlueCardTint = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFEAF6FF),
      Color(0xFFD8EEFF),
    ],
  );
}
