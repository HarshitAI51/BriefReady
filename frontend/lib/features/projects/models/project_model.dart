enum QuestionType {
  yesNo('yes_no', 'Yes / No'),
  singleChoice('single_choice', 'Single Choice'),
  multiChoice('multi_choice', 'Multiple Choice'),
  text('text', 'Text Answer'),
  approval('approval', 'Image / Design Approval');

  const QuestionType(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static QuestionType fromApi(String? value) {
    return QuestionType.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => QuestionType.text,
    );
  }
}

enum LinkStatus {
  draft('draft', 'Draft'),
  shared('shared', 'Awaiting Client'),
  submitted('submitted', 'Client Submitted'),
  analyzed('analyzed', 'Submitted • AI');

  const LinkStatus(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static LinkStatus fromApi(String? value) {
    return LinkStatus.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => LinkStatus.draft,
    );
  }
}

enum MilestoneStatus {
  planned('planned', 'Planned'),
  inProgress('in_progress', 'In Progress'),
  done('done', 'Done');

  const MilestoneStatus(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static MilestoneStatus fromApi(String? value) {
    return MilestoneStatus.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => MilestoneStatus.planned,
    );
  }
}

class ProjectMilestone {
  const ProjectMilestone({
    required this.id,
    required this.title,
    this.description = '',
    this.estimatedDays = 1.0,
    this.tasks = const [],
    this.status = MilestoneStatus.planned,
  });

  final String id;
  final String title;
  final String description;
  final double estimatedDays;
  final List<String> tasks;
  final MilestoneStatus status;

  ProjectMilestone copyWith({
    String? id,
    String? title,
    String? description,
    double? estimatedDays,
    List<String>? tasks,
    MilestoneStatus? status,
  }) {
    return ProjectMilestone(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      estimatedDays: estimatedDays ?? this.estimatedDays,
      tasks: tasks ?? this.tasks,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'estimated_days': estimatedDays,
      'tasks': tasks,
      'status': status.apiValue,
    };
  }

  factory ProjectMilestone.fromJson(Map<String, dynamic> json) {
    final rawTasks = json['tasks'] as List<dynamic>? ?? const [];
    return ProjectMilestone(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      estimatedDays: (json['estimated_days'] as num?)?.toDouble() ?? 1.0,
      tasks: rawTasks.map((e) => e.toString()).toList(),
      status: MilestoneStatus.fromApi(json['status'] as String?),
    );
  }
}

class ProjectQuestion {
  const ProjectQuestion({
    required this.id,
    required this.projectId,
    required this.questionText,
    required this.questionType,
    this.options = const [],
    this.isRequired = true,
    this.imageUrl = '',
    this.imageCaption = '',
    this.developerNote = '',
    this.aiGenerated = false,
    this.orderIndex = 0,
    this.clientAnswer,
    this.clientAgreed,
    this.clientComment = '',
    this.answeredAt,
    this.createdAt = '',
  });

  final String id;
  final String projectId;
  final String questionText;
  final QuestionType questionType;
  final List<String> options;
  final bool isRequired;
  final String imageUrl;
  final String imageCaption;
  final String developerNote;
  final bool aiGenerated;
  final int orderIndex;
  final dynamic clientAnswer;
  final bool? clientAgreed;
  final String clientComment;
  final String? answeredAt;
  final String createdAt;

  factory ProjectQuestion.fromJson(Map<String, dynamic> json) {
    final rawOpts = json['options'] as List<dynamic>? ?? const [];
    return ProjectQuestion(
      id: json['id'] as String? ?? '',
      projectId: json['project_id'] as String? ?? '',
      questionText: json['question_text'] as String? ?? '',
      questionType: QuestionType.fromApi(json['question_type'] as String?),
      options: rawOpts.map((e) => e.toString()).toList(),
      isRequired: json['is_required'] as bool? ?? true,
      imageUrl: json['image_url'] as String? ?? '',
      imageCaption: json['image_caption'] as String? ?? '',
      developerNote: json['developer_note'] as String? ?? '',
      aiGenerated: json['ai_generated'] as bool? ?? false,
      orderIndex: (json['order_index'] as num?)?.toInt() ?? 0,
      clientAnswer: json['client_answer'],
      clientAgreed: json['client_agreed'] as bool?,
      clientComment: json['client_comment'] as String? ?? '',
      answeredAt: json['answered_at'] as String?,
      createdAt: json['created_at'] as String? ?? '',
    );
  }
}

class ConfirmedRequirementItem {
  const ConfirmedRequirementItem({
    required this.title,
    required this.detail,
    this.category = 'General',
    this.evidence = '',
  });

  final String title;
  final String detail;
  final String category;
  final String evidence;

