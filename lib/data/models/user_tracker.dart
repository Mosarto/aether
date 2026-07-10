import 'package:cloud_firestore/cloud_firestore.dart';

class UserTracker {
  final String id;
  final int currentStreak;
  final int longestStreak;
  final List<DateTime> checkInDates;

  const UserTracker({
    required this.id,
    required this.currentStreak,
    required this.longestStreak,
    required this.checkInDates,
  });

  factory UserTracker.fromMap(String id, Map<String, dynamic> data) {
    final List<dynamic> rawDates = data['checkInDates'] ?? [];
    final List<DateTime> dates = rawDates
        .map((e) => (e as Timestamp).toDate())
        .toList();

    return UserTracker(
      id: id,
      currentStreak: data['currentStreak'] ?? 0,
      longestStreak: data['longestStreak'] ?? 0,
      checkInDates: dates,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'checkInDates': checkInDates.map((e) => Timestamp.fromDate(e)).toList(),
    };
  }
}
