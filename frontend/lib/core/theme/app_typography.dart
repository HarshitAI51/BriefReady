import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static TextStyle heroHeadline({bool isMobile = false}) => GoogleFonts.manrope(
        fontSize: isMobile ? 36 : 56,
        fontWeight: FontWeight.w700,
        height: 1.12,
        letterSpacing: -0.02 * (isMobile ? 36 : 56),
        color: AppColors.white,
      );

  static TextStyle sectionHeading({bool isMobile = false}) => GoogleFonts.manrope(
        fontSize: isMobile ? 28 : 38,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
        color: AppColors.navy,
      );

  static TextStyle cardHeading() => GoogleFonts.manrope(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: AppColors.navy,
      );

  static TextStyle body({Color color = AppColors.navy}) => GoogleFonts.manrope(
        fontSize: 15.5,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: color,
      );

  static TextStyle supporting({Color color = AppColors.secondaryText}) =>
      GoogleFonts.manrope(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: color,
      );

  static TextStyle label({Color color = AppColors.navy}) => GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: color,
      );
}
