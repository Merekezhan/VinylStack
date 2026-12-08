import 'package:flutter/material.dart';

abstract final class AppTypography {
  static TextTheme build(Color foreground) {
    return TextTheme(
      displayLarge: _heading(48, foreground),
      displayMedium: _heading(40, foreground),
      displaySmall: _heading(34, foreground),

      headlineLarge: _heading(32, foreground),
      headlineMedium: _heading(28, foreground),
      headlineSmall: _heading(24, foreground),

      titleLarge: _heading(22, foreground),

      titleMedium: _body(16, foreground, FontWeight.w600),

      titleSmall: _body(14, foreground, FontWeight.w600),

      bodyLarge: _body(16, foreground),
      bodyMedium: _body(14, foreground),
      bodySmall: _body(12, foreground),

      labelLarge: _body(14, foreground, FontWeight.w600),

      labelMedium: _body(12, foreground, FontWeight.w500),

      labelSmall: _body(11, foreground, FontWeight.w500),
    );
  }

  static TextStyle _heading(double size, Color color) {
    return TextStyle(
      fontFamily: 'PlayfairDisplay',
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color,
      height: 1.2,
    );
  }

  static TextStyle _body(
    double size,
    Color color, [
    FontWeight weight = FontWeight.w400,
  ]) {
    return TextStyle(
      fontFamily: 'Inter',
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.5,
    );
  }
}
