import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_container.dart';
import '../../../shared/widgets/app_logo.dart';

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
          runSpacing: 14,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogo(size: 26),
                const SizedBox(width: 8),
                Text(
                  'BriefReady',
                  style: AppTypography.label(color: AppColors.navy).copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: 24,
              children: [
                InkWell(
                  onTap: () => context.go('/app'),
                  child: Text('Projects Workspace',
                      style: AppTypography.supporting()),
                ),
                Text('Client Message → Form → Project Brief',
                    style: AppTypography.supporting()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
