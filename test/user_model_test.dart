import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:aether/data/models/user_model.dart';

void main() {
  group('UserModel parsing fallback tests', () {
    test(
      'fromFirestore creates default guest when data is entirely missing',
      () async {
        final firestore = FakeFirebaseFirestore();

        // We set an empty document (which means no data)
        await firestore.collection('users').doc('user123').set({});
        // Then we manually remove the data to simulate missing document vs empty document
        await firestore.collection('users').doc('user123').delete();

        // Instead of an empty document, let's just create a DocumentSnapshot from an empty document
        final doc = await firestore
            .collection('missing')
            .doc('missing123')
            .get();

        final user = UserModel.fromFirestore(doc);

        expect(user.uid, 'missing123');
        expect(user.displayName, 'Visitante');
        expect(user.subscriptionTier, 'guest');
        expect(user.isAnonymous, true);
      },
    );

    test(
      'fromFirestore handles partial missing fields gracefully without crashing',
      () async {
        final firestore = FakeFirebaseFirestore();
        final partialData = {
          'displayName': 'Lumina',
          // missing almost all other fields intentionally
        };
        await firestore.collection('users').doc('user456').set(partialData);

        final doc = await firestore.collection('users').doc('user456').get();
        final user = UserModel.fromFirestore(doc);

        expect(user.displayName, 'Lumina');
        expect(user.email, isNull);
        expect(user.subscriptionTier, 'guest'); // Fallback
        expect(user.isAnonymous, true); // Fallback
      },
    );

    test(
      'fromFirestore prioritizes displayName over backwards-compatible name field',
      () async {
        final firestore = FakeFirebaseFirestore();
        final partialData = {
          'displayName': 'Lumina',
          'name': 'Old Name', // Should ignore Old Name since displayName exists
        };
        await firestore.collection('users').doc('user789').set(partialData);

        final doc = await firestore.collection('users').doc('user789').get();
        final user = UserModel.fromFirestore(doc);

        expect(user.displayName, 'Lumina');
      },
    );
  });
}
