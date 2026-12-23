import 'package:flutter/material.dart';

class AppColors {
  static const ink = Color(0xFF080A0D);
  static const bg = Color(0xFF0B0E12);
  static const surface = Color(0xFF141920);
  static const surfaceHigh = Color(0xFF1B222B);
  static const line = Color(0xFF232B35);
  static const text = Color(0xFFF2F4F7);
  static const muted = Color(0xFF8C97A6);
  static const accent = Color(0xFFFFC24B);
  static const accentDeep = Color(0xFFE9A62B);
  static const tile = Color(0xFFF7F2E7);
  static const tileEdge = Color(0xFFDED6C4);
  static const pip = Color(0xFF15191F);
  static const table = Color(0xFF0E1512);
  static const good = Color(0xFF39D98A);
}

ThemeData buildTheme(String lang) {
  final family = lang == 'ar' ? 'Cairo' : 'Inter';
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.accent,
      secondary: AppColors.good,
      surface: AppColors.surface,
      onPrimary: AppColors.ink,
    ),
    textTheme: base.textTheme.apply(fontFamily: family, bodyColor: AppColors.text, displayColor: AppColors.text),
    fontFamily: family,
  );
}

TextStyle titleStyle(double size, {FontWeight weight = FontWeight.w700, Color? color}) => TextStyle(
      fontFamily: 'Cairo',
      fontSize: size,
      fontWeight: weight,
      color: color ?? AppColors.text,
      height: 1.15,
      letterSpacing: -0.2,
    );

TextStyle latinStyle(double size, {FontWeight weight = FontWeight.w700, Color? color, double spacing = 0}) => TextStyle(
      fontFamily: 'Inter',
      fontSize: size,
      fontWeight: weight,
      color: color ?? AppColors.text,
      letterSpacing: spacing,
    );
