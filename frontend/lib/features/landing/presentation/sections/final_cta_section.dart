import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_container.dart';
import '../../../shared/widgets/primary_button.dart';

class FinalCtaSection extends StatelessWidget {
  const FinalCtaSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, isMobile, isTablet, isDesktop) {
        return Container(
          decoration: const BoxDecoration(gradient: AppColors.heroGradient),
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? 56 : 84,
          ),
          child: AppContainer(
            child: Column(
              children: [
                Text(
                  'Start your next project with clarity.',
                  style: AppTypography.sectionHeading(isMobile: isMobile)
                      .copyWith(color: AppColors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                Text(
                  'Turn the conversation into a brief you can actually work with.',
                  style: AppTypography.body(
                    color: AppColors.white.withValues(alpha: 0.92),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: 'Analyze a client request',
                  icon: Icons.arrow_forward_rounded,
                  isLight: true,
                  onPressed: () => context.go('/app'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
