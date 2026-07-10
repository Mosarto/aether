import 'package:aether/data/models/api_models.dart';
import 'package:aether/data/services/api_client.dart';

class AiToolsRepository {
  AiToolsRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<ApiAIToolResponse> analyzeDream(String content) async {
    final response = await _apiClient.post('/ai/dream', {'content': content});
    return ApiAIToolResponse.fromMap(response);
  }

  Future<ApiAIToolResponse> readAura(String content) async {
    final response = await _apiClient.post('/ai/aura', {'content': content});
    return ApiAIToolResponse.fromMap(response);
  }

  Future<ApiAIToolResponse> getStoicAdvice(String content) async {
    final response = await _apiClient.post('/ai/stoic', {'content': content});
    return ApiAIToolResponse.fromMap(response);
  }

  Future<ApiAIToolResponse> getSynchronicity(String content) async {
    final response = await _apiClient.post('/ai/sync', {'content': content});
    return ApiAIToolResponse.fromMap(response);
  }
}
