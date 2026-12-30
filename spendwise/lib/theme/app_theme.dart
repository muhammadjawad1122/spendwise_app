import 'package:flutter/material.dart';

/// All colors come from the SpendWise design file.
/// Teal = brand, green = income, red = expense, orange = budget warning.
class AppColors {
  static const teal = Color(0xFF0F766E);
  static const tealDark = Color(0xFF115E59);
  static const tint = Color(0xFFF0FDFA);
  static const income = Color(0xFF16A34A);
  static const incomeTint = Color(0xFFDCFCE7);
  static const expense = Color(0xFFDC2626);
  static const expenseTint = Color(0xFFFEE2E2);
  static const warning = Color(0xFFEA580C);
  static const warningTint = Color(0xFFFFEDD5);
  static const purple = Color(0xFF7C3AED);
  static const slate = Color(0xFF94A3B8);
  static const ink = Color(0xFF0F172A);
  static const muted = Color(0xFF64748B);
  static const line = Color(0xFFE2E8F0);
  static const background = Color(0xFFF1F5F9);
}

/// Border radius values used across the app.
class AppRadius {
  static const double input = 10;
  static const double button = 12;
  static const double card = 16;
  static const double chip = 20;
}

/// Text hierarchy used across the app.
class AppText {
  static const title = TextStyle(
      fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white);
  static const headerSub = TextStyle(fontSize: 13, color: Colors.white70);
  static const heading = TextStyle(
      fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.ink);
  static const body = TextStyle(fontSize: 15, color: AppColors.ink);
  static const bodyMedium = TextStyle(
      fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.ink);
  static const label = TextStyle(fontSize: 12, color: AppColors.muted);
  static const small = TextStyle(fontSize: 13, color: AppColors.muted);
  static const link = TextStyle(
      fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.teal);
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.teal,
      primary: AppColors.teal,
    ),
    scaffoldBackgroundColor: Colors.white,
  );
}
