import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../models/project_model.dart';

class LinkStatusBadge extends StatelessWidget {
  const LinkStatusBadge({super.key, required this.status});

  final LinkStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg, IconData icon) = switch (status) {
      LinkStatus.draft => (
          AppColors.secondaryText,
          AppColors.canvas,
          Icons.edit_note_rounded,
        ),
      LinkStatus.shared => (
          AppColors.unclear,
          AppColors.unclearBg,
          Icons.send_rounded,
        ),
      LinkStatus.submitted => (
          AppColors.blue,
          AppColors.lightBlue,
          Icons.check_circle_outline_rounded,
        ),
      LinkStatus.analyzed => (
          AppColors.confirmed,
          AppColors.confirmedBg,
          Icons.auto_awesome_rounded,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pillRadius,
        border: Border.all(color: fg.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              status.label,
              style: AppTypography.label(color: fg),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
