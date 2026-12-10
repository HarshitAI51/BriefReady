import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_typography.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    required this.backgroundColor,
  });

  final String label;
  final Color color;
  final Color backgroundColor;

  factory StatusBadge.confirmed([String label = 'Confirmed']) => StatusBadge(
        label: label,
        color: AppColors.confirmed,
        backgroundColor: AppColors.confirmedBg,
      );

  factory StatusBadge.unclear([String label = 'Unclear']) => StatusBadge(
        label: label,
        color: AppColors.unclear,
        backgroundColor: AppColors.unclearBg,
      );

  factory StatusBadge.missing([String label = 'Missing']) => StatusBadge(
        label: label,
        color: AppColors.missing,
        backgroundColor: AppColors.missingBg,
      );

  factory StatusBadge.neutral(String label) => StatusBadge(
        label: label,
        color: AppColors.blue,
        backgroundColor: AppColors.lightBlue,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.pillRadius,
      ),
      child: Text(
        label,
        style: AppTypography.label(color: color),
      ),
    );
  }
}
