import 'package:flutter/material.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_container.dart';
import '../../../shared/widgets/status_badge.dart';

class EvidenceSection extends StatelessWidget {
  const EvidenceSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, isMobile, isTablet, isDesktop) {
        final evidenceCard = AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Source Verification', style: AppTypography.cardHeading()),
                  const Spacer(),
                  StatusBadge.confirmed('Exact Match'),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: RichText(
                  text: TextSpan(
                    style: AppTypography.body(),
                    children: const [
                      TextSpan(text: '"I need a '),
                      TextSpan(
                        text: 'modern',
                        style: TextStyle(
                          backgroundColor: AppColors.unclearBg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(text: ' e-commerce website... It should have '),
                      TextSpan(
                        text: 'product pages',
                        style: TextStyle(
                          backgroundColor: AppColors.confirmedBg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(text: ' and payment functionality."'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Unsupported AI claims are automatically downgraded or marked Missing—never silently confirmed.',
                style: AppTypography.supporting(),
              ),
            ],
          ),
        );

        final copy = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusBadge.confirmed('Evidence Grounded'),
            const SizedBox(height: 16),
            Text(
              'Verified against the client’s exact words.',
              style: AppTypography.sectionHeading(isMobile: isMobile),
            ),
            const SizedBox(height: 14),
            Text(
              'Every confirmed requirement is checked by Python against the original message with character offsets. You always know where a requirement came from.',
              style: AppTypography.body(color: AppColors.secondaryText),
            ),
          ],
        );

        return Container(
          color: AppColors.canvas,
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? AppSpacing.sectionVerticalMobile : AppSpacing.sectionVertical,
          ),
          child: AppContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 6, child: evidenceCard),
                      const SizedBox(width: 48),
                      Expanded(flex: 5, child: copy),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      copy,
                      const SizedBox(height: 28),
                      evidenceCard,
                    ],
                  ),
          ),
        );
      },
    );
  }
}