  factory ConfirmedRequirementItem.fromJson(Map<String, dynamic> json) {
    return ConfirmedRequirementItem(
      title: json['title'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      evidence: json['evidence'] as String? ?? '',
    );
  }
}

class ClarificationGapItem {
  const ClarificationGapItem({
    required this.title,
    required this.reasonOrImpact,
    this.suggestedQuestion = '',
  });

  final String title;
  final String reasonOrImpact;
  final String suggestedQuestion;

  factory ClarificationGapItem.fromJson(Map<String, dynamic> json) {
    return ClarificationGapItem(
      title: json['title'] as String? ?? '',
      reasonOrImpact:
          (json['reason'] ?? json['impact'] ?? '') as String,
      suggestedQuestion: json['suggested_question'] as String? ?? '',
    );
  }
}

class DeveloperSuggestionItem {
  const DeveloperSuggestionItem({
    required this.title,
    required this.recommendation,
    this.priority = 'medium',
  });

  final String title;
  final String recommendation;
  final String priority;

  factory DeveloperSuggestionItem.fromJson(Map<String, dynamic> json) {
    return DeveloperSuggestionItem(
      title: json['title'] as String? ?? '',
      recommendation: json['recommendation'] as String? ?? '',
      priority: json['priority'] as String? ?? 'medium',
    );
  }
}

class ProjectBriefSections {
  const ProjectBriefSections({
    this.overview = '',
    this.scopeIncluded = const [],
    this.outOfScope = const [],
    this.deliverables = const [],
    this.risksAndAssumptions = const [],
  });

  final String overview;
  final List<String> scopeIncluded;
  final List<String> outOfScope;
  final List<String> deliverables;
  final List<String> risksAndAssumptions;

  factory ProjectBriefSections.fromJson(Map<String, dynamic> json) {
    List<String> strList(String key) {
      final list = json[key] as List<dynamic>? ?? const [];
      return list.map((e) => e.toString()).toList();
    }

    return ProjectBriefSections(
      overview: json['overview'] as String? ?? '',
      scopeIncluded: strList('scope_included'),
      outOfScope: strList('out_of_scope'),
      deliverables: strList('deliverables'),
      risksAndAssumptions: strList('risks_and_assumptions'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'overview': overview,
      'scope_included': scopeIncluded,
      'out_of_scope': outOfScope,
      'deliverables': deliverables,
      'risks_and_assumptions': risksAndAssumptions,
    };
  }
}

class ProjectAnalysisData {
  const ProjectAnalysisData({
    this.confirmedRequirements = const [],
    this.unclearItems = const [],
    this.missingItems = const [],
    this.developerSuggestions = const [],
    this.briefSections = const ProjectBriefSections(),
    this.milestones = const [],
  });

  final List<ConfirmedRequirementItem> confirmedRequirements;
  final List<ClarificationGapItem> unclearItems;
  final List<ClarificationGapItem> missingItems;
  final List<DeveloperSuggestionItem> developerSuggestions;
  final ProjectBriefSections briefSections;
  final List<ProjectMilestone> milestones;

  bool get isEmpty =>
      confirmedRequirements.isEmpty &&
      unclearItems.isEmpty &&
      missingItems.isEmpty &&
      developerSuggestions.isEmpty &&
      briefSections.overview.isEmpty &&
      milestones.isEmpty;

