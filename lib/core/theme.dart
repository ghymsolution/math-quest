import 'package:flutter/material.dart';

/// ألوان الهوية: بحر، رمل، وكنز.
class AppColors {
  static const sea = Color(0xFF1E88E5);
  static const lagoon = Color(0xFFE3F2FD);
  static const sand = Color(0xFFF7F9FC);
  static const treasure = Color(0xFFFFA726);
  static const ink = Color(0xFF1E293B);
  
  static const primaryBlue = Color(0xFF1E88E5);
  static const tealButton = Color(0xFF00897B);
  static const disabledButton = Color(0xFFE0E0E0);
  static const disabledText = Color(0xFF9E9E9E);
}

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      fontFamily: 'Cairo',
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.sea,
        primary: AppColors.sea,
        surface: AppColors.sand,
        onSurface: AppColors.ink,
      ),
      scaffoldBackgroundColor: AppColors.sand,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.sea,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
    );
