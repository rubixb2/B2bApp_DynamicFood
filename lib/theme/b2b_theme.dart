import 'package:flutter/material.dart';

class B2BTheme {
  // Private constructor to prevent instantiation
  B2BTheme._();

  // ==================== Color Palette ====================
  static const _primaryColor = Color(0xFF5E35B1);  // Deep Purple
  static const _secondaryColor = Color(0xFF7E57C2);  // Light Purple
  static const _accentColor = Color(0xFF26A69A);  // Teal
  static const _errorColor = Color(0xFFEF5350);  // Red
  static const _successColor = Color(0xFF66BB6A);  // Green
  static const _warningColor = Color(0xFFFFA726);  // Orange
  static const _infoColor = Color(0xFF42A5F5);  // Blue

  // Text Colors
  static const _textPrimary = Color(0xFF212121);  // Dark Gray
  static const _textSecondary = Color(0xFF757575);  // Medium Gray
  static const _textHint = Color(0xFFBDBDBD);  // Light Gray

  // Background Colors
  static const _background = Color(0xFFFAFAFA);  // Very Light Gray
  static const _surface = Color(0xFFFFFFFF);  // White

  // Border Colors
  static const _borderLight = Color(0xFFE0E0E0);
  static const _borderDark = Color(0xFFBDBDBD);

  // ==================== Text Styles ====================
  static const _textTheme = TextTheme(
    displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: _textPrimary),
    displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: _textPrimary),
    displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: _textPrimary),

    headlineMedium: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: _textPrimary),
    headlineSmall: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: _textPrimary),

    titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: _textPrimary),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _textPrimary),
    titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _textPrimary),

    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.normal, color: _textPrimary),
    bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: _textPrimary),
    bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: _textSecondary),

    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.5),
    labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5),
    labelSmall: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.5),
  );

  // ==================== Button Styles ====================
  static final ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: _primaryColor,
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
    elevation: 0,
  );

  static final ButtonStyle secondaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: _surface,
    foregroundColor: _primaryColor,
    side: const BorderSide(color: _primaryColor, width: 1),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
    elevation: 0,
  );

  static final ButtonStyle textButtonStyle = TextButton.styleFrom(
    foregroundColor: _primaryColor,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
  );

  // ==================== Card Theme ====================
  static final cardTheme = ThemeData.light().cardTheme.copyWith(
    elevation: 1,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: _borderLight, width: 1),
    ),
    margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
    color: _surface,
    clipBehavior: Clip.antiAlias,
  );

  // ==================== Input Decoration ====================
  static InputDecorationTheme inputDecorationTheme = InputDecorationTheme(
    filled: true,
    fillColor: _surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: _borderLight),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: _borderLight),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: _primaryColor, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: _errorColor),
    ),
    labelStyle: _textTheme.bodyMedium?.copyWith(color: _textSecondary),
    hintStyle: _textTheme.bodyMedium?.copyWith(color: _textHint),
  );

  // ==================== App Theme ====================
  static ThemeData get lightTheme {
    final baseTheme = ThemeData.light();
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: _primaryColor,
        secondary: _secondaryColor,
        error: _errorColor,
        background: _background,
        surface: _surface,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onError: Colors.white,
        onBackground: _textPrimary,
        onSurface: _textPrimary,
      ),
      textTheme: _textTheme,
      cardTheme: cardTheme,
      inputDecorationTheme: inputDecorationTheme,
      elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButtonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(style: secondaryButtonStyle),
      textButtonTheme: TextButtonThemeData(style: textButtonStyle),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: _surface,
        foregroundColor: _textPrimary,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: _textPrimary,
        ),
      ),
      scaffoldBackgroundColor: _background,
      dividerTheme: const DividerThemeData(
        color: _borderLight,
        thickness: 1,
        space: 1,
      ),
    );
  }

  // ==================== Helper Methods ====================
  static TextStyle? getTextStyle(TextStyle? style, {double? size, FontWeight? weight, Color? color}) {
    return style?.copyWith(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  static BoxDecoration getCardDecoration({Color? color, double borderRadius = 12}) {
    return BoxDecoration(
      color: color ?? _surface,
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
      border: Border.all(color: _borderLight, width: 1),
    );
  }

  static BoxDecoration getContainerDecoration({
    Color? color,
    double borderRadius = 8,
    bool hasShadow = false,
    Border? border,
  }) {
    return BoxDecoration(
      color: color ?? _surface,
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: hasShadow
          ? [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ]
          : null,
      border: border ?? Border.all(color: _borderLight, width: 1),
    );
  }
}
