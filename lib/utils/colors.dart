import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ==========================================
  // PRIMARY BRAND COLORS
  // ==========================================

  static const Color primaryColor = Color(0xFF1F5DC1);

  static const Color primaryLight = Color(0xFF4A83E0);
  static const Color primaryDark = Color(0xFF174A9D);

  static const Color primarySoft = Color(0xFFE8F0FF);
  static const Color primaryExtraLight = Color(0xFFF3F7FF);

  // ==========================================
  // LIGHT THEME COLORS
  // ==========================================

  static const Color lightBackground = Color(0xFFF5F8FE);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF172B4D);
  static const Color lightSecondaryText = Color(0xFF71829B);
  static const Color lightBorder = Color(0xFFE1E9F5);
  static const Color lightDivider = Color(0xFFEDF1F7);

  // ==========================================
  // DARK THEME COLORS
  // ==========================================

  static const Color darkBackground = Color(0xFF0B1426);
  static const Color darkSurface = Color(0xFF14213A);
  static const Color darkText = Color(0xFFEAF1FC);
  static const Color darkSecondaryText = Color(0xFFA1B1CB);
  static const Color darkBorder = Color(0xFF2B3C58);
  static const Color darkDivider = Color(0xFF233450);

  // ==========================================
  // STATUS COLORS
  // ==========================================

  static const Color successColor = Color(0xFF16A374);
  static const Color warningColor = Color(0xFFF4A340);
  static const Color errorColor = Color(0xFFE45454);
  static const Color infoColor = Color(0xFF3984E8);

  // ==========================================
  // BLUE ACCENT COLORS
  // ==========================================

  static const Color blueAccent = Color(0xFF3478DB);
  static const Color blueLight = Color(0xFF91B9F5);
  static const Color blueSoft = Color(0xFFDCEAFF);

  // ==========================================
  // LEGACY COLORS
  // Keep existing references working
  // ==========================================

  static const Color greenColor = successColor;
  static const Color fontColor = lightSecondaryText;

  @Deprecated('Use Theme.of(context).colorScheme.primary')
  static const Color primarycolor2 = primaryColor;

  static const Color secondaryColor = primarySoft;
  static const Color listbuilderboxColor = lightSurface;

  // Existing names retained for compatibility
  static const Color afraPayTurquoise = blueAccent;
  static const Color afraPayAccent = primaryLight;
  static const Color afraPayLight = blueLight;
  static const Color afraPayBackground = lightBackground;
}
