import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import 'app_card.dart';

class LoadingState extends StatelessWidget {
  const LoadingState({
    super.key,
    this.title = 'Analyzing client request...',
    this.subtitle = 'Extracting requirements, verifying evidence, and prioritizing clarification questions.',
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: AppCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: AppColors.blue),
              const SizedBox(height: 20),
              Text(title, style: AppTypography.cardHeading(), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(subtitle, style: AppTypography.supporting(), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
