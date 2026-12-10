import 'package:flutter_riverpod/flutter_riverpod.dart';

class WorkspaceState {
  const WorkspaceState({
    this.text = '',
    this.projectType,
  });

  final String text;
  final String? projectType;

  WorkspaceState copyWith({
    String? text,
    String? Function()? projectType,
  }) {
    return WorkspaceState(
      text: text ?? this.text,
      projectType: projectType != null ? projectType() : this.projectType,
    );
  }
}

class WorkspaceNotifier extends StateNotifier<WorkspaceState> {
  WorkspaceNotifier() : super(const WorkspaceState());

  void setText(String text) => state = state.copyWith(text: text);

  void setProjectType(String? projectType) =>
      state = state.copyWith(projectType: () => projectType);

  void loadExample() {
    state = const WorkspaceState(
      text:
          'I need a modern e-commerce website for my clothing brand. It should have product pages and payment functionality. Finish it ASAP.',
      projectType: 'website',
    );
  }

  void clear() => state = const WorkspaceState();
}

final workspaceProvider =
    StateNotifierProvider<WorkspaceNotifier, WorkspaceState>(
  (ref) => WorkspaceNotifier(),
);
