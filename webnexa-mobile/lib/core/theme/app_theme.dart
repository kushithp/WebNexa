import 'package:flutter/material.dart';

class AppTheme {
  static ColorScheme lightScheme() {
    return ColorScheme.light(
      primary: Color(0xFF101D36), // Midnight Navy
      secondary: Color(0xFF4263EB), // Electric Blue
      tertiary: Color(0xFFA5B4FC), // Soft Indigo
      surface: Color(0xFFF5F7FB), // Cloud White
      error: Color(0xFFCF6679),
      onPrimary: Color(0xFFFFFFFF),
      onSecondary: Color(0xFFFFFFFF),
      onSurface: Color(0xFF1E293B),
      onError: Color(0xFFFFFFFF),
      brightness: Brightness.light,
    );
  }

  static ColorScheme darkScheme() {
    return ColorScheme.dark(
      primary: Color(0xFF101D36), // Midnight Navy
      secondary: Color(0xFF4263EB), // Electric Blue
      tertiary: Color(0xFFA5B4FC), // Soft Indigo
      surface: Color(0xFF1E293B),
      error: Color(0xFFCF6679),
      onPrimary: Color(0xFFFFFFFF),
      onSecondary: Color(0xFFFFFFFF),
      onSurface: Color(0xFFF5F7FB),
      onError: Color(0xFFFFFFFF),
      brightness: Brightness.dark,
    );
  }
}