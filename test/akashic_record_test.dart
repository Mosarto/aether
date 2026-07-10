import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aether/data/models/akashic_record.dart';

void main() {
  group('AkashicRecord', () {
    test('fromMap creates a valid instance and sets fallback values', () {
      final now = DateTime.now();
      final map = {
        'title': 'Test Title',
        'snippet': 'My snippet',
        'tags': ['paz', 'clareza'],
        'date': Timestamp.fromDate(now),
      };

      final record = AkashicRecord.fromMap('record123', map);

      expect(record.id, 'record123');
      expect(record.title, 'Test Title');
      expect(record.snippet, 'My snippet');
      expect(record.tags.length, 2);
      expect(record.date, now);
    });

    test('toMap uses server timestamps unconditionally for date', () {
      final record = AkashicRecord(
        id: 'record123',
        title: 'Title',
        snippet: 'A snippet',
        tags: ['catarse'],
        date: DateTime.now(),
      );

      final map = record.toMap();

      expect(map['title'], 'Title');
      expect(map['snippet'], 'A snippet');
      expect(map['tags'], ['catarse']);
      expect(map['date'], isA<FieldValue>());
    });

    test('fromMap handles missing data safely', () {
      final record = AkashicRecord.fromMap('empty_record', <String, dynamic>{});

      expect(record.title, '');
      expect(record.snippet, '');
      expect(record.tags, isEmpty);
      // Date should fallback to DateTime.now() ideally or remain null if the model accepts it,
      // here the model falls back to DateTime.now() smoothly.
      expect(record.date.day, DateTime.now().day);
    });
  });
}
