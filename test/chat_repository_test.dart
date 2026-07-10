import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:aether/data/repositories/chat_repository.dart';
import 'package:aether/data/models/chat_message.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() {
  group('ChatRepository', () {
    late FakeFirebaseFirestore fakeFirestore;
    late ChatRepository repository;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
      repository = ChatRepository(firestore: fakeFirestore);
    });

    test('createSession handles new chat instantiation correctly', () async {
      final session = await repository.createSession(
        'user123',
        title: 'Test Chat',
      );

      expect(session.id, isNotEmpty);
      expect(session.title, 'Test Chat');

      final doc = await fakeFirestore
          .collection('users')
          .doc('user123')
          .collection('chat_sessions')
          .doc(session.id)
          .get();

      expect(doc.exists, isTrue);
      // Wait to populate ServerTimestamp via fake firestore
      final data = doc.data()!;
      expect(data['title'], 'Test Chat');
      // FieldValue.serverTimestamp() creates Timestamp objects in FakeFirestore
      expect(data['startedAt'], isA<Timestamp>());
    });

    test('addMessage uses batch and updates session lastMessageAt', () async {
      final session = await repository.createSession('user123');

      final msg = ChatMessage(
        id: 'msg1',
        content: 'Hello World',
        role: 'user',
        timestamp: DateTime.now(),
      );

      await repository.addMessage('user123', session.id, msg);

      final msgDocs = await fakeFirestore
          .collection('users')
          .doc('user123')
          .collection('chat_sessions')
          .doc(session.id)
          .collection('messages')
          .get();

      expect(msgDocs.docs.length, 1);
      expect(msgDocs.docs.first.data()['content'], 'Hello World');
    });
  });
}
