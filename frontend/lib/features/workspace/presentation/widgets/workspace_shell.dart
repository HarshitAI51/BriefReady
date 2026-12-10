import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../analysis/providers/analysis_provider.dart';
import '../../providers/workspace_provider.dart';

class WorkspaceShell extends ConsumerWidget {
  const WorkspaceShell({
    super.key,
    required this.currentPath,
    required this.title,
    required this.child,
    this.actions,
  });

  final String currentPath;
  final String title;
  final Widget child;
  final List<Widget>? actions;

  Future<void> _handleNewAnalysis(BuildContext context, WidgetRef ref) async {
    final hasAnalysis = ref.read(analysisProvider).valueOrNull != null;
    if (hasAnalysis) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Start new analysis?'),
          content: const Text(
            'This will clear the current analysis results and any brief edits.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Clear & Start New'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    ref.read(analysisProvider.notifier).clear();
    ref.read(workspaceProvider.notifier).clear();
    if (context.mounted) context.go('/app');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysis = ref.watch(analysisProvider).valueOrNull;

    final sidebarContent = _SidebarContent(
      currentPath: currentPath,
      hasAnalysis: analysis != null,
      onNewAnalysis: () => _handleNewAnalysis(context, ref),
    );

    return ResponsiveBuilder(
      builder: (context, isMobile, isTablet, isDesktop) {
        return Scaffold(
          backgroundColor: AppColors.canvas,
          drawer: isDesktop ? null : Drawer(child: SafeArea(child: sidebarContent)),
          appBar: isDesktop
              ? null
              : AppBar(
                  backgroundColor: AppColors.white,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  title: Text(title, style: AppTypography.cardHeading()),
                  actions: actions,
                  bottom: const PreferredSize(
                    preferredSize: Size.fromHeight(1),
                    child: Divider(height: 1),
                  ),
                ),
          body: Row(
            children: [
              if (isDesktop)
                Container(
                  width: 260,
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    border: Border(right: BorderSide(color: AppColors.border)),
                  ),
                  child: sidebarContent,
                ),
              Expanded(
                child: Column(
                  children: [
                    if (isDesktop)
                      Container(
                        height: 68,
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        decoration: const BoxDecoration(
                          color: AppColors.white,
                          border: Border(bottom: BorderSide(color: AppColors.border)),
                        ),
                        child: Row(
                          children: [
                            Text(title, style: AppTypography.cardHeading()),
                            const Spacer(),
                            if (actions != null) ...actions!,
                          ],
                        ),
                      ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(isMobile ? 16 : 28),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1020),
                            child: child,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SidebarContent extends StatelessWidget {
  const _SidebarContent({
    required this.currentPath,
    required this.hasAnalysis,
    required this.onNewAnalysis,
  });

  final String currentPath;
  final bool hasAnalysis;
  final VoidCallback onNewAnalysis;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => context.go('/'),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.blue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.layers_rounded, size: 17, color: AppColors.white),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'BriefReady',
                    style: AppTypography.cardHeading().copyWith(fontSize: 17),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onNewAnalysis,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('New analysis'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.navy,
                side: const BorderSide(color: AppColors.border),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'WORKSPACE',
            style: AppTypography.label(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 10),
          _NavItem(
            label: 'Client Request',
            icon: Icons.edit_note_rounded,
            selected: currentPath == '/app',
            onTap: () => context.go('/app'),
          ),
          const SizedBox(height: 6),
          _NavItem(
            label: 'Requirements',
            icon: Icons.fact_check_outlined,
            selected: currentPath == '/app/analysis',
            enabled: hasAnalysis || currentPath == '/app/analysis',
            onTap: () => context.go('/app/analysis'),
          ),
          const SizedBox(height: 6),
          _NavItem(
            label: 'Questions',
            icon: Icons.help_outline_rounded,
            selected: currentPath == '/app/questions',
            enabled: hasAnalysis || currentPath == '/app/questions',
            onTap: () => context.go('/app/questions'),
          ),
          const SizedBox(height: 6),
          _NavItem(
            label: 'Project Brief',
            icon: Icons.article_outlined,
            selected: currentPath == '/app/brief',
            enabled: hasAnalysis || currentPath == '/app/brief',
            onTap: () => context.go('/app/brief'),
          ),
          const Spacer(),
          const Divider(),
          const SizedBox(height: 10),
          Text(
            'Evidence-grounded analysis',
            style: AppTypography.supporting().copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppColors.blue
        : enabled
            ? AppColors.navy
            : AppColors.secondaryText.withValues(alpha: 0.6);

    return Material(
      color: selected ? AppColors.lightBlue : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 10),
              Text(
                label,
                style: AppTypography.supporting(color: color).copyWith(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
