import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import 'app_card.dart';
import 'primary_button.dart';

class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: AppCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, size: 36, color: AppColors.missing),
              const SizedBox(height: 14),
              Text('Analysis could not be completed', style: AppTypography.cardHeading()),
              const SizedBox(height: 8),
              Text(message, style: AppTypography.supporting(), textAlign: TextAlign.center),
              if (onRetry != null) ...[
                const SizedBox(height: 20),
                PrimaryButton(label: 'Back to Workspace', onPressed: onRetry),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
