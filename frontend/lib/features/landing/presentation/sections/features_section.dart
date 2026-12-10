import 'package:flutter/material.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_container.dart';
import '../../../shared/widgets/status_badge.dart';

class FeaturesSection extends StatelessWidget {
  const FeaturesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, isMobile, isTablet, isDesktop) {
        final cards = [
          _FeatureItem(
            badge: StatusBadge.confirmed('Extract'),
            title: 'Structured Requirement Extraction',
            description:
                'Separate concrete client deliverables from vague wishes and unstated project decisions.',
            icon: Icons.fact_check_outlined,
          ),
          _FeatureItem(
            badge: StatusBadge.unclear('Verify'),
            title: 'Ambiguity & Missing-Info Detection',
            description:
                'Catch subjective terms like "modern" or "ASAP" and surface missing checklist items early.',
            icon: Icons.search_rounded,
          ),
          _FeatureItem(
            badge: StatusBadge.neutral('Clarify'),
            title: 'Deterministic Project Briefs',
            description:
                'Assemble an editable brief grounded in verified facts, marking unresolved fields clearly.',
            icon: Icons.article_outlined,
          ),
        ];

        return Container(
          color: AppColors.canvas,
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? AppSpacing.sectionVerticalMobile : AppSpacing.sectionVertical,
          ),
          child: AppContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Understand the request before starting the work.',
                  style: AppTypography.sectionHeading(isMobile: isMobile),
                ),
                const SizedBox(height: 12),
                Text(
                  'AI understands and proposes. Python verifies and decides. You stay in control of the final brief.',
                  style: AppTypography.body(color: AppColors.secondaryText),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < cards.length; i++) ...[
                        Expanded(child: cards[i]),
                        if (i < cards.length - 1) const SizedBox(width: 24),
                      ],
                    ],
                  )
                else
                  Column(
                    children: [
                      for (var i = 0; i < cards.length; i++) ...[
                        cards[i],
                        if (i < cards.length - 1) const SizedBox(height: 16),
                      ],
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.badge,
    required this.title,
    required this.description,
    required this.icon,
  });

  final Widget badge;
  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.lightBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: AppColors.blue),
              ),
              const Spacer(),
              badge,
            ],
          ),
          const SizedBox(height: 18),
          Text(title, style: AppTypography.cardHeading()),
          const SizedBox(height: 8),
          Text(description, style: AppTypography.supporting()),
        ],
      ),
    );
  }
}
