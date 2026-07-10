import 'package:flutter/foundation.dart';

import 'package:aether/data/models/api_models.dart';
import 'package:aether/data/repositories/ai_tools_repository.dart';
import 'package:aether/data/services/api_client.dart';

class AiToolsProvider extends ChangeNotifier {
  AiToolsProvider({AiToolsRepository? repository})
    : _repository = repository ?? AiToolsRepository();

  final AiToolsRepository _repository;

  bool isLoadingDream = false;
  bool isLoadingAura = false;
  bool isLoadingStoic = false;
  bool isLoadingSynchronicity = false;

  ApiAIToolResponse? dreamResult;
  ApiAIToolResponse? auraResult;
  ApiAIToolResponse? stoicResult;
  ApiAIToolResponse? synchronicityResult;

  String? error;
  bool quotaExceeded = false;

  Future<void> analyzeDream(String content) async {
    await _runTool(
      loadingSetter: (value) {
        isLoadingDream = value;
      },
      onSuccess: (result) {
        dreamResult = result;
      },
      action: () => _repository.analyzeDream(content),
    );
  }

  Future<void> readAura(String content) async {
    await _runTool(
      loadingSetter: (value) {
        isLoadingAura = value;
      },
      onSuccess: (result) {
        auraResult = result;
      },
      action: () => _repository.readAura(content),
    );
  }

  Future<void> getStoicAdvice(String content) async {
    await _runTool(
      loadingSetter: (value) {
        isLoadingStoic = value;
      },
      onSuccess: (result) {
        stoicResult = result;
      },
      action: () => _repository.getStoicAdvice(content),
    );
  }

  Future<void> getSynchronicity(String content) async {
    await _runTool(
      loadingSetter: (value) {
        isLoadingSynchronicity = value;
      },
      onSuccess: (result) {
        synchronicityResult = result;
      },
      action: () => _repository.getSynchronicity(content),
    );
  }

  Future<void> _runTool({
    required void Function(bool value) loadingSetter,
    required void Function(ApiAIToolResponse result) onSuccess,
    required Future<ApiAIToolResponse> Function() action,
  }) async {
    loadingSetter(true);
    error = null;
    quotaExceeded = false;
    notifyListeners();

    try {
      final result = await action();
      onSuccess(result);
      notifyListeners();
    } on QuotaExceededException {
      quotaExceeded = true;
      error = null;
      notifyListeners();
    } on ApiException catch (e) {
      error = e.message;
      quotaExceeded = false;
      notifyListeners();
    } on Exception {
      error = 'unexpected_error';
      quotaExceeded = false;
      notifyListeners();
    } finally {
      loadingSetter(false);
      notifyListeners();
    }
  }
}
