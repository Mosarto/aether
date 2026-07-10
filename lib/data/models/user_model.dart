import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String displayName;
  final String? email;
  final String? photoURL;
  final String? dailyVerse;
  final String subscriptionTier;
  final bool isAnonymous;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? fcmToken;

  UserModel({
    required this.uid,
    required this.displayName,
    this.email,
    this.photoURL,
    this.dailyVerse,
    required this.subscriptionTier,
    required this.isAnonymous,
    this.createdAt,
    this.updatedAt,
    this.fcmToken,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic>? data = doc.data() as Map<String, dynamic>?;

    if (data == null) {
      return UserModel(
        uid: doc.id,
        displayName: 'Visitante',
        subscriptionTier: 'guest',
        isAnonymous: true,
      );
    }

    return UserModel(
      uid: doc.id,
      displayName: data['displayName'] ?? data['name'] ?? 'Visitante',
      email: data['email'],
      photoURL: data['photoURL'] ?? data['avatarUrl'],
      dailyVerse: data['dailyVerse'] as String?,
      subscriptionTier: data['subscriptionTier'] ?? 'guest',
      isAnonymous: data['isAnonymous'] ?? true,
      fcmToken: data['fcmToken'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
