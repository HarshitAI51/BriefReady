import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../models/evidence_model.dart';
import '../../models/requirement_model.dart';

class EvidenceViewer extends StatelessWidget {
  const EvidenceViewer({
    super.key,
    required this.originalText,
    required this.evidence,
    required this.status,
  });

  final String originalText;
  final EvidenceModel evidence;
  final RequirementStatus status;

  @override
  Widget build(BuildContext context) {
    final safeStart = evidence.start.clamp(0, originalText.length);
    final safeEnd = evidence.end.clamp(safeStart, originalText.length);
    final highlightColor = status == RequirementStatus.confirmed
        ? AppColors.confirmedBg
        : AppColors.unclearBg;

    return AlertDialog(
      title: const Text('Source Evidence in Context'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: RichText(
              text: TextSpan(
                style: AppTypography.body(),
                children: [
                  TextSpan(text: originalText.substring(0, safeStart)),
                  TextSpan(
                    text: originalText.substring(safeStart, safeEnd),
                    style: TextStyle(
                      backgroundColor: highlightColor,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  TextSpan(text: originalText.substring(safeEnd)),
                ],
              ),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
