import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../analysis/providers/analysis_provider.dart';
import '../models/question_model.dart';

class QuestionGroupsNotifier extends StateNotifier<List<QuestionGroupModel>> {
  QuestionGroupsNotifier(List<QuestionGroupModel> initial) : super(initial);

  void updateQuestionText(String questionId, String newText) {
    state = [
      for (final group in state)
        group.copyWith(
          questions: [
            for (final q in group.questions)
              if (q.id == questionId) q.copyWith(text: newText) else q,
          ],
        ),
    ];
  }

  void deleteQuestion(String questionId) {
    state = [
      for (final group in state)
        group.copyWith(
          questions: group.questions.where((q) => q.id != questionId).toList(),
        ),
    ].where((g) => g.questions.isNotEmpty).toList();
  }

  String toFormattedText() {
    final buffer = StringBuffer();
    for (final group in state) {
      buffer.writeln(group.title);
      for (final q in group.questions) {
        buffer.writeln('- [${q.priority.label}] ${q.text}');
      }
      buffer.writeln();
    }
    return buffer.toString().trim();
  }
}

final questionGroupsProvider =
    StateNotifierProvider<QuestionGroupsNotifier, List<QuestionGroupModel>>(
  (ref) {
    final analysis = ref.watch(analysisProvider).valueOrNull;
    return QuestionGroupsNotifier(analysis?.questionGroups ?? const []);
  },
);
