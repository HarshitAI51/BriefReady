import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/clipboard_helper.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../models/project_model.dart';
import '../../providers/projects_provider.dart';
import '../widgets/app_sidebar_shell.dart';
import '../widgets/link_status_badge.dart';
import '../widgets/new_project_dialog.dart';

class ProjectsDashboardScreen extends ConsumerStatefulWidget {
  const ProjectsDashboardScreen({super.key});

  @override
  ConsumerState<ProjectsDashboardScreen> createState() =>
      _ProjectsDashboardScreenState();
}

class _ProjectsDashboardScreenState
    extends ConsumerState<ProjectsDashboardScreen> {
  String _searchQuery = '';
  String _statusFilter = 'all';
  String _activeSidebarId = 'projects';
  double _leftPanelWidth = 380;

  // Inline Quick Create controllers (for desktop 2-column split panel)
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
  bool _isCreating = false;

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

  Future<void> _openNewProjectDialog() async {
    final created = await showDialog<ProjectDetail>(
      context: context,
      builder: (_) => const NewProjectDialog(),
    );
    if (created != null && mounted) {
      context.go('/app/projects/${created.id}');
    }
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

  void _fillSampleProject() {
    setState(() {
      _nameCtrl.text = 'PulseFit Trainer & Booking App';
      _projectType = 'Mobile App';
      _clientNameCtrl.text = 'Marcus Vance';
      _clientCompanyCtrl.text = 'PulseFit Studio';
      _clientEmailCtrl.text = 'marcus@pulsefit.co';
      _deadlineCtrl.text = '2026-02-20';
      _budgetCtrl.text = '\$8,000';
      _requestCtrl.text =
          'We want a mobile app where gym members can book personal trainers, view weekly workout plans, and pay monthly subscriptions. Trainers need a separate view to approve bookings.';
      _notesCtrl.text =
          'Confirm iOS + Android via Flutter and Stripe vs RevenueCat for subscriptions.';
    });
  }

  Future<void> _submitInlineProject() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isCreating = true);
    try {
      final created =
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
        context.go('/app/projects/${created.id}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not create project: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  void _copyClientLink(ProjectSummary project) {
    final origin = Uri.base.origin;
    final base = origin.startsWith('http') ? origin : 'http://localhost:3000';
    final url = '$base/#/client/${project.shareToken}';
    ClipboardHelper.copyText(
      context,
      url,
      message: 'Client form link copied to clipboard',
    );
  }

  Future<void> _confirmDelete(ProjectSummary project) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Project?'),
        content: Text(
          'Remove "${project.name}" and all its questions and client responses?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.missing),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(projectsListProvider.notifier).deleteProject(project.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectsAsync = ref.watch(projectsListProvider);

    return AppSidebarShell(
      title: 'Projects',
      subtitle: 'Manage client requests, AI analysis, and shareable forms',
      activeNavId: _activeSidebarId,
      navItems: [
        SidebarNavItem(
          id: 'projects',
          label: 'Projects',
          icon: Icons.folder_copy_outlined,
          onTap: () => setState(() => _activeSidebarId = 'projects'),
        ),
        SidebarNavItem(
          id: 'awaiting',
          label: 'Awaiting Client',
          icon: Icons.schedule_rounded,
          onTap: () => setState(() {
            _activeSidebarId = 'awaiting';
            _statusFilter = 'shared';
          }),
        ),
        SidebarNavItem(
          id: 'submitted',
          label: 'Client Submitted',
          icon: Icons.check_circle_outline_rounded,
          onTap: () => setState(() {
            _activeSidebarId = 'submitted';
            _statusFilter = 'submitted';
          }),
        ),
        SidebarNavItem(
          id: 'new',
          label: 'New Project',
          icon: Icons.add_circle_outline_rounded,
          onTap: _openNewProjectDialog,
        ),
        SidebarNavItem(
          id: 'home',
          label: 'Landing Page',
          icon: Icons.home_outlined,
          onTap: () => context.go('/'),
        ),
      ],
      sidebarFooter: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: AppColors.lightBlue,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome_rounded,
                  size: 17, color: AppColors.blue),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SQLite + AI Ready',
                      style: AppTypography.label(color: AppColors.navy)),
                  Text('Local DB active',
                      style: AppTypography.supporting().copyWith(fontSize: 11.5)),
                ],
              ),
            ),
          ],
        ),
      ),
      headerActions: [
        if (MediaQuery.sizeOf(context).width >= 640)
          SizedBox(
            width: 220,
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search projects...',
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
                isDense: true,
                filled: true,
                fillColor: AppColors.white.withValues(alpha: 0.9),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ),
        IconButton(
          tooltip: 'Refresh',
          onPressed: () => ref.read(projectsListProvider.notifier).refresh(),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.white.withValues(alpha: 0.9),
          ),
          icon: const Icon(Icons.refresh_rounded, size: 19),
        ),
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.blue,
          child: Text(
            'DV',
            style: AppTypography.label(color: AppColors.white),
          ),
        ),
      ],
      child: projectsAsync.when(
        loading: () => const LoadingState(
          title: 'Loading your projects...',
          subtitle: 'Fetching saved client projects and clarity statuses.',
        ),
        error: (err, _) => ErrorState(
          message: err.toString(),
          onRetry: () => ref.read(projectsListProvider.notifier).refresh(),
        ),
        data: (projects) => _buildBody(context, projects),
      ),
    );
  }

  Widget _buildBody(BuildContext context, List<ProjectSummary> projects) {
    final filtered = projects.where((p) {
      final matchesQuery = _searchQuery.trim().isEmpty ||
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.clientName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.clientCompany.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesStatus = _statusFilter == 'all' ||
          (_statusFilter == 'submitted' &&
              (p.linkStatus == LinkStatus.submitted ||
                  p.linkStatus == LinkStatus.analyzed)) ||
          p.linkStatus.apiValue == _statusFilter;
      return matchesQuery && matchesStatus;
    }).toList();

    return ResponsiveBuilder(
      builder: (context, isMobile, isTablet, isDesktop) {
        if (!isDesktop) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isMobile) ...[
                  TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Search projects or clients...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 18),
                      isDense: true,
                      filled: true,
                      fillColor: AppColors.white.withValues(alpha: 0.95),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _buildFilterChips(),
                    PrimaryButton(
                      label: 'New Project',
                      icon: Icons.add_rounded,
                      onPressed: _openNewProjectDialog,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildProjectsListCard(filtered, projects, isCompact: true),
              ],
            ),
          );
        }

        // Desktop: Resizable 2-Column Split Layout
        return LayoutBuilder(
          builder: (context, constraints) {
            final maxLeft = (constraints.maxWidth * 0.52).clamp(320.0, 560.0);
            final leftWidth = _leftPanelWidth.clamp(300.0, maxLeft);

            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 6, 24, 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: leftWidth,
                    child: _buildCreateProjectCard(),
                  ),
                  MouseRegion(
                    cursor: SystemMouseCursors.resizeColumn,
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onHorizontalDragUpdate: (details) {
                        setState(() {
                          _leftPanelWidth =
                              (_leftPanelWidth + details.delta.dx)
                                  .clamp(300.0, maxLeft);
                        });
                      },
                      child: SizedBox(
                        width: 20,
                        child: Center(
                          child: Container(
                            width: 4,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.border,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: _buildProjectsListCard(filtered, projects),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCreateProjectCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 16, 12),
              child: Row(
                children: [
                  Text(
                    'Create Project',
                    style: AppTypography.cardHeading().copyWith(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _fillSampleProject,
                    icon: const Icon(Icons.auto_awesome_rounded, size: 15),
                    label: const Text('Sample'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _softField(
                      label: 'Project Name *',
                      controller: _nameCtrl,
                      hint: 'e.g. NovaCart Portal',
                      validator: (v) =>
                          (v == null || v.trim().length < 2) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    Text('Project Type', style: AppTypography.label()),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _projectType,
                      decoration: _softInputDecoration('Select type'),
                      items: _projectTypes
                          .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _projectType = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _softField(
                            label: 'Client Name *',
                            controller: _clientNameCtrl,
                            hint: 'Sarah Jenkins',
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _softField(
                            label: 'Company',
                            controller: _clientCompanyCtrl,
                            hint: 'NovaCart',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _softField(
                            label: 'Deadline',
                            controller: _deadlineCtrl,
                            hint: 'YYYY-MM-DD',
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.calendar_today_rounded,
                                  size: 16),
                              onPressed: _pickDeadline,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _softField(
                            label: 'Budget',
                            controller: _budgetCtrl,
                            hint: '\$5,000',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _softField(
                      label: 'Client Request *',
                      controller: _requestCtrl,
                      hint: 'Paste what the client asked for...',
                      maxLines: 3,
                      validator: (v) => (v == null || v.trim().length < 10)
                          ? 'Enter at least 10 characters'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _softField(
                      label: 'Special Notes',
                      controller: _notesCtrl,
                      hint: 'Internal notes or constraints...',
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 16),
              child: SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  label: _isCreating ? 'Creating...' : 'Create & Open Workspace',
                  icon: Icons.arrow_forward_rounded,
                  isLoading: _isCreating,
                  onPressed: _submitInlineProject,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectsListCard(
    List<ProjectSummary> filtered,
    List<ProjectSummary> allProjects, {
    bool isCompact = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Projects List',
                style: AppTypography.cardHeading().copyWith(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.lightBlue,
                  borderRadius: AppRadius.pillRadius,
                ),
                child: Text(
                  '${filtered.length}',
                  style: AppTypography.label(color: AppColors.blue),
                ),
              ),
              const Spacer(),
              if (!isCompact) _buildFilterChips(),
            ],
          ),
          const SizedBox(height: 18),
          if (allProjects.isEmpty)
            EmptyState(
              title: 'No projects yet',
              subtitle:
                  'Create your first client project on the left to start analyzing requirements.',
              actionLabel: 'Fill Sample Project',
              onAction: _fillSampleProject,
            )
          else if (filtered.isEmpty)
            EmptyState(
              title: 'No matching projects',
              subtitle: 'Try clearing your search or status filter.',
              actionLabel: 'Show All Projects',
              onAction: () => setState(() {
                _searchQuery = '';
                _statusFilter = 'all';
                _activeSidebarId = 'projects';
              }),
            )
          else ...[
            // Table Header
            if (!isCompact)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text('Project',
                          style: AppTypography.label(
                              color: AppColors.secondaryText)),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text('Client',
                          style: AppTypography.label(
                              color: AppColors.secondaryText)),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text('Clarity',
                          style: AppTypography.label(
                              color: AppColors.secondaryText)),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text('Status',
                          style: AppTypography.label(
                              color: AppColors.secondaryText)),
                    ),
                    const SizedBox(width: 8),
                    const SizedBox(width: 84),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            ...List.generate(filtered.length, (index) {
              final p = filtered[index];
              final isZebra = index.isEven;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _ProjectTableRow(
                  project: p,
                  isZebra: isZebra,
                  isCompact: isCompact,
                  onTap: () => context.go('/app/projects/${p.id}'),
                  onCopyLink: () => _copyClientLink(p),
                  onDelete: () => _confirmDelete(p),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      ('all', 'All'),
      ('draft', 'Draft'),
      ('shared', 'Awaiting'),
      ('submitted', 'Submitted'),
    ];
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: filters.map((f) {
        final selected = _statusFilter == f.$1;
        return ChoiceChip(
          selected: selected,
          label: Text(f.$2),
          showCheckmark: false,
          selectedColor: AppColors.lightBlue,
          backgroundColor: const Color(0xFFF3F6FC),
          side: BorderSide(
            color: selected ? AppColors.blue : Colors.transparent,
          ),
          labelStyle: AppTypography.label(
            color: selected ? AppColors.blue : AppColors.secondaryText,
          ),
          onSelected: (_) => setState(() {
            _statusFilter = f.$1;
            _activeSidebarId = f.$1 == 'shared'
                ? 'awaiting'
                : (f.$1 == 'submitted' ? 'submitted' : 'projects');
          }),
        );
      }).toList(),
    );
  }

  Widget _softField({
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
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: validator,
          decoration: _softInputDecoration(hint, suffixIcon: suffixIcon),
        ),
      ],
    );
  }

  InputDecoration _softInputDecoration(String? hint, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF3F6FC),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.blue, width: 1.5),
      ),
    );
  }
}

class _ProjectTableRow extends StatelessWidget {
  const _ProjectTableRow({
    required this.project,
    required this.isZebra,
    required this.isCompact,
    required this.onTap,
    required this.onCopyLink,
    required this.onDelete,
  });

  final ProjectSummary project;
  final bool isZebra;
  final bool isCompact;
  final VoidCallback onTap;
  final VoidCallback onCopyLink;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scoreColor = project.clarityScore >= 80
        ? AppColors.confirmed
        : (project.clarityScore >= 50 ? AppColors.unclear : AppColors.missing);

    return Material(
      color: isZebra ? const Color(0xFFF5F7FC) : AppColors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            project.name,
                            style: AppTypography.body()
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        LinkStatusBadge(status: project.linkStatus),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${project.clientName} • ${project.projectType}',
                      style: AppTypography.supporting(),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          'Clarity ${project.clarityScore}%',
                          style: AppTypography.label(color: scoreColor),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: onCopyLink,
                          icon: const Icon(Icons.link_rounded,
                              size: 18, color: AppColors.blue),
                        ),
                        IconButton(
                          onPressed: onDelete,
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 18, color: AppColors.secondaryText),
                        ),
                      ],
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.name,
                            style: AppTypography.body()
                                .copyWith(fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            project.projectType,
                            style: AppTypography.supporting()
                                .copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.clientName,
                            style: AppTypography.supporting(
                                color: AppColors.navy),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (project.deadline.isNotEmpty)
                            Text(
                              'Due ${project.deadline}',
                              style: AppTypography.supporting()
                                  .copyWith(fontSize: 11.5),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        '${project.clarityScore}%',
                        style: AppTypography.body(color: scoreColor)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: LinkStatusBadge(status: project.linkStatus),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 84,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            tooltip: 'Copy client form link',
                            onPressed: onCopyLink,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            icon: const Icon(Icons.link_rounded,
                                size: 17, color: AppColors.blue),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            tooltip: 'Delete',
                            onPressed: onDelete,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            icon: const Icon(Icons.delete_outline_rounded,
                                size: 17, color: AppColors.secondaryText),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
