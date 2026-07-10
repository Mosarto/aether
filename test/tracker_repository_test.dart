import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:aether/data/repositories/tracker_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() {
  group('TrackerRepository', () {
    late FakeFirebaseFirestore fakeFirestore;
    late TrackerRepository repository;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
      repository = TrackerRepository(firestore: fakeFirestore);
    });

    test('getTracker returns empty tracker if none exists', () async {
      final tracker = await repository.getTracker('user123');

      expect(tracker.id, 'stats');
      expect(tracker.currentStreak, 0);
      expect(tracker.longestStreak, 0);
      expect(tracker.checkInDates, isEmpty);
    });

    test('checkIn creates a tracker if it does not exist', () async {
      await repository.checkIn('user123');
      final tracker = await repository.getTracker('user123');

      expect(tracker.currentStreak, 1);
      expect(tracker.longestStreak, 1);
      expect(tracker.checkInDates.length, 1);
      expect(tracker.checkInDates.first.day, DateTime.now().day);
    });

    test(
      'checkIn does not increment streak or length if already checked in today',
      () async {
        await repository.checkIn('user123');

        // Checking in again immediately
        await repository.checkIn('user123');

        final tracker = await repository.getTracker('user123');

        // Streak stays 1, only 1 Date in array instead of duplicate
        expect(tracker.currentStreak, 1);
        expect(tracker.longestStreak, 1);
        expect(tracker.checkInDates.length, 1);
      },
    );

    test(
      'checking in next day increments the consecutive streak logic',
      () async {
        // Simulate yesterday
        final yesterday = DateTime.now().subtract(const Duration(days: 1));

        await fakeFirestore
            .collection('users')
            .doc('user123')
            .collection('tracker')
            .doc('stats')
            .set({
              'currentStreak': 1,
              'longestStreak': 1,
              'checkInDates': [Timestamp.fromDate(yesterday)],
            });

        // Checking in today
        await repository.checkIn('user123');

        final tracker = await repository.getTracker('user123');
        expect(tracker.currentStreak, 2);
        expect(tracker.longestStreak, 2);
        expect(tracker.checkInDates.length, 2);
      },
    );
  });
}
