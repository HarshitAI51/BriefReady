import '../../brief/models/brief_model.dart';
import '../../questions/models/question_model.dart';
import 'requirement_model.dart';

class AnalysisMetadataModel {
  const AnalysisMetadataModel({
    required this.provider,
    required this.model,
    required this.processingTimeMs,
    required this.degraded,
  });

  final String provider;
  final String model;
  final int processingTimeMs;
  final bool degraded;

  factory AnalysisMetadataModel.fromJson(Map<String, dynamic> json) {
    return AnalysisMetadataModel(
      provider: json['provider'] as String? ?? 'unknown',
      model: json['model'] as String? ?? 'unknown',
      processingTimeMs: (json['processing_time_ms'] as num?)?.toInt() ?? 0,
      degraded: json['degraded'] as bool? ?? false,
    );
  }
}

class AnalysisModel {
  const AnalysisModel({
    required this.analysisId,
    required this.projectType,
    required this.status,
    required this.originalText,
    required this.requirements,
    required this.questionGroups,
    required this.brief,
    required this.metadata,
  });

  final String analysisId;
  final String projectType;
  final String status;
  final String originalText;
  final List<RequirementModel> requirements;
  final List<QuestionGroupModel> questionGroups;
  final ProjectBriefModel brief;
  final AnalysisMetadataModel metadata;

  factory AnalysisModel.fromJson(
    Map<String, dynamic> json, {
    required String originalText,
  }) {
    return AnalysisModel(
      analysisId: json['analysis_id'] as String? ?? '',
      projectType: json['project_type'] as String? ?? 'generic',
      status: json['status'] as String? ?? 'completed',
      originalText: originalText,
      requirements: (json['requirements'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(RequirementModel.fromJson)
          .toList(),
      questionGroups: (json['question_groups'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(QuestionGroupModel.fromJson)
          .toList(),
      brief: ProjectBriefModel.fromJson(
        json['brief'] as Map<String, dynamic>? ?? const {},
      ),
      metadata: AnalysisMetadataModel.fromJson(
        json['metadata'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }
}
