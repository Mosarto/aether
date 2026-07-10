import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:aether/data/models/api_models.dart';
import 'package:aether/data/providers/chat_provider.dart';
import 'package:aether/data/repositories/api_chat_repository.dart';
import 'package:aether/data/repositories/chat_repository.dart';
import 'package:aether/data/models/chat_session.dart';
import 'package:aether/data/models/chat_message.dart';

class StubChatRepository implements ChatRepository {
  List<ChatMessage> capturedMessages = [];

  @override
  Future<void> addMessage(
    String uid,
    String sessionId,
    ChatMessage message,
  ) async {
    capturedMessages.add(message);
  }

  @override
  Future<ChatSession> createSession(String uid, {String? title}) async {
    return ChatSession(
      id: 'session_id',
      title: title,
      startedAt: DateTime.now(),
      lastMessageAt: DateTime.now(),
    );
  }

  @override
  Future<void> ensureSession(
    String uid,
    String sessionId, {
    String? title,
  }) async {}

  @override
  Stream<List<ChatMessage>> streamMessages(String uid, String sessionId) =>
      const Stream.empty();
  @override
  Stream<List<ChatSession>> streamSessions(String uid) => const Stream.empty();
}

class StubApiChatRepository implements ApiChatRepository {
  String? sessionTitle;
  String responseText;

  StubApiChatRepository({
    this.sessionTitle,
    this.responseText = 'Resposta real simulada',
  });

  @override
  Future<ApiChatResponse> sendMessage({
    required String uid,
    required String content,
    String? sessionId,
    String? reflectionId,
  }) async {
    return ApiChatResponse(
      response: responseText,
      sessionId: sessionId ?? 'session_id',
      sessionTitle: sessionTitle,
      model: 'test-model',
      contextSources: 0,
      followUp: const [],
    );
  }
}

class SlowStubApiChatRepository implements ApiChatRepository {
  final completer = Completer<void>();

  @override
  Future<ApiChatResponse> sendMessage({
    required String uid,
    required String content,
    String? sessionId,
    String? reflectionId,
  }) async {
    await completer.future;
    return ApiChatResponse(
      response: 'Delayed response',
      sessionId: sessionId ?? 'session_id',
      sessionTitle: null,
      model: 'test-model',
      contextSources: 0,
      followUp: const [],
    );
  }
}

void main() {
  group('ChatProvider', () {
    test('Initialization allows injecting dependencies', () {
      final mockChatRepo = StubChatRepository();

      final provider = ChatProvider(
        'user123',
        apiChatRepository: StubApiChatRepository(),
        chatRepository: mockChatRepo,
      );

      expect(provider.messages, isEmpty);
      expect(provider.isThinking, isFalse);
    });

    test(
      'sendMessage triggers repository save and thinking state locally',
      () async {
        final mockChatRepo = StubChatRepository();
        final provider = ChatProvider(
          'user123',
          apiChatRepository: StubApiChatRepository(),
          chatRepository: mockChatRepo,
        );

        // Setup session intentionally
        provider.loadSession('session123');

        // Fire and forget
        provider.sendMessage('Qual é o sentido do universo?');

        await Future.delayed(const Duration(milliseconds: 50));

        // Check that a message was captured
        expect(mockChatRepo.capturedMessages.isNotEmpty, isTrue);
        expect(
          mockChatRepo.capturedMessages.first.content,
          'Qual é o sentido do universo?',
        );
      },
    );

    test('sendMessage shows optimistic user message before API response', () async {
      final slowApi = SlowStubApiChatRepository();
      final mockChatRepo = StubChatRepository();
      final provider = ChatProvider(
        'user123',
        apiChatRepository: slowApi,
        chatRepository: mockChatRepo,
      );

      // Start send but don't await — API is blocked
      final future = provider.sendMessage('hello');

      // Yield to let the async chain run up to the first blocking await
      await Future.microtask(() {});
      await Future.microtask(() {});

      // At this point addMessage has run (fast stub), _pendingUserMessage is null,
      // but the API is still blocked. The user message was persisted to the repo.
      expect(mockChatRepo.capturedMessages.isNotEmpty, isTrue);
      expect(mockChatRepo.capturedMessages.first.content, 'hello');

      // Unblock the API and finish
      slowApi.completer.complete();
      await future;
    });
  });
}
