import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aether/data/models/user_tracker.dart';

class TrackerRepository {
  final FirebaseFirestore _firestore;

  TrackerRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference _trackerRef(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('tracker')
        .doc('stats');
  }

  Future<UserTracker> getTracker(String uid) async {
    final doc = await _trackerRef(uid).get();
    if (!doc.exists || doc.data() == null) {
      return UserTracker(
        id: 'stats',
        currentStreak: 0,
        longestStreak: 0,
        checkInDates: [],
      );
    }
    return UserTracker.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  bool _isConsecutiveDay(DateTime lastCheckIn, DateTime today) {
    final difference = today.difference(lastCheckIn).inDays;
    return difference == 1 || (difference == 0 && today.day != lastCheckIn.day);
  }

  Future<void> checkIn(String uid) async {
    final tracker = await getTracker(uid);
    final now = DateTime.now();

    if (tracker.checkInDates.isNotEmpty) {
      final lastCheckIn = tracker.checkInDates.last;

      if (_isSameDay(lastCheckIn, now)) return;

      int newStreak = tracker.currentStreak;
      if (_isConsecutiveDay(lastCheckIn, now)) {
        newStreak += 1;
      } else {
        newStreak = 1;
      }

      int newLongest = newStreak > tracker.longestStreak
          ? newStreak
          : tracker.longestStreak;

      final updatedDates = List<DateTime>.from(tracker.checkInDates)..add(now);

      final updatedTracker = UserTracker(
        id: tracker.id,
        currentStreak: newStreak,
        longestStreak: newLongest,
        checkInDates: updatedDates,
      );

      await _trackerRef(uid).set(updatedTracker.toMap());
    } else {
      final initialTracker = UserTracker(
        id: 'stats',
        currentStreak: 1,
        longestStreak: 1,
        checkInDates: [now],
      );
      await _trackerRef(uid).set(initialTracker.toMap());
    }
  }
}
