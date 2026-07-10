import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aether/data/models/user_tracker.dart';

void main() {
  group('UserTracker', () {
    test('fromMap handles populated data correctly', () {
      final now = DateTime.now();
      final map = {
        'currentStreak': 5,
        'longestStreak': 10,
        'checkInDates': [Timestamp.fromDate(now)],
      };

      final tracker = UserTracker.fromMap('tracker_id', map);

      expect(tracker.id, 'tracker_id');
      expect(tracker.currentStreak, 5);
      expect(tracker.longestStreak, 10);
      expect(tracker.checkInDates.length, 1);
      expect(tracker.checkInDates.first, now);
    });

    test('fromMap handles missing null data without crashing', () {
      final map = <String, dynamic>{};
      final tracker = UserTracker.fromMap('empty_tracker', map);

      expect(tracker.currentStreak, 0);
      expect(tracker.checkInDates, isEmpty);
    });
  });
}
