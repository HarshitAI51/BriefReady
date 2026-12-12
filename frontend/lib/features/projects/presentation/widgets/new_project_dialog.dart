import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../../models/project_model.dart';
import '../../providers/projects_provider.dart';

class NewProjectDialog extends ConsumerStatefulWidget {
  const NewProjectDialog({super.key});

  @override
  ConsumerState<NewProjectDialog> createState() => _NewProjectDialogState();
}

class _NewProjectDialogState extends ConsumerState<NewProjectDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _requestCtrl = TextEditingController();

  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _requestCtrl.dispose();
    super.dispose();
  }

  void _fillSample() {
    setState(() {
      _nameCtrl.text = 'PulseFit Trainer & Booking App';
      _requestCtrl.text =
          'Hi, I am Marcus from PulseFit Studio. We want a mobile app where gym members can book personal trainers, view weekly workout plans, and pay monthly subscriptions. Trainers need a separate view to approve bookings.';
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final ProjectDetail created =
          await ref.read(projectsListProvider.notifier).createProject(
                name: _nameCtrl.text.trim(),
                clientRequest: _requestCtrl.text.trim(),
              );
      if (mounted) {
        Navigator.of(context).pop(created);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.lightBlue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.create_new_folder_outlined,
                      color: AppColors.blue,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Create New Project', style: AppTypography.cardHeading()),
                        Text(
                          'Enter a project name and paste the client message—AI extracts the rest.',
                          style: AppTypography.supporting(),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _fillSample,
                    icon: const Icon(Icons.auto_awesome_rounded, size: 15),
                    label: const Text('Sample'),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_error != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: AppColors.missingBg,
                            borderRadius: AppRadius.buttonRadius,
                          ),
                          child: Text(
                            _error!,
                            style: AppTypography.supporting(color: AppColors.missing),
                          ),
                        ),
                      ],
                      Text('Project Name *', style: AppTypography.label()),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          hintText: 'e.g. NovaCart Order Portal',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().length < 2) ? 'Enter a project name' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text('Client Message *', style: AppTypography.label()),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _requestCtrl,
                        maxLines: 7,
                        decoration: const InputDecoration(
                          hintText:
                              'Paste the client\'s email, chat message, or project idea here...',
                        ),
                        validator: (v) => (v == null || v.trim().length < 10)
                            ? 'Please enter at least 10 characters'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.lightBlue.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.blue.withValues(alpha: 0.16),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              size: 16,
                              color: AppColors.blue,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'AI extracts project type, client info, budget, and deadline from the message—and adds form questions for anything missing.',
                                style: AppTypography.supporting(color: AppColors.navy)
                                    .copyWith(fontSize: 12.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SecondaryButton(
                    label: 'Cancel',
                    onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  PrimaryButton(
                    label: _isSaving ? 'Analyzing...' : 'Analyze & Create',
                    icon: Icons.arrow_forward_rounded,
                    isLoading: _isSaving,
                    onPressed: _submit,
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
