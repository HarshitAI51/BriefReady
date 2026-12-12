import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../data/projects_api.dart';
import '../models/project_model.dart';

final dioClientProvider = Provider<DioClient>((ref) => DioClient());

final projectsApiProvider = Provider<ProjectsApi>((ref) {
  return ProjectsApi(ref.watch(dioClientProvider));
});

final projectsListProvider =
    AsyncNotifierProvider<ProjectsListNotifier, List<ProjectSummary>>(
  ProjectsListNotifier.new,
);

class ProjectsListNotifier extends AsyncNotifier<List<ProjectSummary>> {
  @override
  Future<List<ProjectSummary>> build() async {
    return ref.read(projectsApiProvider).listProjects();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(projectsApiProvider).listProjects(),
    );
  }

  Future<ProjectDetail> createProject({
    required String name,
    String projectType = 'Auto-detect',
    String clientName = '',
    String clientEmail = '',
    String clientCompany = '',
    String deadline = '',
    String budget = '',
    required String clientRequest,
    String specialNotes = '',
    bool autoAnalyze = true,
  }) async {
    var created = await ref.read(projectsApiProvider).createProject(
          name: name,
          projectType: projectType,
          clientName: clientName,
          clientEmail: clientEmail,
          clientCompany: clientCompany,
          deadline: deadline,
          budget: budget,
          clientRequest: clientRequest,
          specialNotes: specialNotes,
        );
    if (autoAnalyze) {
      created = await ref.read(projectsApiProvider).analyzeProject(created.id);
    }
    await refresh();
    return created;
  }

  Future<void> deleteProject(String projectId) async {
    await ref.read(projectsApiProvider).deleteProject(projectId);
    await refresh();
  }
}

final projectDetailProvider = AutoDisposeAsyncNotifierProviderFamily<
    ProjectDetailNotifier, ProjectDetail, String>(
  ProjectDetailNotifier.new,
);

class ProjectDetailNotifier
    extends AutoDisposeFamilyAsyncNotifier<ProjectDetail, String> {
  @override
  Future<ProjectDetail> build(String arg) async {
    return ref.read(projectsApiProvider).getProject(arg);
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(
      () => ref.read(projectsApiProvider).getProject(arg),
    );
    ref.invalidate(projectsListProvider);
  }

  Future<void> analyzeWithAi() async {
    final updated = await ref.read(projectsApiProvider).analyzeProject(arg);
    state = AsyncValue.data(updated);
    ref.invalidate(projectsListProvider);
  }

  Future<void> generateQuestionsFromPrompt(String prompt) async {
    await ref.read(projectsApiProvider).generateAiQuestions(arg, prompt);
    await refresh();
  }

  Future<void> addQuestion({
    required String questionText,
    required QuestionType questionType,
    List<String> options = const [],
    bool isRequired = true,
    String imageUrl = '',
    String imageCaption = '',
    String developerNote = '',
  }) async {
    await ref.read(projectsApiProvider).addQuestion(
          arg,
          questionText: questionText,
          questionType: questionType,
          options: options,
          isRequired: isRequired,
          imageUrl: imageUrl,
          imageCaption: imageCaption,
          developerNote: developerNote,
        );
    await refresh();
  }

  Future<void> updateQuestion(
    String questionId,
    Map<String, dynamic> fields,
  ) async {
    await ref.read(projectsApiProvider).updateQuestion(arg, questionId, fields);
    await refresh();
  }

  Future<void> deleteQuestion(String questionId) async {
    await ref.read(projectsApiProvider).deleteQuestion(arg, questionId);
    await refresh();
  }

  Future<void> updateProjectFields(Map<String, dynamic> fields) async {
    final updated =
        await ref.read(projectsApiProvider).updateProject(arg, fields);
    state = AsyncValue.data(updated);
    ref.invalidate(projectsListProvider);
  }

  Future<ProjectDetail> markShared() async {
    final updated = await ref.read(projectsApiProvider).markShared(arg);
    state = AsyncValue.data(updated);
    ref.invalidate(projectsListProvider);
    return updated;
  }

  Future<ProjectDetail> reactivateForm() async {
    final updated = await ref.read(projectsApiProvider).reactivateForm(arg);
    state = AsyncValue.data(updated);
    ref.invalidate(projectsListProvider);
    return updated;
  }

  Future<ProjectDetail> updateBrief(ProjectBriefSections brief) async {
    final updated =
        await ref.read(projectsApiProvider).updateBrief(arg, brief);
    state = AsyncValue.data(updated);
    ref.invalidate(projectsListProvider);
    return updated;
  }

  Future<({String filename, String markdown})> exportBriefMarkdown() {
    return ref.read(projectsApiProvider).exportBriefMarkdown(arg);
  }

  Future<void> reorderQuestions(List<String> questionIds) async {
    await ref.read(projectsApiProvider).reorderQuestions(arg, questionIds);
    await refresh();
  }

  Future<ProjectDetail> generateMilestones() async {
    final updated =
        await ref.read(projectsApiProvider).generateMilestones(arg);
    state = AsyncValue.data(updated);
    ref.invalidate(projectsListProvider);
    return updated;
  }

  Future<ProjectDetail> updateMilestones(
    List<ProjectMilestone> milestones,
  ) async {
    final updated =
        await ref.read(projectsApiProvider).updateMilestones(arg, milestones);
    state = AsyncValue.data(updated);
    ref.invalidate(projectsListProvider);
    return updated;
  }
}
