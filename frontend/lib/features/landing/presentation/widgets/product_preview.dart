import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/status_badge.dart';

class ProductPreview extends StatelessWidget {
  const ProductPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      elevated: true,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Analysis preview', style: AppTypography.cardHeading()),
              const Spacer(),
              StatusBadge.neutral('Website'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _CountChip(label: 'Confirmed', count: '04', badge: StatusBadge.confirmed('04')),
              const SizedBox(width: 10),
              _CountChip(label: 'Unclear', count: '02', badge: StatusBadge.unclear('02')),
              const SizedBox(width: 10),
              _CountChip(label: 'Missing', count: '03', badge: StatusBadge.missing('03')),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 14),
          _PreviewItem(
            title: 'Product pages',
            badge: StatusBadge.confirmed('Confirmed'),
            detail: 'Evidence: "It should have product pages."',
          ),
          const SizedBox(height: 12),
          _PreviewItem(
            title: 'Visual design direction',
            badge: StatusBadge.unclear('Unclear'),
            detail: 'Clarify what "modern" means before design starts.',
          ),
          const SizedBox(height: 12),
          _PreviewItem(
            title: 'Payment methods',
            badge: StatusBadge.missing('High Priority'),
            detail: 'Question: Which payment gateways should be supported?',
          ),
        ],
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({
    required this.label,
    required this.count,
    required this.badge,
  });

  final String label;
  final String count;
  final Widget badge;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.canvas,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.supporting().copyWith(fontSize: 12)),
            const SizedBox(height: 6),
            badge,
          ],
        ),
      ),
    );
  }
}

class _PreviewItem extends StatelessWidget {
  const _PreviewItem({
    required this.title,
    required this.badge,
    required this.detail,
  });

  final String title;
  final Widget badge;
  final String detail;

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
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.body().copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              badge,
            ],
          ),
          const SizedBox(height: 6),
          Text(detail, style: AppTypography.supporting()),
        ],
      ),
    );
  }
}
