import 'package:aether/data/models/api_models.dart';
import 'package:aether/data/services/api_client.dart';

class PromptRepository {
  PromptRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<ApiPromptGenerateResponse> generate(
    ApiPromptGenerateRequest request,
  ) async {
    final response = await _apiClient.post('/generate-prompt', request.toMap());
    return ApiPromptGenerateResponse.fromMap(response);
  }
}
