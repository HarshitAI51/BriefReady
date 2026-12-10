import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../workspace/presentation/widgets/workspace_shell.dart';
import '../../models/requirement_model.dart';
import '../../providers/analysis_provider.dart';
import '../widgets/requirement_card.dart';

class AnalysisScreen extends ConsumerWidget {
  const AnalysisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysisAsync = ref.watch(analysisProvider);

    return WorkspaceShell(
      currentPath: '/app/analysis',
      title: 'Requirements & Evidence',
      actions: [
        if (analysisAsync.valueOrNull != null)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: PrimaryButton(
              label: 'Clarification Questions',
              icon: Icons.arrow_forward_rounded,
              onPressed: () => context.go('/app/questions'),
            ),
          ),
      ],
      child: analysisAsync.when(
        loading: () => const LoadingState(),
        error: (err, _) => ErrorState(
          message: err.toString(),
          onRetry: () => context.go('/app'),
        ),
        data: (analysis) {
          if (analysis == null) {
            return EmptyState(
              title: 'No active analysis yet',
              subtitle: 'Paste a client request in the workspace to extract requirements and verify evidence.',
              actionLabel: 'Start New Analysis',
              onAction: () => context.go('/app'),
            );
          }

          final confirmed = analysis.requirements
              .where((r) => r.status == RequirementStatus.confirmed)
              .toList();
          final unclear = analysis.requirements
              .where((r) => r.status == RequirementStatus.unclear)
              .toList();
          final missing = analysis.requirements
              .where((r) => r.status == RequirementStatus.missing)
              .toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (analysis.metadata.degraded)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.unclearBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.unclear.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AppColors.unclear, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Fallback mode used (${analysis.metadata.provider}). Please review extracted requirements carefully.',
                          style: AppTypography.supporting(color: AppColors.navy),
                        ),
                      ),
                    ],
                  ),
                ),
              AppCard(
                child: Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge.neutral(analysis.projectType.replaceAll('_', ' ').toUpperCase()),
                    StatusBadge.confirmed('${confirmed.length} Confirmed'),
                    StatusBadge.unclear('${unclear.length} Unclear'),
                    StatusBadge.missing('${missing.length} Missing'),
                    Text(
                      '${analysis.metadata.provider} · ${analysis.metadata.processingTimeMs} ms',
                      style: AppTypography.supporting(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _RequirementGroup(
                title: 'Confirmed Requirements',
                items: confirmed,
                originalText: analysis.originalText,
              ),
              _RequirementGroup(
                title: 'Unclear Requirements',
                items: unclear,
                originalText: analysis.originalText,
              ),
              _RequirementGroup(
                title: 'Missing Information',
                items: missing,
                originalText: analysis.originalText,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RequirementGroup extends StatelessWidget {
  const _RequirementGroup({
    required this.title,
    required this.items,
    required this.originalText,
  });

  final String title;
  final List<RequirementModel> items;
  final String originalText;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.cardHeading()),
          const SizedBox(height: 12),
          for (final item in items) ...[
            RequirementCard(requirement: item, originalText: originalText),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
