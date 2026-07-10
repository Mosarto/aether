import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aether/data/models/chat_session.dart';

void main() {
  group('ChatSession', () {
    test('fromMap creates a valid instance', () {
      final now = DateTime.now();
      final map = {
        'title': 'Test Title',
        'startedAt': Timestamp.fromDate(now),
        'lastMessageAt': Timestamp.fromDate(now),
      };

      final session = ChatSession.fromMap('session_id', map);

      expect(session.id, 'session_id');
      expect(session.title, 'Test Title');
      expect(session.startedAt, now);
      expect(session.lastMessageAt, now);
    });

    test('toMap uses server timestamps unconditionally', () {
      final session = ChatSession(
        id: 'session_id',
        title: 'Title',
        startedAt: DateTime.now(),
        lastMessageAt: DateTime.now(),
      );

      final map = session.toMap();

      expect(map['title'], 'Title');
      expect(map['startedAt'], isA<FieldValue>());
      expect(map['lastMessageAt'], isA<FieldValue>());
    });
  });
}
