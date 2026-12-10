import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary colors
  static const Color navy = Color(0xFF172B4D);
  static const Color blue = Color(0xFF356AE6);
  static const Color canvas = Color(0xFFF7F9FC);
  static const Color white = Color(0xFFFFFFFF);

  // Supporting colors
  static const Color border = Color(0xFFE7ECF3);
  static const Color secondaryText = Color(0xFF718096);
  static const Color lightBlue = Color(0xFFEAF2FF);

  // Status colors
  static const Color confirmed = Color(0xFF16865D);
  static const Color confirmedBg = Color(0xFFE8F5EF);
  static const Color unclear = Color(0xFFC58A22);
  static const Color unclearBg = Color(0xFFFEF5E7);
  static const Color missing = Color(0xFFD14F4F);
  static const Color missingBg = Color(0xFFFDECEC);

  // Hero & Final CTA gradient only
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF9BCBFF),
      Color(0xFF4D96F5),
      Color(0xFF2866D9),
    ],
  );
}
