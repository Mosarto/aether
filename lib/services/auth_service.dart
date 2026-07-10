import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:aether/data/providers/freemium_service.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> _updateFcmToken(User user) async {
    try {
      final messaging = FirebaseMessaging.instance;
      NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        final token = await messaging.getToken();
        if (token != null) {
          await _firestore.collection('users').doc(user.uid).set({
            'fcmToken': token,
          }, SetOptions(merge: true));
        }
      }
    } catch (e) {
      debugPrint('Error updating FCM token: $e');
    }
  }

  Future<void> signInAnonymously() async {
    try {
      final userCredential = await _auth.signInAnonymously();
      final user = userCredential.user;

      if (user != null) {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (!doc.exists) {
          await _firestore.collection('users').doc(user.uid).set({
            'displayName': 'Visitante',
            'isAnonymous': true,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
            'subscriptionTier': 'guest',
            'hasAcceptedTerms': false,
          });
          await _firestore
              .collection('users')
              .doc(user.uid)
              .collection('settings')
              .doc('preferences')
              .set({
                'theme': 'cyber_ethereal',
                'notifications_reflection': true,
                'notifications_cosmic_tips': false,
                'privacy_anonymous_ai': true,
                'privacy_cloud_sync': false,
              });
        } else {
          await _firestore.collection('users').doc(user.uid).set({
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
        await _updateFcmToken(user);
      }
    } catch (e) {
      debugPrint('Error signing in anonymously: $e');
      rethrow;
    }

    // Sync quota after successful anonymous sign-in.
    FreemiumService().syncQuota();
  }

  Future<void> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential;
      final currentUser = _auth.currentUser;

      if (currentUser != null && currentUser.isAnonymous) {
        final credential = EmailAuthProvider.credential(
          email: email,
          password: password,
        );
        userCredential = await currentUser.linkWithCredential(credential);
        final user = userCredential.user!;
        await _firestore.collection('users').doc(user.uid).set({
          'displayName': name,
          'email': email,
          'isAnonymous': false,
          'hasAcceptedTerms': true,
          'subscriptionTier': 'free',
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        await _updateFcmToken(user);
        return;
      }

      userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'displayName': name,
          'email': email,
          'isAnonymous': false,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'subscriptionTier': 'free',
          'hasAcceptedTerms': true,
        });
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('settings')
            .doc('preferences')
            .set({
              'theme': 'cyber_ethereal',
              'notifications_reflection': true,
              'notifications_cosmic_tips': true,
              'privacy_anonymous_ai': false,
              'privacy_cloud_sync': true,
            });
        await _updateFcmToken(user);
      }
    } catch (e) {
      debugPrint('Error signing up: $e');
      rethrow;
    }

    // Sync quota after successful sign-up.
    FreemiumService().syncQuota();
  }

  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        await _updateFcmToken(user);
      }
    } catch (e) {
      debugPrint('Error signing in: $e');
      rethrow;
    }

    // Sync quota after successful email sign-in.
    FreemiumService().syncQuota();
  }

  Future<void> signOut() async {
    FreemiumService().reset();
    await _auth.signOut();
    try {
      await signInAnonymously();
    } catch (e) {
      debugPrint('Error transitioning to anonymous session after sign out: $e');
    }
  }
}
