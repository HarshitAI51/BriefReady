import 'package:briefready_web/features/analysis/models/analysis_model.dart';
import 'package:briefready_web/features/analysis/models/requirement_model.dart';
import 'package:briefready_web/features/questions/models/question_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AnalysisModel parses backend AnalyzeResponse contract', () {
    final json = {
      'analysis_id': 'analysis_001',
      'project_type': 'website',
      'status': 'completed',
      'requirements': [
        {
          'id': 'req_001',
          'title': 'Product pages',
          'description': 'Dedicated product pages.',
          'status': 'confirmed',
          'evidence': {'quote': 'product pages', 'start': 10, 'end': 23},
        },
      ],
      'question_groups': [
        {
          'category': 'functionality',
          'title': 'Features and Functionality',
          'questions': [
            {
              'id': 'q_001',
              'text': 'Which payment gateways should be supported?',
              'category': 'functionality',
              'linked_requirement_ids': ['req_001'],
              'priority': 'high',
              'priority_score': 8.5,
              'priority_reason': 'Impacts checkout scope.',
            },
          ],
        },
      ],
      'brief': {
        'overview': 'E-commerce website',
        'confirmed_scope': ['Product pages'],
        'deliverables': ['Product pages (confirmed)'],
        'timeline': 'To be confirmed',
        'client_responsibilities': [],
        'unresolved_items': ['Payment gateways'],
      },
      'metadata': {
        'provider': 'gemini',
        'model': 'gemini-2.5-flash',
        'processing_time_ms': 1200,
        'degraded': false,
      },
    };

    final model = AnalysisModel.fromJson(
      json,
      originalText: 'I want a product pages website.',
    );

    expect(model.analysisId, 'analysis_001');
    expect(model.requirements.first.status, RequirementStatus.confirmed);
    expect(model.questionGroups.first.questions.first.priority, QuestionPriority.high);
    expect(model.brief.timeline, 'To be confirmed');
    expect(model.metadata.provider, 'gemini');
  });
}
