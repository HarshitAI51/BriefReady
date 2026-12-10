import 'package:flutter/material.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_container.dart';
import '../../../shared/widgets/status_badge.dart';

class WorkflowSection extends StatelessWidget {
  const WorkflowSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, isMobile, isTablet, isDesktop) {
        final copy = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusBadge.neutral('Question Intelligence'),
            const SizedBox(height: 16),
            Text(
              'Questions worth asking. In the right order.',
              style: AppTypography.sectionHeading(isMobile: isMobile),
            ),
            const SizedBox(height: 14),
            Text(
              'BriefReady groups clarification questions by topic and scores each one across scope, dependency, timeline, and risk impact—so you ask the highest-leverage questions first.',
              style: AppTypography.body(color: AppColors.secondaryText),
            ),
          ],
        );

        final previewCards = Column(
          children: [
            _QuestionPreviewCard(
              question: 'Which payment methods should be supported?',
              priority: StatusBadge.missing('High · 8.5'),
              category: 'Functionality',
              reason: 'Impacts checkout architecture, compliance, and scope.',
            ),
            const SizedBox(height: 14),
            _QuestionPreviewCard(
              question: 'Do you have existing brand guidelines or design references?',
              priority: StatusBadge.unclear('Medium · 6.2'),
              category: 'Design',
              reason: 'Clarifies what "modern" means before UI work begins.',
            ),
          ],
        );

        return Container(
          color: AppColors.white,
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? AppSpacing.sectionVerticalMobile : AppSpacing.sectionVertical,
          ),
          child: AppContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 5, child: copy),
                      const SizedBox(width: 48),
                      Expanded(flex: 6, child: previewCards),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      copy,
                      const SizedBox(height: 28),
                      previewCards,
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _QuestionPreviewCard extends StatelessWidget {
  const _QuestionPreviewCard({
    required this.question,
    required this.priority,
    required this.category,
    required this.reason,
  });

  final String question;
  final Widget priority;
  final String category;
  final String reason;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge.neutral(category),
              const SizedBox(width: 8),
              priority,
            ],
          ),
          const SizedBox(height: 12),
          Text(question, style: AppTypography.cardHeading()),
          const SizedBox(height: 6),
          Text(reason, style: AppTypography.supporting()),
        ],
      ),
    );
  }
}
