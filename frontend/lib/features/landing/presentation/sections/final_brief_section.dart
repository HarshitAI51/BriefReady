import 'package:flutter/material.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_container.dart';
import '../../../shared/widgets/status_badge.dart';

class FinalBriefSection extends StatelessWidget {
  const FinalBriefSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, isMobile, isTablet, isDesktop) {
        final copy = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('FINAL BRIEF',
                style: AppTypography.label(color: AppColors.blue)),
            const SizedBox(height: 12),
            Text(
              'Start work with everyone on the same page.',
              style: AppTypography.sectionHeading(isMobile: isMobile),
            ),
            const SizedBox(height: 14),
            Text(
              'Once your client submits their answers, BriefReady compiles a structured project brief with confirmed scope, deliverables, timeline, and remaining assumptions—ready to copy or share.',
              style: AppTypography.body(color: AppColors.secondaryText),
            ),
          ],
        );

        final visual = AppCard(
          elevated: true,
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Final Project Brief', style: AppTypography.cardHeading()),
                  const Spacer(),
                  StatusBadge.confirmed('Ready to Build'),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(),
              const SizedBox(height: 12),
              _BriefPreviewRow(
                title: 'Confirmed Scope',
                items: const [
                  'Member trainer booking & weekly workout plans',
                  'Trainer approval view + Stripe subscriptions',
                ],
              ),
              const SizedBox(height: 12),
              _BriefPreviewRow(
                title: 'Deliverables',
                items: const [
                  'iOS & Android Mobile App (Flutter)',
                  'Admin & Trainer Dashboard',
                ],
              ),
              const SizedBox(height: 12),
              _BriefPreviewRow(
                title: 'Client Responsibilities',
                items: const [
                  'Full Figma designs & brand assets (Confirmed)',
                ],
              ),
            ],
          ),
        );

        return Container(
          color: AppColors.white,
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? 56 : AppSpacing.sectionVertical,
          ),
          child: AppContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 5, child: copy),
                      const SizedBox(width: 48),
                      Expanded(flex: 6, child: visual),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      copy,
                      const SizedBox(height: 28),
                      visual,
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _BriefPreviewRow extends StatelessWidget {
  const _BriefPreviewRow({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: AppTypography.label(color: AppColors.secondaryText),
        ),
        const SizedBox(height: 6),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 5),
                  child: Icon(Icons.check_circle_rounded,
                      size: 14, color: AppColors.confirmed),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item,
                    style: AppTypography.supporting(color: AppColors.navy),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
