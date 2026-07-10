import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:aether/data/models/api_models.dart';
import 'package:aether/data/models/chat_message.dart';
import 'package:aether/data/providers/freemium_service.dart';
import 'package:aether/data/repositories/api_chat_repository.dart';
import 'package:aether/data/repositories/chat_repository.dart';
import 'package:aether/data/services/api_client.dart';

class ChatProvider extends ChangeNotifier {
  final ApiChatRepository _apiChatRepository;
  final ChatRepository _chatRepository;
  final String _uid;

  String? _currentSessionId;
  List<ChatMessage> _messages = [];
  bool _isThinking = false;
  bool _quotaExceeded = false;
  String? _error;
  StreamSubscription? _messagesSubscription;
  ChatMessage? _pendingUserMessage;

  ChatProvider(
    this._uid, {
    String? sessionId,
    ApiChatRepository? apiChatRepository,
    ChatRepository? chatRepository,
  }) : _apiChatRepository = apiChatRepository ?? ApiChatRepository(),
       _chatRepository = chatRepository ?? ChatRepository() {
    if (sessionId != null) {
      loadSession(sessionId);
    }
  }

  String? get currentSessionId => _currentSessionId;
  List<ChatMessage> get messages => _pendingUserMessage != null
      ? [..._messages, _pendingUserMessage!]
      : _messages;
  bool get isThinking => _isThinking;
  bool get quotaExceeded => _quotaExceeded;
  String? get error => _error;

  void loadSession(String sessionId) {
    _currentSessionId = sessionId;
    _messagesSubscription?.cancel();
    _messagesSubscription = _chatRepository
        .streamMessages(_uid, sessionId)
        .listen((newMessages) {
          _messages = newMessages;
          notifyListeners();
        });
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final freemium = FreemiumService();
    if (freemium.isInitialized && !freemium.canSendMessage) {
      _quotaExceeded = true;
      notifyListeners();
      return;
    }

    _isThinking = true;
    _error = null;
    _quotaExceeded = false;
    notifyListeners();

    try {
      final existingSessionId = _currentSessionId;
      final userMsg = ChatMessage(
        id: '',
        role: 'user',
        content: text,
        timestamp: DateTime.now(),
      );

      _pendingUserMessage = userMsg;
      notifyListeners();

      String sessionId = existingSessionId ?? '';

      if (existingSessionId == null) {
        final session = await _chatRepository.createSession(_uid);
        sessionId = session.id;
        _currentSessionId = sessionId;
      } else {
        sessionId = existingSessionId;
      }

      await _chatRepository.addMessage(_uid, sessionId, userMsg);
      _pendingUserMessage = null;

      if (existingSessionId == null) {
        loadSession(sessionId);
      }

      debugPrint('[ChatProvider] Sending message to API (session: $sessionId)');
      final ApiChatResponse apiResponse = await _apiChatRepository.sendMessage(
        uid: _uid,
        content: text,
        sessionId: sessionId,
      );
      debugPrint(
        '[ChatProvider] API response received (session: ${apiResponse.sessionId})',
      );

      _currentSessionId = apiResponse.sessionId;

      if (apiResponse.sessionId != sessionId) {
        await _chatRepository.ensureSession(_uid, apiResponse.sessionId);
        loadSession(apiResponse.sessionId);
      }

      // Sync quota from server (authoritative)
      if (apiResponse.remaining != null) {
        FreemiumService().syncFromServer(apiResponse.remaining!);
      }

      _error = null;
      _quotaExceeded = false;

      notifyListeners();
    } on QuotaExceededException {
      debugPrint('[ChatProvider] Quota exceeded');
      _pendingUserMessage = null;
      _error = null;
      _quotaExceeded = true;
      FreemiumService().markDepleted();
      notifyListeners();
    } on TimeoutApiException {
      debugPrint('[ChatProvider] Request timed out');
      _pendingUserMessage = null;
      _error = 'timeout';
      _quotaExceeded = false;
      notifyListeners();
    } on ApiException catch (e) {
      debugPrint('[ChatProvider] API error: ${e.statusCode} — ${e.message}');
      _pendingUserMessage = null;
      _error = e.message;
      _quotaExceeded = false;
      notifyListeners();
    } on Exception catch (e) {
      debugPrint('[ChatProvider] Unexpected error: $e');
      _pendingUserMessage = null;
      _error = 'unexpected_error';
      _quotaExceeded = false;
      notifyListeners();
    } finally {
      _isThinking = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _messagesSubscription?.cancel();
    super.dispose();
  }
}
