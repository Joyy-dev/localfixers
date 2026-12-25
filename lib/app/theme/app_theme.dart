import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      hintColor: Colors.grey[600],
      iconTheme: const IconThemeData(color: Colors.grey),
      scaffoldBackgroundColor: AppColors.scaffoldBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.appBarBackground,
        foregroundColor: AppColors.deepNavy,
        titleTextStyle: TextStyle(
          fontWeight: FontWeight.bold,
          color: AppColors.deepNavy,
          fontSize: 23,
        ),
        elevation: 1,
      ),
    );
  }
}
