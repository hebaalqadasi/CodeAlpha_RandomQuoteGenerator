import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_fonts.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      brightness: Brightness.light,

      scaffoldBackgroundColor: AppColors.background,

      fontFamily: AppFonts.lora,

      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.paper,
        onPrimary: AppColors.white,
      ),

      textTheme: const TextTheme(
        // Quote text
        headlineMedium: TextStyle(
          fontFamily: AppFonts.cormorant,
          fontSize: 34,
          fontWeight: FontWeight.w600,
          fontVariations: [
            FontVariation('wght', 600),
          ],
          color: AppColors.textPrimary,
          height: 1.25,
          letterSpacing: 0.1,
        ),

        // Welcome message
        titleLarge: TextStyle(
          fontFamily: AppFonts.cormorant,
          fontSize: 29,
          fontWeight: FontWeight.w600,
          fontStyle: FontStyle.italic,
          fontVariations: [
            FontVariation('wght', 600),
          ],
          color: AppColors.textPrimary,
          height: 1.3,
          letterSpacing: 0.2,
        ),

        // Author name
        titleMedium: TextStyle(
          fontFamily: AppFonts.lora,
          fontSize: 19,
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.w400,
          color: AppColors.textPrimary,
          height: 1.4,
        ),

        // Main button
        labelLarge: TextStyle(
          fontFamily: AppFonts.lora,
          fontSize: 20,
          fontWeight: FontWeight.w500,
          fontVariations: [
            FontVariation('wght', 500),
          ],
          color: AppColors.white,
          letterSpacing: 0.2,
          height: 1.3,
        ),

        // General text
        bodyLarge: TextStyle(
          fontFamily: AppFonts.lora,
          fontSize: 18,
          fontWeight: FontWeight.w400,
          color: AppColors.textPrimary,
          height: 1.5,
        ),

        bodyMedium: TextStyle(
          fontFamily: AppFonts.lora,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
          height: 1.5,
        ),
      ),
    );
  }
}