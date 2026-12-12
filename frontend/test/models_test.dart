import 'package:briefready_web/features/projects/models/project_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ProjectDetail parses backend project & questions contract', () {
    final json = {
      'id': 'proj_001',
      'name': 'NovaCart Order Portal',
      'project_type': 'SaaS / Web App',
      'client_name': 'Sarah Jenkins',
      'client_email': 'sarah@novacart.io',
      'client_company': 'NovaCart',
      'deadline': '2026-02-01',
      'budget': '\$6,500',
      'link_status': 'analyzed',
      'share_token': 'abc123token',
      'clarity_score': 88,
      'ai_summary': 'Client confirmed Stripe checkout.',
      'question_count': 1,
      'answered_count': 1,
      'created_at': '2026-01-01T00:00:00Z',
      'updated_at': '2026-01-02T00:00:00Z',
      'submitted_at': '2026-01-02T00:00:00Z',
      'client_request': 'Need an order tracking portal with Stripe.',
      'special_notes': 'Use Stripe Hosted Checkout.',
      'analysis': {
        'confirmed_requirements': [
          {
            'title': 'Stripe Checkout',
            'detail': 'Use Stripe for card payments.',
            'category': 'Payments',
            'evidence': 'with Stripe',
          },
        ],
        'unclear_items': [],
        'missing_items': [],
        'developer_suggestions': [],
        'brief_sections': {
          'overview': 'Order tracking portal.',
          'scope_included': ['Stripe Checkout'],
          'out_of_scope': [],
          'deliverables': ['Web App'],
          'risks_and_assumptions': [],
        },
        'milestones': [
          {
            'id': 'ms_001',
            'title': 'Phase 1: Stripe Setup',
            'description': 'Integrate Stripe Hosted Checkout.',
            'estimated_days': 3.5,
            'tasks': ['Configure keys', 'Verify webhooks'],
            'status': 'in_progress',
          },
        ],
      },
      'questions': [
        {
          'id': 'q_001',
          'project_id': 'proj_001',
          'question_text': 'Approve checkout layout?',
          'question_type': 'approval',
          'options': [],
          'is_required': true,
          'image_url': '/uploads/wireframe.png',
          'image_caption': 'Checkout v1',
          'developer_note': 'Review before coding.',
          'ai_generated': true,
          'order_index': 0,
          'client_answer': 'Approved',
          'client_agreed': true,
          'client_comment': 'Looks great!',
          'answered_at': '2026-01-02T00:00:00Z',
          'created_at': '2026-01-01T00:00:00Z',
        },
      ],
    };

    final project = ProjectDetail.fromJson(json);

    expect(project.id, 'proj_001');
    expect(project.linkStatus, LinkStatus.analyzed);
    expect(project.clarityScore, 88);
    expect(project.analysis.confirmedRequirements.first.title, 'Stripe Checkout');
    expect(project.analysis.milestones.first.title, 'Phase 1: Stripe Setup');
    expect(project.analysis.milestones.first.status, MilestoneStatus.inProgress);
    expect(project.analysis.milestones.first.estimatedDays, 3.5);
    expect(project.questions.first.questionType, QuestionType.approval);
    expect(project.questions.first.clientAgreed, true);
  });
}
