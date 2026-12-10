import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_container.dart';
import '../../../shared/widgets/primary_button.dart';

class LandingNavbar extends StatelessWidget {
  const LandingNavbar({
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
    return ResponsiveBuilder(
      builder: (context, isMobile, isTablet, isDesktop) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: AppContainer(
            child: Row(
              children: [
                InkWell(
                  onTap: () => context.go('/'),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(
                          Icons.layers_rounded,
                          size: 18,
                          color: AppColors.blue,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'BRIEFREADY',
                        style: AppTypography.label(color: AppColors.white).copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (!isMobile) ...[
                  _NavLink(label: 'Features', onTap: onNavigateFeatures),
                  const SizedBox(width: 28),
                  _NavLink(label: 'How it works', onTap: onNavigateHowItWorks),
                  const SizedBox(width: 28),
                  _NavLink(label: 'Evidence', onTap: onNavigateEvidence),
                  const SizedBox(width: 28),
                  PrimaryButton(
                    label: 'Open Workspace',
                    isLight: true,
                    onPressed: () => context.go('/app'),
                  ),
                ] else ...[
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.menu_rounded, color: AppColors.white),
                    onSelected: (value) {
                      if (value == 'features') onNavigateFeatures();
                      if (value == 'how') onNavigateHowItWorks();
                      if (value == 'evidence') onNavigateEvidence();
                      if (value == 'app') context.go('/app');
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'features', child: Text('Features')),
                      PopupMenuItem(value: 'how', child: Text('How it works')),
                      PopupMenuItem(value: 'evidence', child: Text('Evidence')),
                      PopupMenuItem(value: 'app', child: Text('Open Workspace')),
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
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Text(
          label,
          style: AppTypography.supporting(
            color: AppColors.white.withValues(alpha: 0.92),
          ).copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
