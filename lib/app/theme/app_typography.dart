import 'package:flutter/material.dart';
import 'package:localfixers/app/theme/app_colors.dart';

class AppTypography {
  AppTypography._();

  static const TextStyle pageTitle = TextStyle(
    fontSize: 30,
    color: AppColors.navy,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 20,
    color: AppColors.navy,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle eyebrow = TextStyle(
    color: AppColors.green,
    fontWeight: FontWeight.bold,
    fontSize: 12,
    letterSpacing: 0.8,
  );

  static TextStyle subtitle = TextStyle(
    fontSize: 15,
    color: Colors.grey[700],
  );
}
