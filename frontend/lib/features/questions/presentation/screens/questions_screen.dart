import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/clipboard_helper.dart';
import '../../../analysis/providers/analysis_provider.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../workspace/presentation/widgets/workspace_shell.dart';
import '../../models/question_model.dart';
import '../../providers/question_provider.dart';

class QuestionsScreen extends ConsumerWidget {
  const QuestionsScreen({super.key});

  Future<void> _editQuestion(
    BuildContext context,
    WidgetRef ref,
    ClarificationQuestionModel question,
  ) async {
    final controller = TextEditingController(text: question.text);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Clarification Question'),
        content: SizedBox(
          width: 480,
          child: TextField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Question text'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updated != null && updated.isNotEmpty) {
      ref.read(questionGroupsProvider.notifier).updateQuestionText(question.id, updated);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysis = ref.watch(analysisProvider).valueOrNull;
    final groups = ref.watch(questionGroupsProvider);

    return WorkspaceShell(
      currentPath: '/app/questions',
      title: 'Clarification Questions',
      actions: [
        if (analysis != null) ...[
          SecondaryButton(
            label: 'Copy Questions',
            icon: Icons.copy_rounded,
            onPressed: () => ClipboardHelper.copyText(
              context,
              ref.read(questionGroupsProvider.notifier).toFormattedText(),
              message: 'Clarification questions copied',
            ),
          ),
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: PrimaryButton(
              label: 'Project Brief',
              icon: Icons.arrow_forward_rounded,
              onPressed: () => context.go('/app/brief'),
            ),
          ),
        ],
      ],
      child: analysis == null
          ? EmptyState(
              title: 'No clarification questions yet',
              subtitle: 'Analyze a client request first to generate prioritized clarification questions.',
              actionLabel: 'Start New Analysis',
              onAction: () => context.go('/app'),
            )
          : groups.isEmpty
              ? EmptyState(
                  title: 'No remaining questions',
                  subtitle: 'All clarification questions were removed or none were needed.',
                  actionLabel: 'Open Project Brief',
                  onAction: () => context.go('/app/brief'),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final group in groups) ...[
                      Text(group.title, style: AppTypography.cardHeading()),
                      const SizedBox(height: 12),
                      for (final q in group.questions) ...[
                        _QuestionCard(
                          question: q,
                          onEdit: () => _editQuestion(context, ref, q),
                          onDelete: () =>
                              ref.read(questionGroupsProvider.notifier).deleteQuestion(q.id),
                          onCopy: () => ClipboardHelper.copyText(
                            context,
                            q.text,
                            message: 'Question copied',
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.question,
    required this.onEdit,
    required this.onDelete,
    required this.onCopy,
  });

  final ClarificationQuestionModel question;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final priorityBadge = switch (question.priority) {
      QuestionPriority.high =>
        StatusBadge.missing('High · ${question.priorityScore.toStringAsFixed(1)}'),
      QuestionPriority.medium =>
        StatusBadge.unclear('Medium · ${question.priorityScore.toStringAsFixed(1)}'),
      QuestionPriority.low =>
        StatusBadge.confirmed('Low · ${question.priorityScore.toStringAsFixed(1)}'),
    };

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              priorityBadge,
              const Spacer(),
              IconButton(
                tooltip: 'Copy question',
                icon: const Icon(Icons.copy_rounded, size: 18, color: AppColors.secondaryText),
                onPressed: onCopy,
              ),
              IconButton(
                tooltip: 'Edit question',
                icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.secondaryText),
                onPressed: onEdit,
              ),
              IconButton(
                tooltip: 'Remove question',
                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.missing),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(question.text, style: AppTypography.cardHeading()),
          const SizedBox(height: 6),
          Text(question.priorityReason, style: AppTypography.supporting()),
        ],
      ),
    );
  }
}
