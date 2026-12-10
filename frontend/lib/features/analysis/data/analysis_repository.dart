import 'package:dio/dio.dart';
import '../../../core/network/api_exception.dart';
import '../models/analysis_model.dart';
import 'analysis_api.dart';

class AnalysisRepository {
  AnalysisRepository(this._api);

  final AnalysisApi _api;

  Future<AnalysisModel> analyzeMessage({
    required String text,
    String? projectType,
  }) async {
    try {
      final json = await _api.analyze(
        text: text,
        projectType: projectType,
      );
      return AnalysisModel.fromJson(json, originalText: text);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw const ApiException(
          'Analysis timed out. Please try again.',
        );
      }
      if (e.type == DioExceptionType.connectionError) {
        throw const ApiException(
          'Could not reach the BriefReady backend. Check that the API server is running.',
        );
      }
      final detail = e.response?.data is Map<String, dynamic>
          ? (e.response!.data as Map<String, dynamic>)['detail']?.toString()
          : null;
      throw ApiException(
        detail ?? 'Failed to analyze client request.',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ApiException('Unexpected error: $e');
    }
  }
}
