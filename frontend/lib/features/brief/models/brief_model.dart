class ProjectBriefModel {
  const ProjectBriefModel({
    required this.overview,
    required this.confirmedScope,
    required this.deliverables,
    required this.timeline,
    required this.clientResponsibilities,
    required this.unresolvedItems,
  });

  final String overview;
  final List<String> confirmedScope;
  final List<String> deliverables;
  final String timeline;
  final List<String> clientResponsibilities;
  final List<String> unresolvedItems;

  ProjectBriefModel copyWith({
    String? overview,
    List<String>? confirmedScope,
    List<String>? deliverables,
    String? timeline,
    List<String>? clientResponsibilities,
    List<String>? unresolvedItems,
  }) {
    return ProjectBriefModel(
      overview: overview ?? this.overview,
      confirmedScope: confirmedScope ?? this.confirmedScope,
      deliverables: deliverables ?? this.deliverables,
      timeline: timeline ?? this.timeline,
      clientResponsibilities: clientResponsibilities ?? this.clientResponsibilities,
      unresolvedItems: unresolvedItems ?? this.unresolvedItems,
    );
  }

  factory ProjectBriefModel.fromJson(Map<String, dynamic> json) {
    List<String> parseList(String key) =>
        (json[key] as List<dynamic>? ?? []).map((e) => e.toString()).toList();

    return ProjectBriefModel(
      overview: json['overview'] as String? ?? '',
      confirmedScope: parseList('confirmed_scope'),
      deliverables: parseList('deliverables'),
      timeline: json['timeline'] as String? ?? 'To be confirmed',
      clientResponsibilities: parseList('client_responsibilities'),
      unresolvedItems: parseList('unresolved_items'),
    );
  }

  String toMarkdown() {
    final buffer = StringBuffer();
    buffer.writeln('# Project Brief');
    buffer.writeln();
    buffer.writeln('## Overview');
    buffer.writeln(overview);
    buffer.writeln();
    buffer.writeln('## Confirmed Scope');
    if (confirmedScope.isEmpty) {
      buffer.writeln('- To be confirmed');
    } else {
      for (final item in confirmedScope) {
        buffer.writeln('- $item');
      }
    }
    buffer.writeln();
    buffer.writeln('## Deliverables');
    if (deliverables.isEmpty) {
      buffer.writeln('- To be confirmed');
    } else {
      for (final item in deliverables) {
        buffer.writeln('- $item');
      }
    }
    buffer.writeln();
    buffer.writeln('## Timeline');
    buffer.writeln(timeline);
    buffer.writeln();
    buffer.writeln('## Client Responsibilities');
    if (clientResponsibilities.isEmpty) {
      buffer.writeln('- To be confirmed');
    } else {
      for (final item in clientResponsibilities) {
        buffer.writeln('- $item');
      }
    }
    buffer.writeln();
    buffer.writeln('## Unresolved Decisions');
    if (unresolvedItems.isEmpty) {
      buffer.writeln('- None');
    } else {
      for (final item in unresolvedItems) {
        buffer.writeln('- $item');
      }
    }
    return buffer.toString().trim();
  }
}