  factory ProjectAnalysisData.fromJson(Map<String, dynamic> json) {
    final confirmed = (json['confirmed_requirements'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(ConfirmedRequirementItem.fromJson)
        .toList();
    final unclear = (json['unclear_items'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(ClarificationGapItem.fromJson)
        .toList();
    final missing = (json['missing_items'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(ClarificationGapItem.fromJson)
        .toList();
    final suggestions = (json['developer_suggestions'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(DeveloperSuggestionItem.fromJson)
        .toList();
    final briefJson =
        json['brief_sections'] as Map<String, dynamic>? ?? const {};
    final milestones = (json['milestones'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(ProjectMilestone.fromJson)
        .toList();

    return ProjectAnalysisData(
      confirmedRequirements: confirmed,
      unclearItems: unclear,
      missingItems: missing,
      developerSuggestions: suggestions,
      briefSections: ProjectBriefSections.fromJson(briefJson),
      milestones: milestones,
    );
  }
}

class ProjectSummary {
  const ProjectSummary({
    required this.id,
    required this.name,
    required this.projectType,
    required this.clientName,
    required this.clientEmail,
    required this.clientCompany,
    required this.deadline,
    required this.budget,
    required this.linkStatus,
    required this.shareToken,
    required this.clarityScore,
    required this.aiSummary,
    required this.questionCount,
    required this.answeredCount,
    required this.createdAt,
    required this.updatedAt,
    this.submittedAt,
  });

  final String id;
  final String name;
  final String projectType;
  final String clientName;
  final String clientEmail;
  final String clientCompany;
  final String deadline;
  final String budget;
  final LinkStatus linkStatus;
  final String shareToken;
  final int clarityScore;
  final String aiSummary;
  final int questionCount;
  final int answeredCount;
  final String createdAt;
  final String updatedAt;
  final String? submittedAt;

  factory ProjectSummary.fromJson(Map<String, dynamic> json) {
    return ProjectSummary(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      projectType: json['project_type'] as String? ?? 'Web App',
      clientName: json['client_name'] as String? ?? '',
      clientEmail: json['client_email'] as String? ?? '',
      clientCompany: json['client_company'] as String? ?? '',
      deadline: json['deadline'] as String? ?? '',
      budget: json['budget'] as String? ?? '',
      linkStatus: LinkStatus.fromApi(json['link_status'] as String?),
      shareToken: json['share_token'] as String? ?? '',
      clarityScore: (json['clarity_score'] as num?)?.toInt() ?? 0,
      aiSummary: json['ai_summary'] as String? ?? '',
      questionCount: (json['question_count'] as num?)?.toInt() ?? 0,
      answeredCount: (json['answered_count'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
      submittedAt: json['submitted_at'] as String?,
    );
  }
}

class ProjectDetail extends ProjectSummary {
  const ProjectDetail({
    required super.id,
    required super.name,
    required super.projectType,
    required super.clientName,
    required super.clientEmail,
    required super.clientCompany,
    required super.deadline,
    required super.budget,
    required super.linkStatus,
    required super.shareToken,
    required super.clarityScore,
    required super.aiSummary,
    required super.questionCount,
    required super.answeredCount,
    required super.createdAt,
    required super.updatedAt,
    super.submittedAt,
    required this.clientRequest,
    required this.specialNotes,
    required this.analysis,
    required this.questions,
  });

  final String clientRequest;
  final String specialNotes;
  final ProjectAnalysisData analysis;
  final List<ProjectQuestion> questions;

  factory ProjectDetail.fromJson(Map<String, dynamic> json) {
    final summary = ProjectSummary.fromJson(json);
    final rawAnalysis = json['analysis'] as Map<String, dynamic>? ?? const {};
    final rawQuestions = json['questions'] as List<dynamic>? ?? const [];

    return ProjectDetail(
      id: summary.id,
      name: summary.name,
      projectType: summary.projectType,
      clientName: summary.clientName,
      clientEmail: summary.clientEmail,
      clientCompany: summary.clientCompany,
      deadline: summary.deadline,
      budget: summary.budget,
      linkStatus: summary.linkStatus,
      shareToken: summary.shareToken,
      clarityScore: summary.clarityScore,
      aiSummary: summary.aiSummary,
      questionCount: summary.questionCount,
      answeredCount: summary.answeredCount,
      createdAt: summary.createdAt,
      updatedAt: summary.updatedAt,
      submittedAt: summary.submittedAt,
      clientRequest: json['client_request'] as String? ?? '',
      specialNotes: json['special_notes'] as String? ?? '',
      analysis: ProjectAnalysisData.fromJson(rawAnalysis),
      questions: rawQuestions
          .whereType<Map<String, dynamic>>()
          .map(ProjectQuestion.fromJson)
          .toList(),
    );
  }
}

class ClientFormView {
  const ClientFormView({
    required this.projectId,
    required this.projectName,
    required this.projectType,
    required this.clientName,
    required this.clientCompany,
    required this.deadline,
    required this.aiSummary,
    required this.linkStatus,
    this.submittedAt,
    this.questions = const [],
  });

  final String projectId;
  final String projectName;
  final String projectType;
  final String clientName;
  final String clientCompany;
  final String deadline;
  final String aiSummary;
  final LinkStatus linkStatus;
  final String? submittedAt;
  final List<ProjectQuestion> questions;

  factory ClientFormView.fromJson(Map<String, dynamic> json) {
    final rawQuestions = json['questions'] as List<dynamic>? ?? const [];
    return ClientFormView(
      projectId: json['project_id'] as String? ?? '',
      projectName: json['project_name'] as String? ?? '',
      projectType: json['project_type'] as String? ?? 'Web App',
      clientName: json['client_name'] as String? ?? '',
      clientCompany: json['client_company'] as String? ?? '',
      deadline: json['deadline'] as String? ?? '',
      aiSummary: json['ai_summary'] as String? ?? '',
      linkStatus: LinkStatus.fromApi(json['link_status'] as String?),
      submittedAt: json['submitted_at'] as String?,
      questions: rawQuestions
          .whereType<Map<String, dynamic>>()
          .map(ProjectQuestion.fromJson)
          .toList(),
    );
  }
}
