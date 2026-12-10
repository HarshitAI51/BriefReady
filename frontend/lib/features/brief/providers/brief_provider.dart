import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../analysis/providers/analysis_provider.dart';
import '../models/brief_model.dart';

class BriefNotifier extends StateNotifier<ProjectBriefModel?> {
  BriefNotifier(super.initial);

  void updateOverview(String overview) {
    if (state == null) return;
    state = state!.copyWith(overview: overview);
  }

  void updateTimeline(String timeline) {
    if (state == null) return;
    state = state!.copyWith(timeline: timeline);
  }

  void updateConfirmedScope(List<String> items) {
    if (state == null) return;
    state = state!.copyWith(confirmedScope: items);
  }

  void updateDeliverables(List<String> items) {
    if (state == null) return;
    state = state!.copyWith(deliverables: items);
  }

  void updateClientResponsibilities(List<String> items) {
    if (state == null) return;
    state = state!.copyWith(clientResponsibilities: items);
  }

  void updateUnresolvedItems(List<String> items) {
    if (state == null) return;
    state = state!.copyWith(unresolvedItems: items);
  }
}

final briefProvider =
    StateNotifierProvider<BriefNotifier, ProjectBriefModel?>(
  (ref) {
    final analysis = ref.watch(analysisProvider).valueOrNull;
    return BriefNotifier(analysis?.brief);
  },
);
