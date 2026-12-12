import 'package:flutter/material.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_container.dart';

class ProblemSection extends StatelessWidget {
  const ProblemSection({super.key, required this.onHowItWorks});

  final VoidCallback onHowItWorks;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, isMobile, isTablet, isDesktop) {
        final cards = [
          _ProblemCard(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Vague Client Messages',
            description:
                '"I need an e-commerce website with a modern design and online payments." Clients know what they want, not what developers need to know.',
            highlighted: false,
            chips: const ['"Modern design"', '"Finish ASAP"'],
          ),
          _ProblemCard(
            icon: Icons.help_outline_rounded,
            title: 'Unexplained Details',
            description:
                'Critical decisions are left out of the first message—and only surface halfway through development when changes are expensive.',
            highlighted: true,
            chips: const [
              'Payment methods?',
              'Shipping & delivery?',
              'Admin dashboard?',
              'Budget & deadline?',
            ],
          ),
          _ProblemCard(
            icon: Icons.warning_amber_rounded,
            title: 'Scope Creep & Rework',
            description:
                'Starting code before aligning on deliverables leads to endless back-and-forth, missed deadlines, and unbilled revisions.',
            highlighted: false,
            chips: const ['Unclear scope', 'Missed expectations'],
          ),
        ];

        return Container(
          color: AppColors.white,
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? 56 : AppSpacing.sectionVertical,
          ),
          child: AppContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'THE PROBLEM',
                  style: AppTypography.label(color: AppColors.blue),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "A client message isn't always a project plan.",
                            style: AppTypography.sectionHeading(isMobile: isMobile),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Clients often know what they want, but leave important details unexplained.',
                            style: AppTypography.body(color: AppColors.secondaryText),
                          ),
                        ],
                      ),
                    ),
                    if (!isMobile) ...[
                      const SizedBox(width: 24),
                      OutlinedButton(
                        onPressed: onHowItWorks,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.navy,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.pillRadius,
                          ),
                        ),
                        child: const Text('How It Works'),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 36),
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < cards.length; i++) ...[
                        Expanded(child: cards[i]),
                        if (i < cards.length - 1) const SizedBox(width: 22),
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

class _ProblemCard extends StatelessWidget {
  const _ProblemCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.highlighted,
    required this.chips,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool highlighted;
  final List<String> chips;

  @override
  Widget build(BuildContext context) {
    final textColor = highlighted ? AppColors.white : AppColors.navy;
    final subColor = highlighted
        ? AppColors.white.withValues(alpha: 0.9)
        : AppColors.secondaryText;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: highlighted ? null : AppColors.canvas,
        gradient: highlighted
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF4D96F5), Color(0xFF2866D9)],
              )
            : null,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: highlighted ? Colors.transparent : AppColors.border,
        ),
        boxShadow: highlighted
            ? [
                BoxShadow(
                  color: AppColors.blue.withValues(alpha: 0.24),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: highlighted
                  ? AppColors.white.withValues(alpha: 0.2)
                  : AppColors.blue,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 19, color: AppColors.white),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: AppTypography.cardHeading().copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: AppTypography.supporting(color: subColor),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: highlighted
                  ? AppColors.white.withValues(alpha: 0.14)
                  : AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: highlighted
                    ? AppColors.white.withValues(alpha: 0.24)
                    : AppColors.border,
              ),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final chip in chips)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: highlighted
                          ? AppColors.white.withValues(alpha: 0.2)
                          : AppColors.lightBlue,
                      borderRadius: AppRadius.pillRadius,
                    ),
                    child: Text(
                      chip,
                      style: AppTypography.label(
                        color: highlighted ? AppColors.white : AppColors.blue,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
