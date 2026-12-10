enum QuestionPriority {
  high,
  medium,
  low;

  static QuestionPriority fromString(String value) {
    return switch (value.toLowerCase()) {
      'high' => QuestionPriority.high,
      'medium' => QuestionPriority.medium,
      _ => QuestionPriority.low,
    };
  }

  String get label => switch (this) {
        QuestionPriority.high => 'High',
        QuestionPriority.medium => 'Medium',
        QuestionPriority.low => 'Low',
      };
}

class ClarificationQuestionModel {
  const ClarificationQuestionModel({
    required this.id,
    required this.text,
    required this.category,
    required this.linkedRequirementIds,
    required this.priority,
    required this.priorityScore,
    required this.priorityReason,
  });

  final String id;
  final String text;
  final String category;
  final List<String> linkedRequirementIds;
  final QuestionPriority priority;
  final double priorityScore;
  final String priorityReason;

  ClarificationQuestionModel copyWith({
    String? text,
    String? category,
  }) {
    return ClarificationQuestionModel(
      id: id,
      text: text ?? this.text,
      category: category ?? this.category,
      linkedRequirementIds: linkedRequirementIds,
      priority: priority,
      priorityScore: priorityScore,
      priorityReason: priorityReason,
    );
  }

  factory ClarificationQuestionModel.fromJson(Map<String, dynamic> json) {
    return ClarificationQuestionModel(
      id: json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      category: json['category'] as String? ?? 'project_scope',
      linkedRequirementIds: (json['linked_requirement_ids'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      priority: QuestionPriority.fromString(json['priority'] as String? ?? 'medium'),
      priorityScore: (json['priority_score'] as num?)?.toDouble() ?? 5.0,
      priorityReason: json['priority_reason'] as String? ?? '',
    );
  }
}

class QuestionGroupModel {
  const QuestionGroupModel({
    required this.category,
    required this.title,
    required this.questions,
  });

  final String category;
  final String title;
  final List<ClarificationQuestionModel> questions;

  QuestionGroupModel copyWith({List<ClarificationQuestionModel>? questions}) {
    return QuestionGroupModel(
      category: category,
      title: title,
      questions: questions ?? this.questions,
    );
  }

  factory QuestionGroupModel.fromJson(Map<String, dynamic> json) {
    return QuestionGroupModel(
      category: json['category'] as String? ?? 'project_scope',
      title: json['title'] as String? ?? 'Project Scope',
      questions: (json['questions'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ClarificationQuestionModel.fromJson)
          .toList(),
    );
  }
}
