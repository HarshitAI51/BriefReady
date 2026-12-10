import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_typography.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isLight = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isLight;

  @override
  Widget build(BuildContext context) {
    final bgColor = isLight ? AppColors.white : AppColors.blue;
    final fgColor = isLight ? AppColors.navy : AppColors.white;

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        foregroundColor: fgColor,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading) ...[
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: fgColor,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Text(
            label,
            style: AppTypography.label(color: fgColor).copyWith(fontSize: 14),
          ),
          if (!isLoading && icon != null) ...[
            const SizedBox(width: 8),
            Icon(icon, size: 17, color: fgColor),
          ],
        ],
      ),
    );
  }
}
