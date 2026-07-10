import 'package:aether/data/models/api_models.dart';
import 'package:aether/data/services/api_client.dart';

class ReflectionsRepository {
  ReflectionsRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<Map<String, dynamic>> checkExists(String reflectionId) async {
    final dynamic raw = await _apiClient.get(
      '/reflections/$reflectionId/exists',
    );
    return raw as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> create(ApiReflectionCreate reflection) async {
    return _apiClient.post('/reflections', reflection.toMap());
  }
}
