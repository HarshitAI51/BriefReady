import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../models/requirement_model.dart';
import 'evidence_viewer.dart';

class RequirementCard extends StatelessWidget {
  const RequirementCard({
    super.key,
    required this.requirement,
    required this.originalText,
  });

  final RequirementModel requirement;
  final String originalText;

  @override
  Widget build(BuildContext context) {
    final badge = switch (requirement.status) {
      RequirementStatus.confirmed => StatusBadge.confirmed(),
      RequirementStatus.unclear => StatusBadge.unclear(),
      RequirementStatus.missing => StatusBadge.missing(),
    };

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(requirement.title, style: AppTypography.cardHeading()),
              ),
              const SizedBox(width: 12),
              badge,
            ],
          ),
          if (requirement.description != null &&
              requirement.description!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(requirement.description!, style: AppTypography.supporting()),
          ],
          if (requirement.evidence != null) ...[
            const SizedBox(height: 12),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                showDialog<void>(
                  context: context,
                  builder: (_) => EvidenceViewer(
                    originalText: originalText,
                    evidence: requirement.evidence!,
                    status: requirement.status,
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.format_quote_rounded, size: 18, color: AppColors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '"${requirement.evidence!.quote}"',
                        style: AppTypography.supporting(color: AppColors.navy)
                            .copyWith(fontStyle: FontStyle.italic),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'View in context',
                      style: AppTypography.label(color: AppColors.blue),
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
}
