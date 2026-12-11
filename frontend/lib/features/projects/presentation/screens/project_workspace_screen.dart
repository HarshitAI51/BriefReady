import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/clipboard_helper.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../data/projects_api.dart';
import '../../models/project_model.dart';
import '../../providers/projects_provider.dart';
import '../widgets/app_sidebar_shell.dart';
import '../widgets/link_status_badge.dart';
import '../widgets/question_editor_dialog.dart';

class ProjectWorkspaceScreen extends ConsumerStatefulWidget {
  const ProjectWorkspaceScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectWorkspaceScreen> createState() =>
      _ProjectWorkspaceScreenState();
}

class _ProjectWorkspaceScreenState
    extends ConsumerState<ProjectWorkspaceScreen> {
  String _activeSection = 'overview';
  final _aiPromptCtrl = TextEditingController();
  bool _isAnalyzing = false;
  bool _isGeneratingQuestions = false;

  @override
  void dispose() {
    _aiPromptCtrl.dispose();
    super.dispose();
  }

  String _shareUrl(ProjectDetail project) {
    final origin = Uri.base.origin;
    final base = origin.startsWith('http') ? origin : 'http://localhost:3000';
    return '$base/#/client/${project.shareToken}';
  }

  Future<void> _runAiAnalysis() async {
    setState(() => _isAnalyzing = true);
    try {
      await ref
          .read(projectDetailProvider(widget.projectId).notifier)
          .analyzeWithAi();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('AI analysis complete & clarification form updated!'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Analysis failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  Future<void> _generateQuestionsFromPrompt() async {
    final prompt = _aiPromptCtrl.text.trim();
    if (prompt.length < 3) return;
    setState(() => _isGeneratingQuestions = true);
    try {
      await ref
          .read(projectDetailProvider(widget.projectId).notifier)
          .generateQuestionsFromPrompt(prompt);
      _aiPromptCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('AI added new formatted questions to your client form.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to generate questions: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isGeneratingQuestions = false);
    }
  }

  Future<void> _openQuestionEditor({ProjectQuestion? existing}) async {
    final result = await showDialog<QuestionEditorResult>(
      context: context,
      builder: (_) => QuestionEditorDialog(existing: existing),
    );
    if (result == null) return;

    final notifier =
        ref.read(projectDetailProvider(widget.projectId).notifier);
    if (existing == null) {
      await notifier.addQuestion(
        questionText: result.questionText,
        questionType: result.questionType,
        options: result.options,
        isRequired: result.isRequired,
        imageUrl: result.imageUrl,
        imageCaption: result.imageCaption,
        developerNote: result.developerNote,
      );
    } else {
      await notifier.updateQuestion(existing.id, {
        'question_text': result.questionText,
        'question_type': result.questionType.apiValue,
        'options': result.options,
        'is_required': result.isRequired,
        'image_url': result.imageUrl,
        'image_caption': result.imageCaption,
        'developer_note': result.developerNote,
      });
    }
  }

  Future<void> _copyAndMarkShared(ProjectDetail project) async {
    final updated = await ref
        .read(projectDetailProvider(widget.projectId).notifier)
        .markShared();
    if (!mounted) return;
    ClipboardHelper.copyText(
      context,
      _shareUrl(updated),
      message: 'Shareable client form link copied!',
    );
  }

  Future<void> _reactivateForm() async {
    await ref
        .read(projectDetailProvider(widget.projectId).notifier)
        .reactivateForm();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Client form link reactivated! Client can now submit updated answers.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final projectAsync = ref.watch(projectDetailProvider(widget.projectId));

    return projectAsync.when(
      loading: () => const Scaffold(
        backgroundColor: AppColors.canvas,
        body: LoadingState(
          title: 'Loading project workspace...',
          subtitle: 'Fetching project details, AI breakdown, and client form.',
        ),
      ),
      error: (err, _) => Scaffold(
        backgroundColor: AppColors.canvas,
        body: ErrorState(
          message: err.toString(),
          onRetry: () => ref
              .read(projectDetailProvider(widget.projectId).notifier)
              .refresh(),
        ),
      ),
      data: (project) => _buildShell(context, project),
    );
  }

  Widget _buildShell(BuildContext context, ProjectDetail project) {
    final subtitleParts = <String>[
      if (project.clientCompany.isNotEmpty)
        '${project.clientName} (${project.clientCompany})'
      else
        project.clientName,
      if (project.deadline.isNotEmpty) 'Due ${project.deadline}',
      if (project.budget.isNotEmpty) project.budget,
    ];

    return AppSidebarShell(
      title: project.name,
      subtitle: subtitleParts.join('  •  '),
      activeNavId: _activeSection,
      navItems: [
        SidebarNavItem(
          id: 'overview',
          label: 'Overview & AI',
          icon: Icons.auto_awesome_rounded,
          onTap: () => setState(() => _activeSection = 'overview'),
        ),
        SidebarNavItem(
          id: 'form',
          label: 'Client Form',
          icon: Icons.checklist_rounded,
          badge: '${project.questions.length}',
          onTap: () => setState(() => _activeSection = 'form'),
        ),
        SidebarNavItem(
          id: 'responses',
          label: 'Responses',
          icon: Icons.mark_chat_read_outlined,
          badge: '${project.answeredCount}/${project.questionCount}',
          onTap: () => setState(() => _activeSection = 'responses'),
        ),
        SidebarNavItem(
          id: 'brief',
          label: 'Final Brief',
          icon: Icons.description_outlined,
          onTap: () => setState(() => _activeSection = 'brief'),
        ),
        SidebarNavItem(
          id: 'back',
          label: 'All Projects',
          icon: Icons.arrow_back_rounded,
          onTap: () => context.go('/app'),
        ),
      ],
      sidebarFooter: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Link Status', style: AppTypography.label()),
            const SizedBox(height: 8),
            LinkStatusBadge(status: project.linkStatus),
          ],
        ),
      ),
      headerActions: [
        SecondaryButton(
          label: 'Copy Link',
          icon: Icons.link_rounded,
          onPressed: () => _copyAndMarkShared(project),
        ),
        SecondaryButton(
          label: 'Client Form',
          icon: Icons.open_in_new_rounded,
          onPressed: () => context.go('/client/${project.shareToken}'),
        ),
        PrimaryButton(
          label: _isAnalyzing ? 'Analyzing...' : 'Analyze with AI',
          icon: Icons.auto_awesome_rounded,
          isLoading: _isAnalyzing,
          onPressed: _runAiAnalysis,
        ),
      ],
      child: _buildActiveSection(context, project),
    );
  }

  Widget _buildActiveSection(BuildContext context, ProjectDetail project) {
    switch (_activeSection) {
      case 'form':
        return _buildFormBuilderSection(context, project);
      case 'responses':
        return _buildResponsesSection(context, project);
      case 'brief':
        return _buildBriefSection(context, project);
      case 'overview':
      default:
        return _buildOverviewSection(context, project);
    }
  }

  // ---------------------------------------------------------------------------
  // SECTION 1: OVERVIEW & AI ANALYSIS
  // ---------------------------------------------------------------------------
  Widget _buildOverviewSection(BuildContext context, ProjectDetail project) {
    final analysis = project.analysis;
    final scoreColor = project.clarityScore >= 80
        ? AppColors.confirmed
        : (project.clarityScore >= 50 ? AppColors.unclear : AppColors.missing);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 28),
      child: ResponsiveBuilder(
        builder: (context, isMobile, isTablet, isDesktop) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: scoreColor.withValues(alpha: 0.12),
                            borderRadius: AppRadius.pillRadius,
                          ),
                          child: Text(
                            'Clarity Score: ${project.clarityScore}%',
                            style: AppTypography.label(color: scoreColor)
                                .copyWith(fontSize: 13),
                          ),
                        ),
                        Text(
                          '${analysis.confirmedRequirements.length} Confirmed • '
                          '${analysis.unclearItems.length} Unclear • '
                          '${analysis.missingItems.length} Missing',
                          style: AppTypography.supporting(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: project.clarityScore / 100.0,
                        minHeight: 8,
                        backgroundColor: AppColors.canvas,
                        valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      project.aiSummary.isNotEmpty
                          ? project.aiSummary
                          : 'Click "Analyze with AI" in the top bar to organize the client request into Confirmed, Unclear, Missing, and Developer Suggestions.',
                      style: AppTypography.body(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _buildRequirementHighlightsCard(project, analysis, isMobile),
              const SizedBox(height: AppSpacing.md),
              _twoColumnLayout(
                isMobile: isMobile,
                left: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.chat_bubble_outline_rounded,
                              size: 17, color: AppColors.blue),
                          const SizedBox(width: 8),
                          Text('Client Request',
                              style: AppTypography.cardHeading()),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(project.clientRequest, style: AppTypography.body()),
                    ],
                  ),
                ),
                right: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.sticky_note_2_outlined,
                              size: 17, color: AppColors.unclear),
                          const SizedBox(width: 8),
                          Text('Developer Special Notes',
                              style: AppTypography.cardHeading()),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        project.specialNotes.isNotEmpty
                            ? project.specialNotes
                            : 'No internal notes added.',
                        style: AppTypography.body(
                          color: project.specialNotes.isNotEmpty
                              ? AppColors.navy
                              : AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (analysis.isEmpty)
                EmptyState(
                  title: 'No AI analysis yet',
                  subtitle:
                      'Let AI break down the client request into confirmed requirements, unclear items, missing details, and developer suggestions.',
                  actionLabel: 'Analyze Request with AI',
                  onAction: _runAiAnalysis,
                )
              else ...[
                _twoColumnLayout(
                  isMobile: isMobile,
                  left: _buildAnalysisSection(
                    title: 'Confirmed / Mentioned by Client',
                    icon: Icons.check_circle_outline_rounded,
                    accentColor: AppColors.confirmed,
                    emptyText: 'No confirmed requirements extracted yet.',
                    children: analysis.confirmedRequirements
                        .map(
                          (item) => _AnalysisItemCard(
                            badge: StatusBadge.confirmed(item.category),
                            title: item.title,
                            body: item.detail,
                            footnote: item.evidence.isNotEmpty
                                ? 'Evidence: "${item.evidence}"'
                                : null,
                          ),
                        )
                        .toList(),
                  ),
                  right: _buildAnalysisSection(
                    title: 'Unclear / Needs Clarification',
                    icon: Icons.help_outline_rounded,
                    accentColor: AppColors.unclear,
                    emptyText: 'No unclear items remaining!',
                    children: analysis.unclearItems
                        .map(
                          (item) => _AnalysisItemCard(
                            badge: StatusBadge.unclear('Unclear'),
                            title: item.title,
                            body: item.reasonOrImpact,
                            footnote: item.suggestedQuestion.isNotEmpty
                                ? 'Suggested Q: ${item.suggestedQuestion}'
                                : null,
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _twoColumnLayout(
                  isMobile: isMobile,
                  left: _buildAnalysisSection(
                    title: 'Missing / Not Mentioned',
                    icon: Icons.warning_amber_rounded,
                    accentColor: AppColors.missing,
                    emptyText: 'No critical missing items detected.',
                    children: analysis.missingItems
                        .map(
                          (item) => _AnalysisItemCard(
                            badge: StatusBadge.missing('Missing'),
                            title: item.title,
                            body: item.reasonOrImpact,
                            footnote: item.suggestedQuestion.isNotEmpty
                                ? 'Ask client: ${item.suggestedQuestion}'
                                : null,
                          ),
                        )
                        .toList(),
                  ),
                  right: _buildAnalysisSection(
                    title: 'Developer-Side Suggestions',
                    icon: Icons.lightbulb_outline_rounded,
                    accentColor: AppColors.blue,
                    emptyText: 'No developer suggestions yet.',
                    children: analysis.developerSuggestions
                        .map(
                          (item) => _AnalysisItemCard(
                            badge: StatusBadge.neutral(
                                '${item.priority.toUpperCase()} PRIORITY'),
                            title: item.title,
                            body: item.recommendation,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildRequirementHighlightsCard(
    ProjectDetail project,
    ProjectAnalysisData analysis,
    bool isMobile,
  ) {
    final topConfirmed = analysis.confirmedRequirements.take(4).toList();
    final highPriority = analysis.developerSuggestions
        .where((s) => s.priority.toLowerCase() == 'high')
        .toList();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.stars_rounded, size: 19, color: AppColors.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Important Requirement Highlights',
                  style: AppTypography.cardHeading(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _highlightPill(
                Icons.category_outlined,
                project.projectType,
                AppColors.blue,
                AppColors.lightBlue,
              ),
              if (project.deadline.isNotEmpty)
                _highlightPill(
                  Icons.calendar_today_rounded,
                  'Deadline: ${project.deadline}',
                  AppColors.navy,
                  AppColors.canvas,
                ),
              if (project.budget.isNotEmpty)
                _highlightPill(
                  Icons.account_balance_wallet_outlined,
                  'Budget: ${project.budget}',
                  AppColors.confirmed,
                  AppColors.confirmedBg,
                ),
              _highlightPill(
                Icons.quiz_outlined,
                '${project.answeredCount}/${project.questionCount} Questions Answered',
                AppColors.unclear,
                AppColors.unclearBg,
              ),
            ],
          ),
          if (topConfirmed.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Key Confirmed Scope',
              style: AppTypography.label(color: AppColors.confirmed),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: topConfirmed
                  .map(
                    (c) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.confirmedBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: AppColors.confirmed.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_rounded,
                              size: 14, color: AppColors.confirmed),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              c.title,
                              style: AppTypography.supporting(
                                color: AppColors.navy,
                              ).copyWith(
                                  fontWeight: FontWeight.w600, fontSize: 12.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          if (highPriority.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Critical Developer Focus',
              style: AppTypography.label(color: AppColors.blue),
            ),
            const SizedBox(height: 6),
            ...highPriority.take(2).map(
                  (h) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.bolt_rounded,
                            size: 16, color: AppColors.blue),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${h.title}: ${h.recommendation}',
                            style: AppTypography.supporting(color: AppColors.navy),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }

  Widget _highlightPill(
    IconData icon,
    String text,
    Color fg,
    Color bg,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pillRadius,
        border: Border.all(color: fg.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: fg),
          const SizedBox(width: 6),
          Text(
            text,
            style: AppTypography.label(color: fg).copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisSection({
    required String title,
    required IconData icon,
    required Color accentColor,
    required String emptyText,
    required List<Widget> children,
  }) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: accentColor),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: AppTypography.cardHeading())),
            ],
          ),
          const SizedBox(height: 14),
          if (children.isEmpty)
            Text(emptyText, style: AppTypography.supporting())
          else
            Column(
              children: children
                  .map((w) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: w,
                      ))
                  .toList(),
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SECTION 2: CLIENT FORM BUILDER
  // ---------------------------------------------------------------------------
  Widget _buildFormBuilderSection(BuildContext context, ProjectDetail project) {
    final shareUrl = _shareUrl(project);
    final isSubmitted = project.linkStatus == LinkStatus.submitted ||
        project.linkStatus == LinkStatus.analyzed;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      child: ResponsiveBuilder(
        builder: (context, isMobile, isTablet, isDesktop) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isSubmitted) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: AppColors.confirmedBg,
                    borderRadius: AppRadius.cardRadius,
                    border: Border.all(
                        color: AppColors.confirmed.withValues(alpha: 0.3)),
                  ),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              color: AppColors.confirmed, size: 20),
                          const SizedBox(width: 10),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: isMobile ? 250 : 520,
                            ),
                            child: Text(
                              'Client has submitted this form. Adding or editing a question automatically reactivates the link, or you can reactivate it manually.',
                              style: AppTypography.supporting(
                                  color: AppColors.navy),
                            ),
                          ),
                        ],
                      ),
                      PrimaryButton(
                        label: 'Reactivate Link',
                        icon: Icons.refresh_rounded,
                        onPressed: _reactivateForm,
                      ),
                    ],
                  ),
                ),
              ],
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.lightBlue,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.share_rounded,
                              color: AppColors.blue, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Shareable Client Form Link',
                                style: AppTypography.cardHeading()
                                    .copyWith(fontSize: 16),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                shareUrl,
                                style: AppTypography.supporting(
                                    color: AppColors.blue),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        SecondaryButton(
                          label: 'Copy Link',
                          icon: Icons.copy_rounded,
                          onPressed: () => _copyAndMarkShared(project),
                        ),
                        PrimaryButton(
                          label: 'Preview Client Form',
                          icon: Icons.open_in_new_rounded,
                          onPressed: () =>
                              context.go('/client/${project.shareToken}'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_fix_high_rounded,
                            size: 18, color: AppColors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Ask AI to Draft Client Questions',
                            style: AppTypography.cardHeading()
                                .copyWith(fontSize: 17),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tell AI what you need to ask (e.g., "Ask about payment gateway, dark mode, and whether they approve the checkout layout") and AI will format them into Yes/No, Choice, or Approval questions.',
                      style: AppTypography.supporting(),
                    ),
                    const SizedBox(height: 12),
                    if (isMobile) ...[
                      TextField(
                        controller: _aiPromptCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          hintText: 'What do you want to ask the client?',
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: PrimaryButton(
                          label: _isGeneratingQuestions
                              ? 'Drafting...'
                              : 'Generate Questions',
                          icon: Icons.auto_awesome_rounded,
                          isLoading: _isGeneratingQuestions,
                          onPressed: _generateQuestionsFromPrompt,
                        ),
                      ),
                    ] else
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _aiPromptCtrl,
                              onSubmitted: (_) =>
                                  _generateQuestionsFromPrompt(),
                              decoration: const InputDecoration(
                                hintText: 'What do you want to ask the client?',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          PrimaryButton(
                            label: _isGeneratingQuestions
                                ? 'Drafting...'
                                : 'Generate Questions',
                            icon: Icons.auto_awesome_rounded,
                            isLoading: _isGeneratingQuestions,
                            onPressed: _generateQuestionsFromPrompt,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Form Questions (${project.questions.length})',
                    style: AppTypography.cardHeading(),
                  ),
                  PrimaryButton(
                    label: 'Add Custom Question',
                    icon: Icons.add_rounded,
                    onPressed: () => _openQuestionEditor(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (project.questions.isEmpty)
                EmptyState(
                  title: 'No questions in this form yet',
                  subtitle:
                      'Click "Analyze with AI" above, use the AI Question Assistant, or add a custom question with reference images.',
                  actionLabel: 'Add First Question',
                  onAction: () => _openQuestionEditor(),
                )
              else
                ...List.generate(project.questions.length, (index) {
                  final q = project.questions[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _QuestionBuilderCard(
                      index: index + 1,
                      question: q,
                      onEdit: () => _openQuestionEditor(existing: q),
                      onDelete: () => ref
                          .read(
                              projectDetailProvider(widget.projectId).notifier)
                          .deleteQuestion(q.id),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SECTION 3: CLIENT RESPONSES
  // ---------------------------------------------------------------------------
  Widget _buildResponsesSection(BuildContext context, ProjectDetail project) {
    final hasAnyAnswer = project.questions.any((q) => q.answeredAt != null);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCard(
            child: Wrap(
              spacing: 14,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                LinkStatusBadge(status: project.linkStatus),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Text(
                    project.submittedAt != null
                        ? 'Client submitted responses. AI has automatically updated the requirements & brief.'
                        : 'Waiting for client submission. Share the link or open the client form to preview.',
                    style: AppTypography.body(),
                  ),
                ),
                if (!hasAnyAnswer)
                  PrimaryButton(
                    label: 'Open Client Form',
                    icon: Icons.open_in_new_rounded,
                    onPressed: () =>
                        context.go('/client/${project.shareToken}'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (!hasAnyAnswer)
            EmptyState(
              title: 'No client answers yet',
              subtitle:
                  'Once ${project.clientName} submits the form, their answers, image approvals, and comments will appear here.',
              actionLabel: 'Copy Shareable Link',
              onAction: () => _copyAndMarkShared(project),
            )
          else
            ...project.questions.map((q) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StatusBadge.neutral(q.questionType.label),
                          const Spacer(),
                          if (q.clientAgreed == true)
                            StatusBadge.confirmed('Client Agreed')
                          else if (q.clientAgreed == false)
                            StatusBadge.unclear('Requested Changes')
                          else if (q.answeredAt != null)
                            StatusBadge.confirmed('Answered')
                          else
                            StatusBadge.missing('Unanswered'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        q.questionText,
                        style: AppTypography.cardHeading().copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.canvas,
                          borderRadius: AppRadius.buttonRadius,
                        ),
                        child: Text(
                          _formatAnswer(q),
                          style: AppTypography.body()
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (q.clientComment.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Client comment: "${q.clientComment}"',
                          style:
                              AppTypography.supporting(color: AppColors.navy),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  String _formatAnswer(ProjectQuestion q) {
    if (q.clientAnswer == null && q.clientAgreed == null) {
      return 'No response provided';
    }
    if (q.clientAnswer is bool) {
      return (q.clientAnswer as bool) ? 'Yes' : 'No';
    }
    if (q.clientAnswer is List) {
      return (q.clientAnswer as List).join(', ');
    }
    return q.clientAnswer?.toString() ??
        (q.clientAgreed == true ? 'Approved' : 'Needs Changes');
  }

  // ---------------------------------------------------------------------------
  // SECTION 4: FINAL BRIEF
  // ---------------------------------------------------------------------------
  Widget _buildBriefSection(BuildContext context, ProjectDetail project) {
    final brief = project.analysis.briefSections;

    String buildMarkdown() {
      final buf = StringBuffer()
        ..writeln('# ${project.name} — Project Brief')
        ..writeln('**Client:** ${project.clientName} (${project.clientCompany})')
        ..writeln(
            '**Deadline:** ${project.deadline.isEmpty ? "TBD" : project.deadline}')
        ..writeln('**Clarity Score:** ${project.clarityScore}%\n')
        ..writeln('## Overview')
        ..writeln(brief.overview.isNotEmpty ? brief.overview : project.aiSummary)
        ..writeln('\n## Scope Included');
      for (final s in brief.scopeIncluded) {
        buf.writeln('- $s');
      }
      buf.writeln('\n## Out of Scope');
      for (final s in brief.outOfScope) {
        buf.writeln('- $s');
      }
      buf.writeln('\n## Deliverables');
      for (final s in brief.deliverables) {
        buf.writeln('- $s');
      }
      buf.writeln('\n## Risks & Assumptions');
      for (final s in brief.risksAndAssumptions) {
        buf.writeln('- $s');
      }
      return buf.toString();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Structured Project Brief',
                style: AppTypography.cardHeading().copyWith(fontSize: 22),
              ),
              PrimaryButton(
                label: 'Copy Brief (Markdown)',
                icon: Icons.copy_rounded,
                onPressed: () => ClipboardHelper.copyText(
                  context,
                  buildMarkdown(),
                  message: 'Project brief copied as Markdown!',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Overview', style: AppTypography.cardHeading()),
                const SizedBox(height: 8),
                Text(
                  brief.overview.isNotEmpty
                      ? brief.overview
                      : (project.aiSummary.isNotEmpty
                          ? project.aiSummary
                          : 'Run AI analysis to generate the structured brief.'),
                  style: AppTypography.body(),
                ),
                const Divider(height: 28),
                _briefListSection('Scope Included', brief.scopeIncluded,
                    Icons.check_circle_outline_rounded, AppColors.confirmed),
                const SizedBox(height: 18),
                _briefListSection('Out of Scope', brief.outOfScope,
                    Icons.block_rounded, AppColors.missing),
                const SizedBox(height: 18),
                _briefListSection('Deliverables', brief.deliverables,
                    Icons.inventory_2_outlined, AppColors.blue),
                const SizedBox(height: 18),
                _briefListSection(
                    'Risks & Assumptions',
                    brief.risksAndAssumptions,
                    Icons.info_outline_rounded,
                    AppColors.unclear),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _briefListSection(
    String title,
    List<String> items,
    IconData icon,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 17, color: color),
            const SizedBox(width: 8),
            Text(title, style: AppTypography.cardHeading().copyWith(fontSize: 16)),
          ],
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Text('None specified yet.', style: AppTypography.supporting())
        else
          ...items.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ', style: AppTypography.body(color: color)),
                  Expanded(child: Text(e, style: AppTypography.body())),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _twoColumnLayout({
    required bool isMobile,
    required Widget left,
    required Widget right,
  }) {
    if (isMobile) {
      return Column(
        children: [
          left,
          const SizedBox(height: AppSpacing.md),
          right,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 16),
        Expanded(child: right),
      ],
    );
  }
}

class _AnalysisItemCard extends StatelessWidget {
  const _AnalysisItemCard({
    required this.badge,
    required this.title,
    required this.body,
    this.footnote,
  });

  final Widget badge;
  final String title;
  final String body;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: AppRadius.buttonRadius,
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
                  style:
                      AppTypography.body().copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              badge,
            ],
          ),
          if (body.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(body, style: AppTypography.supporting(color: AppColors.navy)),
          ],
          if (footnote != null && footnote!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              footnote!,
              style: AppTypography.supporting().copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuestionBuilderCard extends StatelessWidget {
  const _QuestionBuilderCard({
    required this.index,
    required this.question,
    required this.onEdit,
    required this.onDelete,
  });

  final int index;
  final ProjectQuestion question;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final mediaUrl = ProjectsApi.resolveMediaUrl(question.imageUrl);

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.lightBlue,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  '$index',
                  style: AppTypography.label(color: AppColors.blue),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge.neutral(question.questionType.label),
                    if (question.aiGenerated)
                      StatusBadge.confirmed('AI Drafted')
                    else
                      StatusBadge.unclear('Custom'),
                    if (question.isRequired)
                      Text(
                        'Required',
                        style: AppTypography.label(color: AppColors.missing),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit question',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 17),
              ),
              IconButton(
                tooltip: 'Delete question',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded,
                    size: 17, color: AppColors.missing),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            question.questionText,
            style: AppTypography.cardHeading().copyWith(fontSize: 16),
          ),
          if (question.developerNote.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(question.developerNote, style: AppTypography.supporting()),
          ],
          if (question.options.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: question.options
                  .map(
                    (opt) => Chip(
                      label: Text(opt),
                      backgroundColor: AppColors.canvas,
                      side: const BorderSide(color: AppColors.border),
                    ),
                  )
                  .toList(),
            ),
          ],
          if (mediaUrl.isNotEmpty) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                mediaUrl,
                height: 160,
                width: 320,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
            if (question.imageCaption.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                question.imageCaption,
                style: AppTypography.supporting(),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
