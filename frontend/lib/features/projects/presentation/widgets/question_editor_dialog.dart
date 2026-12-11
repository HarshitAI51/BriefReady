import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../../data/projects_api.dart';
import '../../models/project_model.dart';

class QuestionEditorResult {
  const QuestionEditorResult({
    required this.questionText,
    required this.questionType,
    required this.options,
    required this.isRequired,
    required this.imageUrl,
    required this.imageCaption,
    required this.developerNote,
  });

  final String questionText;
  final QuestionType questionType;
  final List<String> options;
  final bool isRequired;
  final String imageUrl;
  final String imageCaption;
  final String developerNote;
}

class QuestionEditorDialog extends StatefulWidget {
  const QuestionEditorDialog({super.key, this.existing});

  final ProjectQuestion? existing;

  @override
  State<QuestionEditorDialog> createState() => _QuestionEditorDialogState();
}

class _QuestionEditorDialogState extends State<QuestionEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _questionCtrl;
  late final TextEditingController _optionsCtrl;
  late final TextEditingController _imageUrlCtrl;
  late final TextEditingController _imageCaptionCtrl;
  late final TextEditingController _noteCtrl;

  late QuestionType _type;
  late bool _isRequired;

  // Clean SVG/PNG-free placeholder wireframe URLs or user-supplied URLs
  static const _sampleImages = [
    (
      label: 'Dashboard UI Mockup',
      url: 'https://placehold.co/800x450/EAF2FF/172B4D?text=Dashboard+Layout+Wireframe+v1',
    ),
    (
      label: 'Checkout Flow',
      url: 'https://placehold.co/800x450/E8F5EF/16865D?text=Stripe+Checkout+Flow+Reference',
    ),
    (
      label: 'Mobile App Screen',
      url: 'https://placehold.co/600x800/FEF5E7/172B4D?text=Mobile+Home+Screen+Concept',
    ),
  ];

  @override
  void initState() {
    super.initState();
    final q = widget.existing;
    _questionCtrl = TextEditingController(text: q?.questionText ?? '');
    _optionsCtrl = TextEditingController(
      text: (q?.options ?? const ['Option A', 'Option B']).join('\n'),
    );
    _imageUrlCtrl = TextEditingController(text: q?.imageUrl ?? '');
    _imageCaptionCtrl = TextEditingController(text: q?.imageCaption ?? '');
    _noteCtrl = TextEditingController(text: q?.developerNote ?? '');
    _type = q?.questionType ?? QuestionType.yesNo;
    _isRequired = q?.isRequired ?? true;
  }

  @override
  void dispose() {
    _questionCtrl.dispose();
    _optionsCtrl.dispose();
    _imageUrlCtrl.dispose();
    _imageCaptionCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  bool get _needsOptions =>
      _type == QuestionType.singleChoice || _type == QuestionType.multiChoice;

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final opts = _needsOptions
        ? _optionsCtrl.text
            .split('\n')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];

    Navigator.of(context).pop(
      QuestionEditorResult(
        questionText: _questionCtrl.text.trim(),
        questionType: _type,
        options: opts,
        isRequired: _isRequired,
        imageUrl: _imageUrlCtrl.text.trim(),
        imageCaption: _imageCaptionCtrl.text.trim(),
        developerNote: _noteCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final previewUrl = ProjectsApi.resolveMediaUrl(_imageUrlCtrl.text);

    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 760),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 16, 14),
              child: Row(
                children: [
                  Icon(
                    widget.existing == null
                        ? Icons.add_circle_outline_rounded
                        : Icons.edit_outlined,
                    color: AppColors.blue,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.existing == null
                          ? 'Add Client Question'
                          : 'Edit Question',
                      style: AppTypography.cardHeading(),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Question Type', style: AppTypography.label()),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: QuestionType.values.map((t) {
                          final selected = _type == t;
                          return ChoiceChip(
                            selected: selected,
                            label: Text(t.label),
                            avatar: Icon(_iconForType(t), size: 15),
                            selectedColor: AppColors.lightBlue,
                            labelStyle: AppTypography.supporting(
                              color: selected ? AppColors.blue : AppColors.navy,
                            ).copyWith(fontWeight: FontWeight.w600),
                            onSelected: (_) => setState(() => _type = t),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Text('Question *', style: AppTypography.label()),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _questionCtrl,
                        maxLines: 2,
                        validator: (v) => (v == null || v.trim().length < 3)
                            ? 'Enter a clear question'
                            : null,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Do you approve this checkout layout?',
                        ),
                      ),
                      if (_needsOptions) ...[
                        const SizedBox(height: 16),
                        Text(
                          'Answer Options (one per line)',
                          style: AppTypography.label(),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _optionsCtrl,
                          maxLines: 4,
                          validator: (v) {
                            if (!_needsOptions) return null;
                            final lines = (v ?? '')
                                .split('\n')
                                .where((e) => e.trim().isNotEmpty)
                                .toList();
                            return lines.length < 2
                                ? 'Add at least 2 options'
                                : null;
                          },
                          decoration: const InputDecoration(
                            hintText: 'Stripe\nRazorpay\nPayPal',
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Text(
                        'Developer Note (shown below question)',
                        style: AppTypography.label(),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _noteCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Optional context to help the client decide...',
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.canvas,
                          borderRadius: AppRadius.buttonRadius,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.image_outlined,
                                    size: 16, color: AppColors.blue),
                                const SizedBox(width: 8),
                                Text(
                                  'Reference Image (Optional)',
                                  style: AppTypography.label(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _imageUrlCtrl,
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                hintText: 'Paste image URL (https://...) or pick a sample below',
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: _sampleImages
                                  .map(
                                    (s) => ActionChip(
                                      label: Text(s.label,
                                          style: const TextStyle(fontSize: 12)),
                                      avatar: const Icon(Icons.auto_awesome_rounded,
                                          size: 13),
                                      onPressed: () {
                                        setState(() {
                                          _imageUrlCtrl.text = s.url;
                                          if (_imageCaptionCtrl.text.isEmpty) {
                                            _imageCaptionCtrl.text = s.label;
                                          }
                                        });
                                      },
                                    ),
                                  )
                                  .toList(),
                            ),
                            if (previewUrl.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  previewUrl,
                                  height: 140,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    height: 60,
                                    alignment: Alignment.center,
                                    color: AppColors.missingBg,
                                    child: Text(
                                      'Unable to load preview image',
                                      style: AppTypography.supporting(
                                          color: AppColors.missing),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _imageCaptionCtrl,
                                decoration: const InputDecoration(
                                  hintText: 'Image caption (e.g. Checkout Screen v1)',
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Required Question',
                          style: AppTypography.body().copyWith(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Client must answer this before submitting the form.',
                          style: AppTypography.supporting(),
                        ),
                        value: _isRequired,
                        onChanged: (v) => setState(() => _isRequired = v),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SecondaryButton(
                    label: 'Cancel',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  PrimaryButton(
                    label: widget.existing == null ? 'Add Question' : 'Save Changes',
                    icon: Icons.check_rounded,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForType(QuestionType type) {
    switch (type) {
      case QuestionType.yesNo:
        return Icons.toggle_on_outlined;
      case QuestionType.singleChoice:
        return Icons.radio_button_checked_rounded;
      case QuestionType.multiChoice:
        return Icons.check_box_outlined;
      case QuestionType.text:
        return Icons.notes_rounded;
      case QuestionType.approval:
        return Icons.add_photo_alternate_outlined;
    }
  }
}
