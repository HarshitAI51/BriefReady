import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../data/analysis_api.dart';
import '../data/analysis_repository.dart';
import '../models/analysis_model.dart';

final dioClientProvider = Provider<DioClient>((ref) => DioClient());

final analysisApiProvider = Provider<AnalysisApi>(
  (ref) => AnalysisApi(ref.watch(dioClientProvider)),
);

final analysisRepositoryProvider = Provider<AnalysisRepository>(
  (ref) => AnalysisRepository(ref.watch(analysisApiProvider)),
);

class AnalysisNotifier extends StateNotifier<AsyncValue<AnalysisModel?>> {
  AnalysisNotifier(this._repository) : super(const AsyncValue.data(null));

  final AnalysisRepository _repository;

  Future<bool> analyze({
    required String text,
    String? projectType,
  }) async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.analyzeMessage(
        text: text,
        projectType: projectType,
      );
      state = AsyncValue.data(result);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  void clear() {
    state = const AsyncValue.data(null);
  }
}

final analysisProvider =
    StateNotifierProvider<AnalysisNotifier, AsyncValue<AnalysisModel?>>(
  (ref) => AnalysisNotifier(ref.watch(analysisRepositoryProvider)),
);
