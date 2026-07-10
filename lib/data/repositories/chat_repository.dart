import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aether/data/models/chat_session.dart';
import 'package:aether/data/models/chat_message.dart';

class ChatRepository {
  final FirebaseFirestore _firestore;

  ChatRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference _userChats(String uid) {
    return _firestore.collection('users').doc(uid).collection('chat_sessions');
  }

  Future<ChatSession> createSession(String uid, {String? title}) async {
    final ref = _userChats(uid).doc();
    final session = ChatSession(
      id: ref.id,
      startedAt: DateTime.now(),
      lastMessageAt: DateTime.now(),
      title: title,
    );
    await ref.set(session.toMap());
    return session;
  }

  Future<void> ensureSession(
    String uid,
    String sessionId, {
    String? title,
  }) async {
    final sessionRef = _userChats(uid).doc(sessionId);
    final snapshot = await sessionRef.get();

    if (!snapshot.exists) {
      final session = ChatSession(
        id: sessionId,
        startedAt: DateTime.now(),
        lastMessageAt: DateTime.now(),
        title: title,
      );
      await sessionRef.set(session.toMap());
      return;
    }

    if (title != null) {
      await sessionRef.set({'title': title}, SetOptions(merge: true));
    }
  }

  Future<void> addMessage(
    String uid,
    String sessionId,
    ChatMessage message,
  ) async {
    final sessionRef = _userChats(uid).doc(sessionId);
    final messageRef = sessionRef.collection('messages').doc();

    final batch = _firestore.batch();

    batch.set(messageRef, message.toMap());

    batch.update(sessionRef, {'lastMessageAt': FieldValue.serverTimestamp()});

    await batch.commit();
  }

  Stream<List<ChatSession>> streamSessions(String uid) {
    return _userChats(
      uid,
    ).orderBy('lastMessageAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ChatSession.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  Stream<List<ChatMessage>> streamMessages(String uid, String sessionId) {
    return _userChats(uid)
        .doc(sessionId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return ChatMessage.fromMap(doc.id, doc.data());
          }).toList();
        });
  }
}
