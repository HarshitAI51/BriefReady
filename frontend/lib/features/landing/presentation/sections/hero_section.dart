import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_container.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../widgets/landing_navbar.dart';
import '../widgets/product_preview.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({
    super.key,
    required this.onNavigateFeatures,
    required this.onNavigateHowItWorks,
    required this.onNavigateEvidence,
  });

  final VoidCallback onNavigateFeatures;
  final VoidCallback onNavigateHowItWorks;
  final VoidCallback onNavigateEvidence;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      child: Column(
        children: [
          LandingNavbar(
            onNavigateFeatures: onNavigateFeatures,
            onNavigateHowItWorks: onNavigateHowItWorks,
            onNavigateEvidence: onNavigateEvidence,
          ),
          ResponsiveBuilder(
            builder: (context, isMobile, isTablet, isDesktop) {
              final copy = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Turn unclear requests into clear projects.',
                    style: AppTypography.heroHeadline(isMobile: isMobile),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Analyze client messages, uncover missing details, and create project-ready briefs before work begins.',
                    style: AppTypography.body(
                      color: AppColors.white.withValues(alpha: 0.92),
                    ).copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Wrap(
                    spacing: 14,
                    runSpacing: 12,
                    children: [
                      PrimaryButton(
                        label: 'Try BriefReady',
                        icon: Icons.arrow_forward_rounded,
                        isLight: true,
                        onPressed: () => context.go('/app'),
                      ),
                      SecondaryButton(
                        label: 'See how it works',
                        onDark: true,
                        onPressed: onNavigateHowItWorks,
                      ),
                    ],
                  ),
                ],
              );

              return Padding(
                padding: EdgeInsets.only(
                  top: isMobile ? 28 : 56,
                  bottom: isMobile ? 48 : 88,
                ),
                child: AppContainer(
                  child: isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(flex: 6, child: copy),
                            const SizedBox(width: 48),
                            const Expanded(flex: 5, child: ProductPreview()),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            copy,
                            const SizedBox(height: 36),
                            const ProductPreview(),
                          ],
                        ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
