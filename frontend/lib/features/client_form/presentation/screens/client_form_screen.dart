import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../projects/data/projects_api.dart';
import '../../../projects/models/project_model.dart';
import '../../../projects/providers/projects_provider.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/primary_button.dart';

class ClientFormScreen extends ConsumerStatefulWidget {
  const ClientFormScreen({super.key, required this.shareToken});

  final String shareToken;

  @override
  ConsumerState<ClientFormScreen> createState() => _ClientFormScreenState();
}

class _ClientFormScreenState extends ConsumerState<ClientFormScreen> {
  ClientFormView? _form;
  bool _loading = true;
  String? _error;
  bool _submitting = false;
  bool _submittedSuccess = false;

  final Map<String, dynamic> _answers = {};
  final Map<String, bool?> _agreedMap = {};
  final Map<String, TextEditingController> _commentCtrls = {};
  final Map<String, TextEditingController> _textCtrls = {};

  @override
  void initState() {
    super.initState();
    _loadForm();
  }

  @override
  void dispose() {
    for (final c in _commentCtrls.values) {
      c.dispose();
    }
    for (final c in _textCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadForm() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data =
          await ref.read(projectsApiProvider).getClientForm(widget.shareToken);
      for (final q in data.questions) {
        if (q.clientAnswer != null) {
          _answers[q.id] = q.clientAnswer;
        }
        if (q.clientAgreed != null) {
          _agreedMap[q.id] = q.clientAgreed;
        }
        _commentCtrls[q.id] = TextEditingController(text: q.clientComment);
        if (q.questionType == QuestionType.text) {
          _textCtrls[q.id] = TextEditingController(
            text: q.clientAnswer?.toString() ?? '',
          );
        }
      }
      if (mounted) {
        setState(() {
          _form = data;
          _submittedSuccess = data.linkStatus == LinkStatus.submitted ||
              data.linkStatus == LinkStatus.analyzed;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  int _answeredCount(List<ProjectQuestion> questions) {
    int count = 0;
    for (final q in questions) {
      if (_isQuestionAnswered(q)) count++;
    }
    return count;
  }

  bool _isQuestionAnswered(ProjectQuestion q) {
    if (q.questionType == QuestionType.approval) {
      return _agreedMap[q.id] != null;
    }
    if (q.questionType == QuestionType.text) {
      return (_textCtrls[q.id]?.text.trim() ?? '').isNotEmpty;
    }
    final ans = _answers[q.id];
    if (ans == null) return false;
    if (ans is List) return ans.isNotEmpty;
    if (ans is String) return ans.trim().isNotEmpty;
    return true;
  }

  Future<void> _submit() async {
    final form = _form;
    if (form == null) return;

    for (final q in form.questions) {
      if (q.isRequired && !_isQuestionAnswered(q)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please answer required question: "${q.questionText}"'),
            backgroundColor: AppColors.missing,
          ),
        );
        return;
      }
    }

    setState(() => _submitting = true);
    try {
      final payload = form.questions.map((q) {
        dynamic ans = _answers[q.id];
        if (q.questionType == QuestionType.text) {
          ans = _textCtrls[q.id]?.text.trim() ?? '';
        } else if (q.questionType == QuestionType.approval) {
          final agreed = _agreedMap[q.id];
          ans = agreed == true
              ? 'Approved'
              : (agreed == false ? 'Needs Changes' : null);
        }
        return {
          'question_id': q.id,
          'answer': ans,
          'agreed': _agreedMap[q.id],
          'comment': _commentCtrls[q.id]?.text.trim() ?? '',
        };
      }).toList();

      await ref
          .read(projectsApiProvider)
          .submitClientForm(widget.shareToken, payload);
      ref.invalidate(projectsListProvider);
      ref.invalidate(projectDetailProvider(form.projectId));

      if (mounted) {
        setState(() {
          _submitting = false;
          _submittedSuccess = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Submission failed: $e')),
        );
      }
    }
  }

  void _zoomImage(String url, String caption) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      caption.isNotEmpty ? caption : 'Reference Image',
                      style: AppTypography.cardHeading().copyWith(fontSize: 16),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(url, fit: BoxFit.contain),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: _loading
          ? const LoadingState(
              title: 'Loading client clarification form...',
              subtitle: 'Preparing questions and reference materials.',
            )
          : _error != null
              ? ErrorState(message: _error!, onRetry: _loadForm)
              : _submittedSuccess
                  ? _buildSuccessScreen()
                  : _buildFormBody(),
    );
  }

  Widget _buildSuccessScreen() {
    final form = _form!;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AppCard(
            elevated: true,
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: AppColors.confirmedBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColors.confirmed,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Thank you, ${form.clientName}!',
                  style: AppTypography.sectionHeading(isMobile: true)
                      .copyWith(fontSize: 24),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  'Your responses for "${form.projectName}" have been recorded. Your developer now has your confirmed requirements.',
                  style: AppTypography.body(color: AppColors.secondaryText),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: AppRadius.buttonRadius,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'If your developer adds new questions or needs further clarification, this same link will reopen automatically.',
                    style: AppTypography.supporting(),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormBody() {
    final form = _form!;
    final total = form.questions.length;
    final answered = _answeredCount(form.questions);
    final progress = total == 0 ? 0.0 : answered / total;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Brand Strip
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.blue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.layers_rounded,
                        color: AppColors.white, size: 17),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'BRIEFREADY',
                    style: AppTypography.label(color: AppColors.navy)
                        .copyWith(fontSize: 14, letterSpacing: 1.0),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: AppRadius.pillRadius,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      'Client Form',
                      style: AppTypography.label(color: AppColors.secondaryText),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Header Card
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: AppRadius.cardRadius,
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navy.withValues(alpha: 0.05),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 8,
                      decoration: const BoxDecoration(
                        gradient: AppColors.heroGradient,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 10,
                            runSpacing: 6,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.lightBlue,
                                  borderRadius: AppRadius.pillRadius,
                                ),
                                child: Text(
                                  form.projectType,
                                  style:
                                      AppTypography.label(color: AppColors.blue),
                                ),
                              ),
                              if (form.deadline.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.canvas,
                                    borderRadius: AppRadius.pillRadius,
                                    border:
                                        Border.all(color: AppColors.border),
                                  ),
                                  child: Text(
                                    'Target Deadline: ${form.deadline}',
                                    style: AppTypography.label(
                                        color: AppColors.secondaryText),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            form.projectName,
                            style: AppTypography.sectionHeading(isMobile: true)
                                .copyWith(fontSize: 26),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Hi ${form.clientName}, please answer these quick clarification questions so we can finalize your project scope and start building.',
                            style: AppTypography.body(
                                color: AppColors.secondaryText),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Completion Progress',
                                style: AppTypography.label(),
                              ),
                              Text(
                                '$answered of $total answered',
                                style: AppTypography.supporting(),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 7,
                              backgroundColor: AppColors.canvas,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.blue),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Question Cards
              ...List.generate(form.questions.length, (idx) {
                final q = form.questions[idx];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildQuestionCard(idx + 1, q),
                );
              }),

              const SizedBox(height: 8),
              AppCard(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ready to submit?',
                            style: AppTypography.cardHeading()
                                .copyWith(fontSize: 16),
                          ),
                          Text(
                            'Your answers will automatically update the project brief.',
                            style: AppTypography.supporting(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    PrimaryButton(
                      label: _submitting ? 'Submitting...' : 'Submit Responses',
                      icon: Icons.send_rounded,
                      isLoading: _submitting,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionCard(int number, ProjectQuestion q) {
    final mediaUrl = ProjectsApi.resolveMediaUrl(q.imageUrl);

    return AppCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.lightBlue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$number',
                  style: AppTypography.label(color: AppColors.blue),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        text: q.questionText,
                        style: AppTypography.cardHeading().copyWith(fontSize: 17),
                        children: [
                          if (q.isRequired)
                            TextSpan(
                              text: ' *',
                              style: AppTypography.cardHeading()
                                  .copyWith(color: AppColors.missing),
                            ),
                        ],
                      ),
                    ),
                    if (q.developerNote.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(q.developerNote, style: AppTypography.supporting()),
                    ],
                  ],
                ),
              ),
            ],
          ),

          if (mediaUrl.isNotEmpty) ...[
            const SizedBox(height: 14),
            InkWell(
              onTap: () => _zoomImage(mediaUrl, q.imageCaption),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.network(
                      mediaUrl,
                      width: double.infinity,
                      height: 240,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      color: AppColors.canvas,
                      child: Row(
                        children: [
                          const Icon(Icons.zoom_in_rounded,
                              size: 14, color: AppColors.blue),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              q.imageCaption.isNotEmpty
                                  ? '${q.imageCaption} (tap to zoom)'
                                  : 'Reference image (tap to zoom)',
                              style: AppTypography.supporting()
                                  .copyWith(fontSize: 12.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),
          _buildAnswerControl(q),
        ],
      ),
    );
  }

  Widget _buildAnswerControl(ProjectQuestion q) {
    switch (q.questionType) {
      case QuestionType.yesNo:
        final val = _answers[q.id];
        return Row(
          children: [
            Expanded(
              child: _YesNoTile(
                label: 'Yes',
                icon: Icons.check_rounded,
                selected: val == true,
                activeColor: AppColors.confirmed,
                activeBg: AppColors.confirmedBg,
                onTap: () => setState(() => _answers[q.id] = true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _YesNoTile(
                label: 'No',
                icon: Icons.close_rounded,
                selected: val == false,
                activeColor: AppColors.missing,
                activeBg: AppColors.missingBg,
                onTap: () => setState(() => _answers[q.id] = false),
              ),
            ),
          ],
        );

      case QuestionType.singleChoice:
        final current = _answers[q.id]?.toString();
        return Column(
          children: q.options.map((opt) {
            final selected = current == opt;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => setState(() => _answers[q.id] = opt),
                borderRadius: AppRadius.buttonRadius,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.lightBlue : AppColors.canvas,
                    borderRadius: AppRadius.buttonRadius,
                    border: Border.all(
                      color: selected ? AppColors.blue : AppColors.border,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        size: 19,
                        color:
                            selected ? AppColors.blue : AppColors.secondaryText,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          opt,
                          style: AppTypography.body().copyWith(
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );

      case QuestionType.multiChoice:
        final selectedList = (_answers[q.id] is List)
            ? List<String>.from((_answers[q.id] as List).map((e) => e.toString()))
            : <String>[];
        return Column(
          children: q.options.map((opt) {
            final checked = selectedList.contains(opt);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () {
                  setState(() {
                    if (checked) {
                      selectedList.remove(opt);
                    } else {
                      selectedList.add(opt);
                    }
                    _answers[q.id] = selectedList;
                  });
                },
                borderRadius: AppRadius.buttonRadius,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: checked ? AppColors.lightBlue : AppColors.canvas,
                    borderRadius: AppRadius.buttonRadius,
                    border: Border.all(
                      color: checked ? AppColors.blue : AppColors.border,
                      width: checked ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        checked
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        size: 20,
                        color:
                            checked ? AppColors.blue : AppColors.secondaryText,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          opt,
                          style: AppTypography.body().copyWith(
                            fontWeight:
                                checked ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );

      case QuestionType.approval:
        final agreed = _agreedMap[q.id];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _YesNoTile(
                    label: 'Approve & Agree',
                    icon: Icons.thumb_up_outlined,
                    selected: agreed == true,
                    activeColor: AppColors.confirmed,
                    activeBg: AppColors.confirmedBg,
                    onTap: () => setState(() => _agreedMap[q.id] = true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _YesNoTile(
                    label: 'Needs Changes',
                    icon: Icons.rate_review_outlined,
                    selected: agreed == false,
                    activeColor: AppColors.unclear,
                    activeBg: AppColors.unclearBg,
                    onTap: () => setState(() => _agreedMap[q.id] = false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _commentCtrls[q.id],
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Add optional feedback or requested changes...',
              ),
            ),
          ],
        );

      case QuestionType.text:
        return TextField(
          controller: _textCtrls[q.id],
          maxLines: 3,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Type your answer here...',
          ),
        );
    }
  }
}

class _YesNoTile extends StatelessWidget {
  const _YesNoTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.activeBg,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final Color activeBg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.buttonRadius,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? activeBg : AppColors.canvas,
          borderRadius: AppRadius.buttonRadius,
          border: Border.all(
            color: selected ? activeColor : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? activeColor : AppColors.secondaryText,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTypography.body(
                color: selected ? activeColor : AppColors.navy,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
