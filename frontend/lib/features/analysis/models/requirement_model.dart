import 'evidence_model.dart';

enum RequirementStatus {
  confirmed,
  unclear,
  missing;

  static RequirementStatus fromString(String value) {
    return switch (value.toLowerCase()) {
      'confirmed' => RequirementStatus.confirmed,
      'unclear' => RequirementStatus.unclear,
      _ => RequirementStatus.missing,
    };
  }

  String get label => switch (this) {
        RequirementStatus.confirmed => 'Confirmed',
        RequirementStatus.unclear => 'Unclear',
        RequirementStatus.missing => 'Missing',
      };
}

class RequirementModel {
  const RequirementModel({
    required this.id,
    required this.title,
    this.description,
    required this.status,
    this.evidence,
  });

  final String id;
  final String title;
  final String? description;
  final RequirementStatus status;
  final EvidenceModel? evidence;

  factory RequirementModel.fromJson(Map<String, dynamic> json) {
    final rawEvidence = json['evidence'];
    return RequirementModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      status: RequirementStatus.fromString(json['status'] as String? ?? 'missing'),
      evidence: rawEvidence is Map<String, dynamic>
          ? EvidenceModel.fromJson(rawEvidence)
          : null,
    );
  }
}
