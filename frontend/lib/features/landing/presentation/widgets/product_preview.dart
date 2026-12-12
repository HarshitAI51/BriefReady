import 'package:flutter/material.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/status_badge.dart';

class ProductPreview extends StatelessWidget {
  const ProductPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, isMobile, isTablet, isDesktop) {
        return Container(
          padding: EdgeInsets.all(isMobile ? 8 : 14),
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(isMobile ? 20 : 28),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.16),
                blurRadius: 42,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(isMobile ? 14 : 20),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isDesktop) _MockSidebar(),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(isMobile ? 14 : 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'PulseFit Trainer & Booking App',
                                style: AppTypography.cardHeading().copyWith(
                                  fontSize: isMobile ? 15 : 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (!isMobile) ...[
                              _MiniPillButton(
                                icon: Icons.link_rounded,
                                label: 'Copy Link',
                              ),
                              const SizedBox(width: 8),
                            ],
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.blue,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Analyze with AI',
                                style: AppTypography.label(color: AppColors.white)
                                    .copyWith(fontSize: 11.5),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Clarity Score Bar
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 10,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  StatusBadge.unclear('Clarity Score: 52%'),
                                  Text(
                                    '1 Confirmed · 2 Unclear · 2 Missing',
                                    style: AppTypography.supporting()
                                        .copyWith(fontSize: 12.5),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: const LinearProgressIndicator(
                                  value: 0.52,
                                  minHeight: 7,
                                  backgroundColor: AppColors.border,
                                  color: AppColors.unclear,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        // Two-column Confirmed vs Unclear preview
                        if (!isMobile)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _ConfirmedBox()),
                              const SizedBox(width: 12),
                              Expanded(child: _UnclearBox()),
                            ],
                          )
                        else ...[
                          _ConfirmedBox(),
                          const SizedBox(height: 10),
                          _UnclearBox(),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MockSidebar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 175,
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppLogo(size: 24),
              const SizedBox(width: 8),
              Text(
                'BriefReady',
                style: AppTypography.label(color: AppColors.navy)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _SideItem('Overview & AI', Icons.auto_awesome_rounded, selected: true),
          _SideItem('Client Form', Icons.list_alt_rounded, badge: '7'),
          _SideItem('Responses', Icons.chat_bubble_outline_rounded, badge: '0/7'),
          _SideItem('Final Brief', Icons.article_outlined),
          const SizedBox(height: 36),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Link Status',
                    style: AppTypography.supporting().copyWith(fontSize: 11)),
                const SizedBox(height: 4),
                StatusBadge.neutral('Draft'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SideItem extends StatelessWidget {
  const _SideItem(this.label, this.icon, {this.selected = false, this.badge});
  final String label;
  final IconData icon;
  final bool selected;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? AppColors.lightBlue : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon,
              size: 14, color: selected ? AppColors.blue : AppColors.secondaryText),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: AppTypography.supporting(
                color: selected ? AppColors.blue : AppColors.navy,
              ).copyWith(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
          if (badge != null)
            Text(badge!,
                style: AppTypography.supporting().copyWith(fontSize: 10.5)),
        ],
      ),
    );
  }
}

class _MiniPillButton extends StatelessWidget {
  const _MiniPillButton({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.navy),
          const SizedBox(width: 5),
          Text(label, style: AppTypography.label().copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}

class _ConfirmedBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_outline_rounded,
                  size: 15, color: AppColors.confirmed),
              const SizedBox(width: 6),
              Text('Confirmed by Client',
                  style: AppTypography.label(color: AppColors.navy)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Mobile App Core Scope',
            style: AppTypography.supporting(color: AppColors.navy)
                .copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Evidence: "book personal trainers, view weekly workout plans, and pay monthly subscriptions"',
            style: AppTypography.supporting()
                .copyWith(fontSize: 12, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}

class _UnclearBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.help_outline_rounded,
                  size: 15, color: AppColors.unclear),
              const SizedBox(width: 6),
              Text('Needs Clarification',
                  style: AppTypography.label(color: AppColors.navy)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'User Roles & Payment Gateway',
            style: AppTypography.supporting(color: AppColors.navy)
                .copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Auto-generated into Client Form: Budget range, Target deadline & UI assets.',
            style: AppTypography.supporting().copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
