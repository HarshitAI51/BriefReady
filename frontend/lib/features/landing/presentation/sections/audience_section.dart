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
      color: AppColors.canvas,
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: AppContainer(
        child: Column(
          children: [
            Text(
              'Built for people who work with clients.',
              style: AppTypography.cardHeading().copyWith(fontSize: 22),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 14,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                for (final role in roles)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.white,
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
