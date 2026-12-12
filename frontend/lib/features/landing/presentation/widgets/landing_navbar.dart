import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_container.dart';
import '../../../shared/widgets/app_logo.dart';

class LandingNavbar extends StatelessWidget {
  const LandingNavbar({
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
    return ResponsiveBuilder(
      builder: (context, isMobile, isTablet, isDesktop) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: AppContainer(
            child: Row(
              children: [
                InkWell(
                  onTap: () => context.go('/'),
                  borderRadius: BorderRadius.circular(10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppLogo(size: 34),
                      const SizedBox(width: 10),
                      Text(
                        'BriefReady',
                        style: AppTypography.cardHeading().copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (!isMobile) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.78),
                      borderRadius: AppRadius.pillRadius,
                      border: Border.all(
                        color: AppColors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _NavLink(label: 'The Problem', onTap: onNavigateProblem),
                        const SizedBox(width: 22),
                        _NavLink(label: 'How It Works', onTap: onNavigateHowItWorks),
                        const SizedBox(width: 22),
                        _NavLink(label: 'Client Forms', onTap: onNavigateForms),
                        const SizedBox(width: 22),
                        _NavLink(label: 'FAQ', onTap: onNavigateFaq),
                      ],
                    ),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () => context.go('/app'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.blue,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.pillRadius,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Get Started'),
                        SizedBox(width: 6),
                        Icon(Icons.arrow_forward_rounded, size: 16),
                      ],
                    ),
                  ),
                ] else ...[
                  FilledButton(
                    onPressed: () => context.go('/app'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.blue,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.pillRadius,
                      ),
                    ),
                    child: const Text('Get Started'),
                  ),
                  const SizedBox(width: 6),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.menu_rounded, color: AppColors.navy),
                    onSelected: (value) {
                      if (value == 'problem') onNavigateProblem();
                      if (value == 'how') onNavigateHowItWorks();
                      if (value == 'forms') onNavigateForms();
                      if (value == 'faq') onNavigateFaq();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'problem', child: Text('The Problem')),
                      PopupMenuItem(value: 'how', child: Text('How It Works')),
                      PopupMenuItem(value: 'forms', child: Text('Client Forms')),
                      PopupMenuItem(value: 'faq', child: Text('FAQ')),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Text(
          label,
          style: AppTypography.supporting(color: AppColors.navy)
              .copyWith(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
    );
  }
}
