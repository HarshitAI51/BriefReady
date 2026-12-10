import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';

class AnalysisApi {
  AnalysisApi(this._client);

  final DioClient _client;

  Future<Map<String, dynamic>> analyze({
    required String text,
    String? projectType,
  }) async {
    final Response<Map<String, dynamic>> response =
        await _client.dio.post<Map<String, dynamic>>(
      '/api/v1/analyze',
      data: {
        'text': text,
        'project_type': projectType,
      },
    );
    return response.data ?? <String, dynamic>{};
  }
}
