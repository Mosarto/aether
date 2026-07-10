import 'package:aether/data/models/api_models.dart';
import 'package:aether/data/services/api_client.dart';

class ApiConversationsRepository {
  ApiConversationsRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<ApiSessionInfo>> listSessions() async {
    final dynamic raw = await _apiClient.get('/conversations');
    final sessions =
        (raw as Map<String, dynamic>)['sessions'] as List<dynamic>? ?? [];
    final list = sessions.cast<Map<String, dynamic>>();

    return list.map(ApiSessionInfo.fromMap).toList();
  }

  Future<void> deleteSession(String sessionId) async {
    await _apiClient.delete('/conversations/$sessionId');
  }

  Future<ApiSessionDetail> getSession(String sessionId) async {
    final dynamic raw = await _apiClient.get('/conversations/$sessionId');
    return ApiSessionDetail.fromMap(raw as Map<String, dynamic>);
  }
}
