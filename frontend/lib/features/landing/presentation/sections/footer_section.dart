import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_container.dart';

class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: AppContainer(
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'BRIEFREADY',
              style: AppTypography.label(color: AppColors.navy).copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
            Wrap(
              spacing: 24,
              children: [
                InkWell(
                  onTap: () => context.go('/app'),
                  child: Text('Workspace', style: AppTypography.supporting()),
                ),
                Text('Evidence-Grounded Analysis', style: AppTypography.supporting()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
