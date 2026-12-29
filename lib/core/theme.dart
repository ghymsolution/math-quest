import 'package:flutter/material.dart';

/// ألوان الهوية: بحر، رمل، وكنز.
class AppColors {
  static const sea = Color(0xFF0B5C73);
  static const lagoon = Color(0xFF7FD1C7);
  static const sand = Color(0xFFFFF4D6);
  static const treasure = Color(0xFFFFB627);
  static const ink = Color(0xFF12343B);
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
