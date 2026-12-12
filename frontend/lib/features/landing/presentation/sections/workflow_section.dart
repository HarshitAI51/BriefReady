import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_container.dart';
import '../../../shared/widgets/status_badge.dart';

class WorkflowSection extends StatelessWidget {
  const WorkflowSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, isMobile, isTablet, isDesktop) {
        final steps = [
          _WorkflowStepCard(
            stepNumber: '01 · ADD REQUEST',
            title: 'Paste the client message',
            description:
                'Enter only a project name and the raw email or chat message. AI extracts project type, client info, budget, and deadline.',
            preview: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Project Name',
                    style: AppTypography.supporting().copyWith(fontSize: 11)),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text('PulseFit Booking App',
                      style: AppTypography.label().copyWith(fontSize: 12)),
                ),
                const SizedBox(height: 10),
                Text('Client Message',
                    style: AppTypography.supporting().copyWith(fontSize: 11)),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    '"We want a mobile app where gym members can book trainers..."',
                    style: AppTypography.supporting().copyWith(fontSize: 11.5),
                  ),
                ),
              ],
            ),
            ctaLabel: 'Create Project',
            isPrimaryCta: false,
            onTap: () => context.go('/app'),
          ),
          _WorkflowStepCard(
            stepNumber: '02 · SHARE QUESTIONS',
            title: 'Collect missing details',
            description:
                'BriefReady turns gaps like budget, deadline, and user roles into a clean shareable form for your client.',
            preview: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusBadge.neutral('Single Choice'),
                    const Spacer(),
                    StatusBadge.missing('Required'),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'What is your estimated budget range?',
                  style: AppTypography.label().copyWith(fontSize: 12.5),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _MiniChoice('\$1k - \$3k'),
                    _MiniChoice('\$3k - \$8k', selected: true),
                    _MiniChoice('\$8k+'),
                  ],
                ),
              ],
            ),
            ctaLabel: 'Try Workflow',
            isPrimaryCta: true,
            onTap: () => context.go('/app'),
          ),
          _WorkflowStepCard(
            stepNumber: '03 · GET BRIEF',
            title: 'Organize the final scope',
            description:
                'When the client submits, AI updates your requirements and assembles a clear, shareable project brief.',
            preview: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusBadge.confirmed('Submitted · AI'),
                    const Spacer(),
                    Text('88% Clear',
                        style: AppTypography.label(color: AppColors.confirmed)),
                  ],
                ),
                const SizedBox(height: 10),
                _MiniBriefLine('Confirmed Scope', 'Trainer booking + Stripe'),
                const SizedBox(height: 6),
                _MiniBriefLine('Deliverables', 'iOS + Android App'),
                const SizedBox(height: 6),
                _MiniBriefLine('Timeline', '2026-02-20'),
              ],
            ),
            ctaLabel: 'Open Workspace',
            isPrimaryCta: false,
            onTap: () => context.go('/app'),
          ),
        ];

        return Container(
          color: AppColors.canvas,
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? 56 : AppSpacing.sectionVertical,
          ),
          child: AppContainer(
            child: Column(
              children: [
                Text(
                  'HOW IT WORKS',
                  style: AppTypography.label(color: AppColors.blue),
                ),
                const SizedBox(height: 10),
                Text(
                  'From first message to project-ready brief.',
                  style: AppTypography.sectionHeading(isMobile: isMobile),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Text(
                    'Go from a confusing client message to a shareable questionnaire and an organized project brief in one workflow.',
                    style: AppTypography.body(color: AppColors.secondaryText),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 40),
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < steps.length; i++) ...[
                        Expanded(child: steps[i]),
                        if (i < steps.length - 1) const SizedBox(width: 22),
                      ],
                    ],
                  )
                else
                  Column(
                    children: [
                      for (var i = 0; i < steps.length; i++) ...[
                        steps[i],
                        if (i < steps.length - 1) const SizedBox(height: 16),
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

class _WorkflowStepCard extends StatelessWidget {
  const _WorkflowStepCard({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.preview,
    required this.ctaLabel,
    required this.isPrimaryCta,
    required this.onTap,
  });

  final String stepNumber;
  final String title;
  final String description;
  final Widget preview;
  final String ctaLabel;
  final bool isPrimaryCta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: preview,
          ),
          const SizedBox(height: 20),
          Text(stepNumber, style: AppTypography.label(color: AppColors.blue)),
          const SizedBox(height: 6),
          Text(title, style: AppTypography.cardHeading()),
          const SizedBox(height: 8),
          Text(description, style: AppTypography.supporting()),
          const SizedBox(height: 18),
          if (isPrimaryCta)
            FilledButton(
              onPressed: onTap,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.blue,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(borderRadius: AppRadius.pillRadius),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              ),
              child: Text(ctaLabel),
            )
          else
            OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.navy,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(borderRadius: AppRadius.pillRadius),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              ),
              child: Text(ctaLabel),
            ),
        ],
      ),
    );
  }
}

class _MiniChoice extends StatelessWidget {
  const _MiniChoice(this.text, {this.selected = false});
  final String text;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: selected ? AppColors.lightBlue : AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: selected ? AppColors.blue : AppColors.border),
      ),
      child: Text(
        text,
        style: AppTypography.label(
          color: selected ? AppColors.blue : AppColors.navy,
        ).copyWith(fontSize: 11),
      ),
    );
  }
}

class _MiniBriefLine extends StatelessWidget {
  const _MiniBriefLine(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('$label: ',
            style: AppTypography.supporting().copyWith(fontSize: 11.5)),
        Expanded(
          child: Text(
            value,
            style: AppTypography.label().copyWith(fontSize: 11.5),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
