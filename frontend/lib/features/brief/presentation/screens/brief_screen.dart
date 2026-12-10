import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/clipboard_helper.dart';
import '../../../analysis/providers/analysis_provider.dart';
import '../../../questions/providers/question_provider.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../../../workspace/presentation/widgets/workspace_shell.dart';
import '../../providers/brief_provider.dart';

class BriefScreen extends ConsumerStatefulWidget {
  const BriefScreen({super.key});

  @override
  ConsumerState<BriefScreen> createState() => _BriefScreenState();
}

class _BriefScreenState extends ConsumerState<BriefScreen> {
  final _overviewCtrl = TextEditingController();
  final _scopeCtrl = TextEditingController();
  final _deliverablesCtrl = TextEditingController();
  final _timelineCtrl = TextEditingController();
  final _responsibilitiesCtrl = TextEditingController();
  final _unresolvedCtrl = TextEditingController();
  String? _loadedAnalysisId;

  @override
  void dispose() {
    _overviewCtrl.dispose();
    _scopeCtrl.dispose();
    _deliverablesCtrl.dispose();
    _timelineCtrl.dispose();
    _responsibilitiesCtrl.dispose();
    _unresolvedCtrl.dispose();
    super.dispose();
  }

  List<String> _splitLines(String text) => text
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();

  @override
  Widget build(BuildContext context) {
    final analysis = ref.watch(analysisProvider).valueOrNull;
    final brief = ref.watch(briefProvider);

    if (analysis != null && brief != null && _loadedAnalysisId != analysis.analysisId) {
      _loadedAnalysisId = analysis.analysisId;
      _overviewCtrl.text = brief.overview;
      _scopeCtrl.text = brief.confirmedScope.join('\n');
      _deliverablesCtrl.text = brief.deliverables.join('\n');
      _timelineCtrl.text = brief.timeline;
      _responsibilitiesCtrl.text = brief.clientResponsibilities.join('\n');
      _unresolvedCtrl.text = brief.unresolvedItems.join('\n');
    }

    return WorkspaceShell(
      currentPath: '/app/brief',
      title: 'Project Brief',
      actions: [
        if (brief != null) ...[
          SecondaryButton(
            label: 'Copy Questions',
            icon: Icons.help_outline_rounded,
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
              label: 'Copy Brief',
              icon: Icons.copy_rounded,
              onPressed: () => ClipboardHelper.copyText(
                context,
                brief.toMarkdown(),
                message: 'Project brief copied as Markdown',
              ),
            ),
          ),
        ],
      ],
      child: brief == null
          ? EmptyState(
              title: 'No project brief yet',
              subtitle: 'Run an analysis first to generate a deterministic, editable project brief.',
              actionLabel: 'Start New Analysis',
              onAction: () => context.go('/app'),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit any section below. Your edits stay separate from the original evidence and AI analysis.',
                  style: AppTypography.supporting(),
                ),
                const SizedBox(height: AppSpacing.md),
                _BriefSectionCard(
                  label: 'Project Overview',
                  controller: _overviewCtrl,
                  maxLines: 3,
                  onChanged: (v) => ref.read(briefProvider.notifier).updateOverview(v),
                ),
                const SizedBox(height: 16),
                _BriefSectionCard(
                  label: 'Confirmed Scope (one item per line)',
                  controller: _scopeCtrl,
                  maxLines: 5,
                  onChanged: (v) =>
                      ref.read(briefProvider.notifier).updateConfirmedScope(_splitLines(v)),
                ),
                const SizedBox(height: 16),
                _BriefSectionCard(
                  label: 'Deliverables (one item per line)',
                  controller: _deliverablesCtrl,
                  maxLines: 5,
                  onChanged: (v) =>
                      ref.read(briefProvider.notifier).updateDeliverables(_splitLines(v)),
                ),
                const SizedBox(height: 16),
                _BriefSectionCard(
                  label: 'Timeline & Deadlines',
                  controller: _timelineCtrl,
                  maxLines: 2,
                  onChanged: (v) => ref.read(briefProvider.notifier).updateTimeline(v),
                ),
                const SizedBox(height: 16),
                _BriefSectionCard(
                  label: 'Client Responsibilities (one item per line)',
                  controller: _responsibilitiesCtrl,
                  maxLines: 4,
                  onChanged: (v) => ref
                      .read(briefProvider.notifier)
                      .updateClientResponsibilities(_splitLines(v)),
                ),
                const SizedBox(height: 16),
                _BriefSectionCard(
                  label: 'Unresolved Decisions (one item per line)',
                  controller: _unresolvedCtrl,
                  maxLines: 5,
                  onChanged: (v) =>
                      ref.read(briefProvider.notifier).updateUnresolvedItems(_splitLines(v)),
                ),
              ],
            ),
    );
  }
}

class _BriefSectionCard extends StatelessWidget {
  const _BriefSectionCard({
    required this.label,
    required this.controller,
    required this.maxLines,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final int maxLines;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTypography.label(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            maxLines: maxLines,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
