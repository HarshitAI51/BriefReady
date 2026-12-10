class EvidenceModel {
  const EvidenceModel({
    required this.quote,
    required this.start,
    required this.end,
  });

  final String quote;
  final int start;
  final int end;

  factory EvidenceModel.fromJson(Map<String, dynamic> json) {
    return EvidenceModel(
      quote: json['quote'] as String? ?? '',
      start: (json['start'] as num?)?.toInt() ?? 0,
      end: (json['end'] as num?)?.toInt() ?? 0,
    );
  }
}
