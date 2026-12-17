import 'package:flutter/material.dart';
import 'colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => _buildTheme(false);

  static ThemeData get darkTheme => _buildTheme(true);

  static ThemeData _buildTheme(bool isDark) {
    // ==========================================
    // THEME COLORS
    // ==========================================

    final Brightness brightness = isDark ? Brightness.dark : Brightness.light;

    final Color background = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;

    final Color surface = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;

    final Color textColor = isDark ? AppColors.darkText : AppColors.lightText;

    final Color mutedText = isDark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;

    final Color borderColor = isDark
        ? AppColors.darkBorder
        : AppColors.lightBorder;

    final Color dividerColor = isDark
        ? AppColors.darkDivider
        : AppColors.lightDivider;

    final Color softPrimary = isDark
        ? AppColors.darkBorder
        : AppColors.primarySoft;

    // Lighter blue for readable accent text on dark surfaces.
    final Color accentColor = isDark
        ? AppColors.primaryLight
        : AppColors.primaryColor;

    // ==========================================
    // COLOR SCHEME
    // ==========================================

    final ColorScheme colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primaryColor,
          brightness: brightness,
        ).copyWith(
          primary: AppColors.primaryColor,
          onPrimary: Colors.white,

          primaryContainer: softPrimary,
          onPrimaryContainer: isDark
              ? AppColors.darkText
              : AppColors.primaryDark,

          secondary: isDark ? AppColors.primaryLight : AppColors.primaryDark,

          onSecondary: Colors.white,

          surface: surface,
          onSurface: textColor,

          outline: borderColor,
          outlineVariant: dividerColor,

          error: AppColors.errorColor,
          onError: Colors.white,
        );

    final ThemeData baseTheme = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
    );

    // ==========================================
    // MAIN THEME
    // ==========================================

    return baseTheme.copyWith(
      primaryColor: AppColors.primaryColor,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      cardColor: surface,
      dividerColor: dividerColor,
      splashColor: AppColors.primaryColor.withOpacity(0.08),
      highlightColor: Colors.transparent,

      // ==========================================
      // TYPOGRAPHY
      // ==========================================
      textTheme: baseTheme.textTheme.apply(
        bodyColor: textColor,
        displayColor: textColor,
      ),

      primaryTextTheme: baseTheme.primaryTextTheme.apply(
        bodyColor: textColor,
        displayColor: textColor,
      ),

      // ==========================================
      // ICONS
      // ==========================================
      iconTheme: IconThemeData(color: textColor, size: 22),

      primaryIconTheme: IconThemeData(color: textColor, size: 22),

      // ==========================================
      // APP BAR
      // ==========================================
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: textColor, size: 22),
        actionsIconTheme: IconThemeData(color: textColor, size: 22),
        titleTextStyle: TextStyle(
          color: textColor,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),

      // ==========================================
      // INPUT FIELDS
      // ==========================================
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),

        hintStyle: TextStyle(color: mutedText, fontSize: 14),

        labelStyle: TextStyle(color: mutedText, fontSize: 14),

        floatingLabelStyle: TextStyle(
          color: accentColor,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),

        prefixIconColor: mutedText,
        suffixIconColor: mutedText,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accentColor, width: 1.5),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.errorColor),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.errorColor, width: 1.5),
        ),
      ),

      // ==========================================
      // ELEVATED BUTTON
      // ==========================================
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: borderColor,
          disabledForegroundColor: mutedText,
          elevation: 0,

          minimumSize: const Size(0, 48),

          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),

          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      // ==========================================
      // FILLED BUTTON
      // ==========================================
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),

          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),

          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      // ==========================================
      // OUTLINED BUTTON
      // ==========================================
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accentColor,
          minimumSize: const Size(0, 48),

          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),

          side: BorderSide(color: borderColor),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),

          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      // ==========================================
      // TEXT BUTTON
      // ==========================================
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentColor,

          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      // ==========================================
      // BOTTOM NAVIGATION BAR
      // ==========================================
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        backgroundColor: surface,

        selectedItemColor: accentColor,
        unselectedItemColor: mutedText,

        elevation: 0,

        selectedIconTheme: const IconThemeData(size: 24),

        unselectedIconTheme: const IconThemeData(size: 22),

        selectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),

        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
      ),

      // ==========================================
      // MATERIAL 3 NAVIGATION BAR
      // ==========================================
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: softPrimary,
        elevation: 0,
        height: 70,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),

      // ==========================================
      // LIST TILE
      // ==========================================
      listTileTheme: ListTileThemeData(
        iconColor: mutedText,
        textColor: textColor,
        selectedColor: accentColor,
        selectedTileColor: softPrimary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),

      // ==========================================
      // DIVIDERS
      // ==========================================
      dividerTheme: DividerThemeData(
        color: dividerColor,
        thickness: 1,
        space: 1,
      ),

      // ==========================================
      // FLOATING ACTION BUTTON
      // ==========================================
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: CircleBorder(),
      ),

      // ==========================================
      // PROGRESS INDICATORS
      // ==========================================
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primaryColor,
        linearTrackColor: AppColors.primarySoft,
      ),

      // ==========================================
      // BOTTOM SHEET
      // ==========================================
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),

      // ==========================================
      // SNACKBAR
      // ==========================================
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? AppColors.darkBorder : AppColors.darkSurface,

        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),

        behavior: SnackBarBehavior.floating,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
