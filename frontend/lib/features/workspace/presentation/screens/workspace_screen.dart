import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../analysis/providers/analysis_provider.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../../providers/workspace_provider.dart';
import '../widgets/workspace_shell.dart';

class WorkspaceScreen extends ConsumerStatefulWidget {
  const WorkspaceScreen({super.key});

  @override
  ConsumerState<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends ConsumerState<WorkspaceScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  static const _projectTypes = <(String?, String)>[
    (null, 'Auto-detect project type'),
    ('website', 'Website Development'),
    ('ui_ux', 'UI/UX Design'),
    ('mobile_app', 'Mobile Application'),
    ('graphic_design', 'Graphic Design'),
    ('video_editing', 'Video Editing'),
    ('generic', 'Generic Project'),
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(workspaceProvider).text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final state = ref.read(workspaceProvider);
    final ok = await ref.read(analysisProvider.notifier).analyze(
          text: state.text.trim(),
          projectType: state.projectType,
        );
    if (ok && mounted) {
      context.go('/app/analysis');
    }
  }

  @override
  Widget build(BuildContext context) {
    final workspace = ref.watch(workspaceProvider);
    final analysisState = ref.watch(analysisProvider);
    final isLoading = analysisState.isLoading;

    return WorkspaceShell(
      currentPath: '/app',
      title: 'New Analysis',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Let's understand your project.",
              style: AppTypography.sectionHeading(isMobile: false).copyWith(fontSize: 30),
            ),
            const SizedBox(height: 8),
            Text(
              "Paste the client's original message below. We'll extract requirements, verify evidence, and surface decisions that need clarification.",
              style: AppTypography.body(color: AppColors.secondaryText),
            ),
            const SizedBox(height: AppSpacing.md),
            if (analysisState.hasError) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.missingBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.missing.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, color: AppColors.missing, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        analysisState.error.toString(),
                        style: AppTypography.supporting(color: AppColors.missing),
                      ),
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
                      Text('CLIENT REQUEST', style: AppTypography.label(color: AppColors.secondaryText)),
                      const Spacer(),
                      Text(
                        '${workspace.text.trim().length} / ${InputValidators.maxLength}',
                        style: AppTypography.supporting().copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _controller,
                    maxLines: 8,
                    minLines: 6,
                    validator: InputValidators.validateClientMessage,
                    onChanged: (value) => ref.read(workspaceProvider.notifier).setText(value),
                    decoration: const InputDecoration(
                      hintText:
                          'e.g. I need a modern e-commerce website for my clothing brand. It should have product pages and payment functionality. Finish it ASAP.',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: 14,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 260,
                        child: DropdownButtonFormField<String?>(
                          initialValue: workspace.projectType,
                          decoration: const InputDecoration(
                            labelText: 'Project category',
                            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                          items: [
                            for (final item in _projectTypes)
                              DropdownMenuItem<String?>(
                                value: item.$1,
                                child: Text(item.$2),
                              ),
                          ],
                          onChanged: isLoading
                              ? null
                              : (val) => ref.read(workspaceProvider.notifier).setProjectType(val),
                        ),
                      ),
                      SecondaryButton(
                        label: 'Use example request',
                        icon: Icons.auto_awesome_outlined,
                        onPressed: isLoading
                            ? null
                            : () {
                                ref.read(workspaceProvider.notifier).loadExample();
                                _controller.text = ref.read(workspaceProvider).text;
                              },
                      ),
                      PrimaryButton(
                        label: 'Analyze request',
                        icon: Icons.arrow_forward_rounded,
                        isLoading: isLoading,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
