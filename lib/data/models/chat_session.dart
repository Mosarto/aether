import 'package:cloud_firestore/cloud_firestore.dart';

class ChatSession {
  final String id;
  final DateTime startedAt;
  final DateTime lastMessageAt;
  final String? title;

  const ChatSession({
    required this.id,
    required this.startedAt,
    required this.lastMessageAt,
    this.title,
  });

  factory ChatSession.fromMap(String id, Map<String, dynamic> data) {
    return ChatSession(
      id: id,
      startedAt: (data['startedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastMessageAt:
          (data['lastMessageAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      title: data['title'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'startedAt': FieldValue.serverTimestamp(),
      'lastMessageAt': FieldValue.serverTimestamp(),
      if (title != null) 'title': title,
    };
  }
}
