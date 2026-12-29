import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      brightness: Brightness.light,

      scaffoldBackgroundColor: AppColors.background,

      fontFamily: 'serif',

      colorScheme:
          ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            brightness: Brightness.light,
          ).copyWith(
            primary: AppColors.primary,
            secondary: AppColors.secondary,
            surface: AppColors.paper,
            onPrimary: AppColors.white,
          ),

      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
          height: 1.3,
        ),

        titleLarge: TextStyle(
          fontSize: 24,
          fontStyle: FontStyle.italic,
          color: AppColors.textPrimary,
        ),

        bodyLarge: TextStyle(
          fontSize: 20,
          color: AppColors.textPrimary,
          height: 1.5,
        ),

        bodyMedium: TextStyle(fontSize: 16, color: AppColors.textSecondary),
      ),
    );
  }
}
