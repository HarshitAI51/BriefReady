import 'package:flutter/material.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_container.dart';
import '../../../shared/widgets/status_badge.dart';

class ClientFormsSection extends StatelessWidget {
  const ClientFormsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, isMobile, isTablet, isDesktop) {
        final visual = AppCard(
          elevated: true,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.link_rounded, size: 17, color: AppColors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'briefready.app/#/client/kZ0ZfPphq2l',
                        style: AppTypography.label(color: AppColors.blue),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    StatusBadge.confirmed('Shareable'),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _FormQuestionPreview(
                badge: StatusBadge.neutral('Single Choice'),
                status: StatusBadge.confirmed('Answered'),
                question: 'Do you already have UI designs (Figma) or brand assets ready?',
                answer: 'Yes, full Figma designs ready',
              ),
              const SizedBox(height: 10),
              _FormQuestionPreview(
                badge: StatusBadge.neutral('Yes / No'),
                status: StatusBadge.confirmed('Answered'),
                question: 'Do you need online payments or subscriptions at launch?',
                answer: 'Yes',
              ),
            ],
          ),
        );

        final copy = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CLIENT FORMS',
                style: AppTypography.label(color: AppColors.blue)),
            const SizedBox(height: 12),
            Text(
              'Get answers without endless back-and-forth.',
              style: AppTypography.sectionHeading(isMobile: isMobile),
            ),
            const SizedBox(height: 14),
            Text(
              'Send one clean link to your client—no login required. They answer structured Yes/No, Single Choice, Multi Choice, or text questions, and BriefReady automatically updates your requirements and brief.',
              style: AppTypography.body(color: AppColors.secondaryText),
            ),
          ],
        );

        return Container(
          color: AppColors.canvas,
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? 56 : AppSpacing.sectionVertical,
          ),
          child: AppContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 6, child: visual),
                      const SizedBox(width: 48),
                      Expanded(flex: 5, child: copy),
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

class _FormQuestionPreview extends StatelessWidget {
  const _FormQuestionPreview({
    required this.badge,
    required this.status,
    required this.question,
    required this.answer,
  });

  final Widget badge;
  final Widget status;
  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              badge,
              const Spacer(),
              status,
            ],
          ),
          const SizedBox(height: 8),
          Text(question, style: AppTypography.label().copyWith(fontSize: 13)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(answer, style: AppTypography.supporting(color: AppColors.navy)),
          ),
        ],
      ),
    );
  }
}
