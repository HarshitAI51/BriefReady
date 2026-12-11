import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class SidebarNavItem {
  const SidebarNavItem({
    required this.id,
    required this.label,
    required this.icon,
    this.badge,
    required this.onTap,
  });

  final String id;
  final String label;
  final IconData icon;
  final String? badge;
  final VoidCallback onTap;
}

class AppSidebarShell extends StatefulWidget {
  const AppSidebarShell({
    super.key,
    required this.title,
    this.subtitle,
    required this.activeNavId,
    required this.navItems,
    this.headerActions,
    required this.child,
    this.sidebarFooter,
  });

  final String title;
  final String? subtitle;
  final String activeNavId;
  final List<SidebarNavItem> navItems;
  final List<Widget>? headerActions;
  final Widget child;
  final Widget? sidebarFooter;

  @override
  State<AppSidebarShell> createState() => _AppSidebarShellState();
}

class _AppSidebarShellState extends State<AppSidebarShell> {
  double _sidebarWidth = 236;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, isMobile, isTablet, isDesktop) {
        final sidebarContent = _SidebarPanel(
          activeNavId: widget.activeNavId,
          navItems: widget.navItems,
          footer: widget.sidebarFooter,
        );

        final effectiveWidth = _sidebarWidth.clamp(185.0, 320.0);

        return Scaffold(
          drawer: isMobile
              ? Drawer(
                  backgroundColor: const Color(0xFFEEF3FC),
                  child: SafeArea(child: sidebarContent),
                )
              : null,
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFEAF0FB),
                  Color(0xFFF6F8FC),
                  Color(0xFFFFFFFF),
                ],
              ),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  if (!isMobile) ...[
                    SizedBox(
                      width: effectiveWidth,
                      child: sidebarContent,
                    ),
                    MouseRegion(
                      cursor: SystemMouseCursors.resizeColumn,
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onHorizontalDragUpdate: (details) {
                          setState(() {
                            _sidebarWidth = (_sidebarWidth + details.delta.dx)
                                .clamp(185.0, 320.0);
                          });
                        },
                        child: SizedBox(
                          width: 8,
                          child: Center(
                            child: Container(
                              width: 1,
                              color: AppColors.border.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  Expanded(
                    child: Column(
                      children: [
                        _TopHeader(
                          title: widget.title,
                          subtitle: widget.subtitle,
                          showMenuButton: isMobile,
                          actions: widget.headerActions,
                        ),
                        Expanded(child: widget.child),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SidebarPanel extends StatelessWidget {
  const _SidebarPanel({
    required this.activeNavId,
    required this.navItems,
    this.footer,
  });

  final String activeNavId;
  final List<SidebarNavItem> navItems;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 12, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => context.go('/'),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.blue,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.blue.withValues(alpha: 0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.layers_rounded,
                      size: 18,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'BriefReady',
                    style: AppTypography.cardHeading().copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          Expanded(
            child: ListView.separated(
              itemCount: navItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 6),
              itemBuilder: (context, index) {
                final item = navItems[index];
                final isActive = item.id == activeNavId;

                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
                        Navigator.of(context).pop();
                      }
                      item.onTap();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.white.withValues(alpha: 0.92)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: isActive
                            ? [
                                BoxShadow(
                                  color: AppColors.navy.withValues(alpha: 0.06),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            item.icon,
                            size: 18,
                            color: isActive
                                ? AppColors.navy
                                : AppColors.secondaryText,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item.label,
                              style: AppTypography.supporting(
                                color: isActive
                                    ? AppColors.navy
                                    : AppColors.secondaryText,
                              ).copyWith(
                                fontWeight:
                                    isActive ? FontWeight.w700 : FontWeight.w500,
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (item.badge != null) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? AppColors.lightBlue
                                    : AppColors.white.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                item.badge!,
                                style: AppTypography.label(
                                  color: isActive
                                      ? AppColors.blue
                                      : AppColors.secondaryText,
                                ).copyWith(fontSize: 11),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (footer != null) ...[
            const SizedBox(height: 12),
            footer!,
          ],
        ],
      ),
    );
  }
}

class _TopHeader extends StatelessWidget {
  const _TopHeader({
    required this.title,
    this.subtitle,
    required this.showMenuButton,
    this.actions,
  });

  final String title;
  final String? subtitle;
  final bool showMenuButton;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.sectionHeading(isMobile: showMenuButton)
              .copyWith(fontSize: showMenuButton ? 21 : 27),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: AppTypography.supporting(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );

    if (showMenuButton) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Builder(
                  builder: (ctx) => IconButton(
                    onPressed: () => Scaffold.of(ctx).openDrawer(),
                    icon: const Icon(Icons.menu_rounded),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(child: titleBlock),
              ],
            ),
            if (actions != null && actions!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: actions!,
              ),
            ],
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
      child: Row(
        children: [
          Expanded(child: titleBlock),
          if (actions != null && actions!.isNotEmpty) ...[
            const SizedBox(width: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: actions!,
            ),
          ],
        ],
      ),
    );
  }
}
