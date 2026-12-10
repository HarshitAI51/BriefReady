import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_container.dart';

class AudienceSection extends StatelessWidget {
  const AudienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    const roles = [
      ('Freelancers', Icons.person_outline_rounded),
      ('Developers', Icons.code_rounded),
      ('Designers', Icons.palette_outlined),
      ('Small agencies', Icons.groups_outlined),
    ];

    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: AppContainer(
        child: Column(
          children: [
            Text(
              'Built for the people behind projects',
              style: AppTypography.supporting().copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                for (final role in roles)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                    decoration: BoxDecoration(
                      color: AppColors.canvas,
                      borderRadius: AppRadius.pillRadius,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(role.$2, size: 17, color: AppColors.blue),
                        const SizedBox(width: 8),
                        Text(
                          role.$1,
                          style: AppTypography.label(color: AppColors.navy)
                              .copyWith(fontSize: 13.5),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
