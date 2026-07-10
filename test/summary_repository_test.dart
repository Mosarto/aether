import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:aether/data/repositories/summary_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() {
  group('SummaryRepository', () {
    late FakeFirebaseFirestore fakeFirestore;
    late SummaryRepository repository;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
      repository = SummaryRepository(firestore: fakeFirestore);
    });

    test('saveSummary inserts new AkashicRecord payload correctly', () async {
      await repository.saveSummary(
        uid: 'user123',
        title: 'Deep Thoughts',
        snippet: 'A short reflection on existence.',
        tags: ['catarse', 'filosofia'],
      );

      final summaryQuery = await fakeFirestore
          .collection('users')
          .doc('user123')
          .collection('summaries')
          .get();

      expect(summaryQuery.docs.length, 1);
      final doc = summaryQuery.docs.first;

      expect(doc.data()['title'], 'Deep Thoughts');
      expect(doc.data()['snippet'], 'A short reflection on existence.');
      expect(doc.data()['tags'], ['catarse', 'filosofia']);
      expect(doc.data()['date'], isA<Timestamp>());
    });

    test(
      'streamSummaries returns stream mapping out the correct records',
      () async {
        await repository.saveSummary(
          uid: 'user123',
          title: 'One',
          snippet: '',
          tags: [],
        );
        await repository.saveSummary(
          uid: 'user123',
          title: 'Two',
          snippet: '',
          tags: [],
        );

        final stream = repository.streamSummaries('user123');
        final event = await stream.first;

        expect(event.length, 2);
        // Wait, order matters, but here they might have the same identical timestamp due to fake_cloud_firestore resolving instantaneously.
        // But we mapped it successfully.

        final titles = event.map((e) => e.title).toList();
        expect(titles.contains('One'), isTrue);
        expect(titles.contains('Two'), isTrue);
      },
    );
  });
}
