import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_container.dart';

class FaqSection extends StatefulWidget {
  const FaqSection({super.key});

  @override
  State<FaqSection> createState() => _FaqSectionState();
}

class _FaqSectionState extends State<FaqSection> {
  int? _openIndex = 0;

  static const _faqs = [
    (
      'What happens if a client message is missing budget or deadline?',
      'BriefReady extracts whatever details are present in the message and automatically adds clear, client-friendly questions for missing items like budget range, target deadline, and contact details to your shareable form.',
    ),
    (
      'Do my clients need to create an account to answer questions?',
      'No. You send them one shareable link. They open it in any browser, answer structured Yes/No, choice, or text questions, and submit in under two minutes.',
    ),
    (
      'How does BriefReady avoid inventing requirements?',
      'Every confirmed requirement is grounded in the client\'s actual wording. Ambiguous phrases and unstated details are separated into Unclear and Missing items rather than guessed.',
    ),
    (
      'What happens after the client submits the form?',
      'BriefReady automatically updates the project\'s clarity score, moves answered items into confirmed requirements, and builds an updated project brief ready for development.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, isMobile, isTablet, isDesktop) {
        final leftCol = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('FAQ', style: AppTypography.label(color: AppColors.blue)),
            const SizedBox(height: 12),
            Text(
              'Frequently Asked Questions',
              style: AppTypography.sectionHeading(isMobile: isMobile),
            ),
            const SizedBox(height: 12),
            Text(
              'Everything you need to know about turning messy client messages into clear briefs.',
              style: AppTypography.body(color: AppColors.secondaryText),
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: () => context.go('/app'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.blue,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(borderRadius: AppRadius.pillRadius),
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Create Project'),
                  SizedBox(width: 6),
                  Icon(Icons.arrow_forward_rounded, size: 16),
                ],
              ),
            ),
          ],
        );

        final rightCol = Column(
          children: [
            for (var i = 0; i < _faqs.length; i++) ...[
              _FaqItem(
                question: _faqs[i].$1,
                answer: _faqs[i].$2,
                isOpen: _openIndex == i,
                onTap: () => setState(() {
                  _openIndex = _openIndex == i ? null : i;
                }),
              ),
              if (i < _faqs.length - 1) const SizedBox(height: 12),
            ],
          ],
        );

        return Container(
          color: AppColors.white,
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? 56 : AppSpacing.sectionVertical,
          ),
          child: AppContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: leftCol),
                      const SizedBox(width: 48),
                      Expanded(flex: 6, child: rightCol),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      leftCol,
                      const SizedBox(height: 28),
                      rightCol,
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _FaqItem extends StatelessWidget {
  const _FaqItem({
    required this.question,
    required this.answer,
    required this.isOpen,
    required this.onTap,
  });

  final String question;
  final String answer;
  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      question,
                      style: AppTypography.label(color: AppColors.navy)
                          .copyWith(fontSize: 14.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    isOpen ? Icons.remove_rounded : Icons.add_rounded,
                    size: 20,
                    color: AppColors.blue,
                  ),
                ],
              ),
              if (isOpen) ...[
                const SizedBox(height: 10),
                Text(answer, style: AppTypography.supporting()),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
