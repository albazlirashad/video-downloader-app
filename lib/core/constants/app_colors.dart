import 'package:flutter/material.dart';

class AppColors {
  static const gradientStart = Color(0xFF667EEA);
  static const gradientEnd = Color(0xFF764BA2);
  
  static const background = Color(0xFF1A1A2E);
  static const surface = Color(0xFF16213E);
  static const cardBackground = Color(0xFF0F3460);
  
  static const textPrimary = Colors.white;
  static const textSecondary = Color(0xFFB0B0B0);
  static const accent = Color(0xFF00D9FF);
  
  static const youtubeRed = Color(0xFFFF0000);
  static const tiktokPink = Color(0xFFFF0050);
  static const instagramGradient1 = Color(0xFFFFD700);
  static const instagramGradient2 = Color(0xFFFF6B6B);
  static const instagramGradient3 = Color(0xFFE1306C);
  
  static const success = Color(0xFF00C853);
  static const warning = Color(0xFFFFAB00);
  static const error = Color(0xFFFF5252);
  
  static LinearGradient get primaryGradient => const LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static LinearGradient get cardGradient => LinearGradient(
    colors: [
      cardBackground.withOpacity(0.8),
      surface.withOpacity(0.9),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static LinearGradient get buttonGradient => const LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
