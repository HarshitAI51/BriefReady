import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_container.dart';
import '../../../shared/widgets/status_badge.dart';

class ProductPreviewSection extends StatelessWidget {
  const ProductPreviewSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, isMobile, isTablet, isDesktop) {
        final copy = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PRODUCT OVERVIEW',
                style: AppTypography.label(color: AppColors.blue)),
            const SizedBox(height: 12),
            Text(
              'Everything about your project, in one place.',
              style: AppTypography.sectionHeading(isMobile: isMobile),
            ),
            const SizedBox(height: 14),
            Text(
              'Manage every client request in a clean workspace. Track clarity scores, inspect confirmed requirements with source evidence, and see which projects are waiting on client responses.',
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
              child: const Text('Open Projects Dashboard'),
            ),
          ],
        );

        final visual = AppCard(
          elevated: true,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Projects List', style: AppTypography.cardHeading()),
                  const SizedBox(width: 8),
                  StatusBadge.neutral('3 Active'),
                ],
              ),
              const SizedBox(height: 14),
              _ProjectRowPreview(
                name: 'PulseFit Trainer & Booking App',
                type: 'Mobile App',
                clarity: '88%',
                status: StatusBadge.confirmed('Submitted · AI'),
                clarityColor: AppColors.confirmed,
              ),
              const SizedBox(height: 10),
              _ProjectRowPreview(
                name: 'NovaCart Order & Inventory Portal',
                type: 'SaaS / Web App',
                clarity: '52%',
                status: StatusBadge.unclear('Awaiting Client'),
                clarityColor: AppColors.unclear,
              ),
              const SizedBox(height: 10),
              _ProjectRowPreview(
                name: 'Fashionn Storefront',
                type: 'E-Commerce',
                clarity: '85%',
                status: StatusBadge.confirmed('Submitted · AI'),
                clarityColor: AppColors.confirmed,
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

class _ProjectRowPreview extends StatelessWidget {
  const _ProjectRowPreview({
    required this.name,
    required this.type,
    required this.clarity,
    required this.status,
    required this.clarityColor,
  });

  final String name;
  final String type;
  final String clarity;
  final Widget status;
  final Color clarityColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: AppTypography.label().copyWith(fontSize: 13.5)),
                const SizedBox(height: 2),
                Text(type,
                    style: AppTypography.supporting().copyWith(fontSize: 12)),
              ],
            ),
          ),
          Text(
            clarity,
            style: AppTypography.label(color: clarityColor)
                .copyWith(fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 12),
          status,
        ],
      ),
    );
  }
}
