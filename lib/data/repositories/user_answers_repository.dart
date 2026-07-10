import 'package:aether/data/models/api_models.dart';
import 'package:aether/data/services/api_client.dart';

class UserAnswersRepository {
  UserAnswersRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<Map<String, dynamic>> submit(ApiUserAnswer answer) async {
    return _apiClient.post('/user-answers', answer.toMap());
  }
}
