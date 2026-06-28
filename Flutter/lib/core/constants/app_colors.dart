import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFFF28A3D);
  static const Color secondary = Color(0xFFF47067);
  static const Color tertiary = Color(0xFFFF8A80);
  static const Color accent = Color(0xFFFFB357);

  static const Color dark = Color(0xFF1E2430);
  static const Color darkSoft = Color(0xFF2D3444);
  static const Color textPrimary = Color(0xFF202532);
  static const Color textSecondary = Color(0xFF6A7280);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFF8F8FB);
  static const Color border = Color(0xFFE6E8EF);

  static const Color success = Color(0xFF2EAD67);
  static const Color warning = Color(0xFFF0A23B);
  static const Color danger = Color(0xFFE25563);
  static const Color info = Color(0xFF5D80F7);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [
      Color(0xFFF4A64D),
      Color(0xFFF47A5E),
      Color(0xFFF06D77),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient softGradient = LinearGradient(
    colors: [
      Color(0xFFFFF2E2),
      Color(0xFFFFE5E6),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [
      Color(0xFF282F3E),
      Color(0xFF1D2230),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
