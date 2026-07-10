import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aether/data/models/akashic_record.dart';

class SummaryRepository {
  final FirebaseFirestore _firestore;

  SummaryRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference _summaries(String uid) {
    return _firestore.collection('users').doc(uid).collection('summaries');
  }

  Future<void> saveSummary({
    required String uid,
    required String title,
    required String snippet,
    required List<String> tags,
  }) async {
    final ref = _summaries(uid).doc();
    final record = AkashicRecord(
      id: ref.id,
      title: title,
      snippet: snippet,
      tags: tags,
      date: DateTime.now(),
    );
    await ref.set(record.toMap());
  }

  Stream<List<AkashicRecord>> streamSummaries(String uid, {int limit = 20}) {
    return _summaries(uid)
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return AkashicRecord.fromMap(
              doc.id,
              doc.data() as Map<String, dynamic>,
            );
          }).toList();
        });
  }
}
