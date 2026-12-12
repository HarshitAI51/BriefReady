import 'package:dio/dio.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../models/project_model.dart';

class ProjectsApi {
  ProjectsApi(this._client);

  final DioClient _client;

  static String resolveMediaUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') ||
        trimmed.startsWith('https://') ||
        trimmed.startsWith('data:')) {
      return trimmed;
    }
    if (trimmed.startsWith('/')) {
      return '${AppConfig.apiBaseUrl}$trimmed';
    }
    return '${AppConfig.apiBaseUrl}/$trimmed';
  }

  Future<List<ProjectSummary>> listProjects() async {
    try {
      final response = await _client.dio.get<List<dynamic>>('/api/v1/projects');
      final list = response.data ?? const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(ProjectSummary.fromJson)
          .toList();
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<ProjectDetail> createProject({
    required String name,
    required String projectType,
    required String clientName,
    required String clientEmail,
    required String clientCompany,
    required String deadline,
    required String budget,
    required String clientRequest,
    required String specialNotes,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/api/v1/projects',
        data: {
          'name': name,
          'project_type': projectType,
          'client_name': clientName,
          'client_email': clientEmail,
          'client_company': clientCompany,
          'deadline': deadline,
          'budget': budget,
          'client_request': clientRequest,
          'special_notes': specialNotes,
        },
      );
      return ProjectDetail.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<ProjectDetail> getProject(String projectId) async {
    try {
      final response =
          await _client.dio.get<Map<String, dynamic>>('/api/v1/projects/$projectId');
      return ProjectDetail.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<ProjectDetail> updateProject(
    String projectId,
    Map<String, dynamic> fields,
  ) async {
    try {
      final response = await _client.dio.patch<Map<String, dynamic>>(
        '/api/v1/projects/$projectId',
        data: fields,
      );
      return ProjectDetail.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> deleteProject(String projectId) async {
    try {
      await _client.dio.delete<void>('/api/v1/projects/$projectId');
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<ProjectDetail> analyzeProject(String projectId) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/api/v1/projects/$projectId/analyze',
        data: {
          'auto_generate_questions': true,
          'replace_ai_questions': true,
        },
      );
      return ProjectDetail.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<List<ProjectQuestion>> generateAiQuestions(
    String projectId,
    String prompt,
  ) async {
    try {
      final response = await _client.dio.post<List<dynamic>>(
        '/api/v1/projects/$projectId/ai-questions',
        data: {'prompt': prompt, 'replace_existing': false},
      );
      final list = response.data ?? const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(ProjectQuestion.fromJson)
          .toList();
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<ProjectQuestion> addQuestion(
    String projectId, {
    required String questionText,
    required QuestionType questionType,
    List<String> options = const [],
    bool isRequired = true,
    String imageUrl = '',
    String imageCaption = '',
    String developerNote = '',
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/api/v1/projects/$projectId/questions',
        data: {
          'question_text': questionText,
          'question_type': questionType.apiValue,
          'options': options,
          'is_required': isRequired,
          'image_url': imageUrl,
          'image_caption': imageCaption,
          'developer_note': developerNote,
          'ai_generated': false,
        },
      );
      return ProjectQuestion.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<ProjectQuestion> updateQuestion(
    String projectId,
    String questionId,
    Map<String, dynamic> fields,
  ) async {
    try {
      final response = await _client.dio.patch<Map<String, dynamic>>(
        '/api/v1/projects/$projectId/questions/$questionId',
        data: fields,
      );
      return ProjectQuestion.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> deleteQuestion(String projectId, String questionId) async {
    try {
      await _client.dio
          .delete<void>('/api/v1/projects/$projectId/questions/$questionId');
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<ProjectDetail> markShared(String projectId) async {
    try {
      final response = await _client.dio
          .post<Map<String, dynamic>>('/api/v1/projects/$projectId/share');
      return ProjectDetail.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<ProjectDetail> reactivateForm(String projectId) async {
    try {
      final response = await _client.dio
          .post<Map<String, dynamic>>('/api/v1/projects/$projectId/reactivate');
      return ProjectDetail.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<ProjectDetail> updateBrief(
    String projectId,
    ProjectBriefSections brief,
  ) async {
    try {
      final response = await _client.dio.patch<Map<String, dynamic>>(
        '/api/v1/projects/$projectId/brief',
        data: brief.toJson(),
      );
      return ProjectDetail.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<({String filename, String markdown})> exportBriefMarkdown(
    String projectId,
  ) async {
    try {
      final response = await _client.dio
          .get<Map<String, dynamic>>('/api/v1/projects/$projectId/export');
      final data = response.data ?? const {};
      return (
        filename: data['filename'] as String? ?? 'project-brief.md',
        markdown: data['markdown'] as String? ?? '',
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<List<ProjectQuestion>> reorderQuestions(
    String projectId,
    List<String> questionIds,
  ) async {
    try {
      final response = await _client.dio.post<List<dynamic>>(
        '/api/v1/projects/$projectId/questions/reorder',
        data: {'question_ids': questionIds},
      );
      final list = response.data ?? const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(ProjectQuestion.fromJson)
          .toList();
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<ProjectDetail> generateMilestones(String projectId) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/api/v1/projects/$projectId/milestones/generate',
      );
      return ProjectDetail.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<ProjectDetail> updateMilestones(
    String projectId,
    List<ProjectMilestone> milestones,
  ) async {
    try {
      final response = await _client.dio.patch<Map<String, dynamic>>(
        '/api/v1/projects/$projectId/milestones',
        data: {
          'milestones': milestones.map((m) => m.toJson()).toList(),
        },
      );
      return ProjectDetail.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<String> uploadBase64Image(String filename, String dataBase64) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/api/v1/uploads/image-base64',
        data: {
          'filename': filename,
          'data_base64': dataBase64,
        },
      );
      return response.data?['url'] as String? ?? '';
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<ClientFormView> getClientForm(String shareToken) async {
    try {
      final response =
          await _client.dio.get<Map<String, dynamic>>('/api/v1/client/$shareToken');
      return ClientFormView.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<ProjectDetail> submitClientForm(
    String shareToken,
    List<Map<String, dynamic>> answers,
  ) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/api/v1/client/$shareToken/submit',
        data: {'answers': answers},
      );
      return ProjectDetail.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  ApiException _mapError(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['detail'] is String) {
      return ApiException(data['detail'] as String, statusCode: e.response?.statusCode);
    }
    return ApiException(
      e.message ?? 'Network error occurred. Please check backend connection.',
      statusCode: e.response?.statusCode,
    );
  }
}
