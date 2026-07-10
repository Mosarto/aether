import 'package:aether/data/services/api_client.dart';

class HealthRepository {
  HealthRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<Map<String, dynamic>> check() async {
    final dynamic raw = await _apiClient.get('/health');
    return raw as Map<String, dynamic>;
  }
}
