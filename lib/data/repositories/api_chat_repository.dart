import 'package:aether/data/models/api_models.dart';
import 'package:aether/data/models/chat_message.dart';
import 'package:aether/data/repositories/chat_repository.dart';
import 'package:aether/data/services/api_client.dart';

class ApiChatRepository {
  final ApiClient _apiClient;
  final ChatRepository _chatRepository;

  ApiChatRepository({ApiClient? apiClient, String? baseUrl})
    : _apiClient =
          apiClient ??
          (baseUrl != null ? ApiClient(baseUrl: baseUrl) : ApiClient()),
      _chatRepository = ChatRepository();

  Future<ApiChatResponse> sendMessage({
    required String uid,
    required String content,
    String? sessionId,
    String? reflectionId,
  }) async {
    final responseMap = await _apiClient.post('/chat', {
      'message': content,
      'sessionId': sessionId,
      'reflectionId': reflectionId,
    }, timeout: const Duration(seconds: 60));

    final apiResponse = ApiChatResponse.fromMap(responseMap);
    await _chatRepository.ensureSession(
      uid,
      apiResponse.sessionId,
      title: apiResponse.sessionTitle,
    );

    final aiMessage = ChatMessage(
      id: '',
      role: 'ai',
      content: apiResponse.response,
      timestamp: DateTime.now(),
    );

    await _chatRepository.addMessage(uid, apiResponse.sessionId, aiMessage);

    return apiResponse;
  }
}
