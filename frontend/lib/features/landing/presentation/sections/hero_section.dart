import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_container.dart';
import '../widgets/landing_navbar.dart';
import '../widgets/product_preview.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({
    super.key,
    required this.onNavigateProblem,
    required this.onNavigateHowItWorks,
    required this.onNavigateForms,
    required this.onNavigateFaq,
  });

  final VoidCallback onNavigateProblem;
  final VoidCallback onNavigateHowItWorks;
  final VoidCallback onNavigateForms;
  final VoidCallback onNavigateFaq;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFD6E7FF),
            Color(0xFFB5D4FF),
            Color(0xFFEAF2FF),
            Color(0xFFFFFFFF),
          ],
          stops: [0.0, 0.42, 0.78, 1.0],
        ),
      ),
      child: Column(
        children: [
          LandingNavbar(
            onNavigateProblem: onNavigateProblem,
            onNavigateHowItWorks: onNavigateHowItWorks,
            onNavigateForms: onNavigateForms,
            onNavigateFaq: onNavigateFaq,
          ),
          ResponsiveBuilder(
            builder: (context, isMobile, isTablet, isDesktop) {
              return Padding(
                padding: EdgeInsets.only(
                  top: isMobile ? 28 : 48,
                  bottom: isMobile ? 36 : 64,
                ),
                child: AppContainer(
                  child: Column(
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: Column(
                          children: [
                            Text(
                              'Understand your client before you start building.',
                              style: AppTypography.heroHeadline(isMobile: isMobile)
                                  .copyWith(color: AppColors.navy),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Turn client messages into clear requirements, collect answers through a shareable form, and create a project brief.',
                              style: AppTypography.body(color: const Color(0xFF42526E))
                                  .copyWith(fontSize: isMobile ? 15.5 : 17.5),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 28),
                            Wrap(
                              spacing: 14,
                              runSpacing: 12,
                              alignment: WrapAlignment.center,
                              children: [
                                FilledButton(
                                  onPressed: () => context.go('/app'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.blue,
                                    foregroundColor: AppColors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 26,
                                      vertical: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: AppRadius.pillRadius,
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text('Get Started'),
                                      SizedBox(width: 8),
                                      Icon(Icons.arrow_forward_rounded, size: 17),
                                    ],
                                  ),
                                ),
                                FilledButton(
                                  onPressed: onNavigateHowItWorks,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.navy,
                                    foregroundColor: AppColors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: AppRadius.pillRadius,
                                    ),
                                  ),
                                  child: const Text('See how it works'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: isMobile ? 32 : 48),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 980),
                        child: const ProductPreview(),
                      ),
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
