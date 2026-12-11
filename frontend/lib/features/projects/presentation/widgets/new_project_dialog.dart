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
  final _clientNameCtrl = TextEditingController();
  final _clientCompanyCtrl = TextEditingController();
  final _clientEmailCtrl = TextEditingController();
  final _deadlineCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  final _requestCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String _projectType = 'SaaS / Web App';
  bool _isSaving = false;
  String? _error;

  static const _projectTypes = [
    'SaaS / Web App',
    'Mobile App',
    'E-Commerce',
    'AI / Automation',
    'API / Backend',
    'Design / Branding',
    'Other',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _clientNameCtrl.dispose();
    _clientCompanyCtrl.dispose();
    _clientEmailCtrl.dispose();
    _deadlineCtrl.dispose();
    _budgetCtrl.dispose();
    _requestCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 21)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked != null) {
      final mm = picked.month.toString().padLeft(2, '0');
      final dd = picked.day.toString().padLeft(2, '0');
      _deadlineCtrl.text = '${picked.year}-$mm-$dd';
    }
  }

  void _fillSample() {
    setState(() {
      _nameCtrl.text = 'PulseFit Trainer & Booking App';
      _projectType = 'Mobile App';
      _clientNameCtrl.text = 'Marcus Vance';
      _clientCompanyCtrl.text = 'PulseFit Studio';
      _clientEmailCtrl.text = 'marcus@pulsefit.co';
      _deadlineCtrl.text = '2026-02-20';
      _budgetCtrl.text = '\$8,000';
      _requestCtrl.text =
          'We want a mobile app where gym members can book personal trainers, view weekly workout plans, and pay monthly subscriptions. Trainers need a separate view to approve bookings. Needs a clean dark/light UI and push reminders.';
      _notesCtrl.text =
          'Confirm iOS + Android via Flutter, Stripe vs RevenueCat for subscriptions, and whether trainer payouts happen in-app.';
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
                projectType: _projectType,
                clientName: _clientNameCtrl.text.trim(),
                clientEmail: _clientEmailCtrl.text.trim(),
                clientCompany: _clientCompanyCtrl.text.trim(),
                deadline: _deadlineCtrl.text.trim(),
                budget: _budgetCtrl.text.trim(),
                clientRequest: _requestCtrl.text.trim(),
                specialNotes: _notesCtrl.text.trim(),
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
    final isWide = MediaQuery.sizeOf(context).width >= 700;

    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 780),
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
                          'Save client details, raw request, and notes to your workspace.',
                          style: AppTypography.supporting(),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _fillSample,
                    icon: const Icon(Icons.auto_awesome_rounded, size: 15),
                    label: const Text('Fill Sample'),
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
                      _twoCol(
                        isWide,
                        _field(
                          label: 'Project Name *',
                          controller: _nameCtrl,
                          hint: 'e.g. NovaCart Order Portal',
                          validator: (v) =>
                              (v == null || v.trim().length < 2) ? 'Enter a project name' : null,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Project Type', style: AppTypography.label()),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              value: _projectType,
                              items: _projectTypes
                                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _projectType = v);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _twoCol(
                        isWide,
                        _field(
                          label: 'Client Name *',
                          controller: _clientNameCtrl,
                          hint: 'e.g. Sarah Jenkins',
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'Enter client name' : null,
                        ),
                        _field(
                          label: 'Client Company',
                          controller: _clientCompanyCtrl,
                          hint: 'e.g. NovaCart Retail',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _twoCol(
                        isWide,
                        _field(
                          label: 'Client Email / Contact',
                          controller: _clientEmailCtrl,
                          hint: 'e.g. sarah@novacart.io',
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: _field(
                                label: 'Target Deadline',
                                controller: _deadlineCtrl,
                                hint: 'YYYY-MM-DD',
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.calendar_today_rounded, size: 17),
                                  onPressed: _pickDeadline,
                                  tooltip: 'Pick date',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _field(
                                label: 'Budget',
                                controller: _budgetCtrl,
                                hint: 'e.g. \$5,000',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _field(
                        label: 'Client Request / Raw Message *',
                        controller: _requestCtrl,
                        hint: 'Paste the client\'s email, chat message, or project idea here...',
                        maxLines: 5,
                        validator: (v) => (v == null || v.trim().length < 10)
                            ? 'Please enter at least 10 characters'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _field(
                        label: 'Developer Special Notes (Internal)',
                        controller: _notesCtrl,
                        hint: 'Tech stack preferences, risks to watch, or internal reminders...',
                        maxLines: 2,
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
                    label: 'Create Project',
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

  Widget _twoCol(bool isWide, Widget left, Widget right) {
    if (!isWide) {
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

  Widget _field({
    required String label,
    required TextEditingController controller,
    String? hint,
    int maxLines = 1,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.label()),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}
