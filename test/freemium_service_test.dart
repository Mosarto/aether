import 'package:flutter_test/flutter_test.dart';
import 'package:aether/data/providers/freemium_service.dart';

void main() {
  group('FreemiumService', () {
    late FreemiumService service;

    setUp(() {
      service = FreemiumService();
      service.reset();
    });

    test('initializes with default max free messages', () async {
      await service.init();

      expect(service.remainingMessages, FreemiumService.maxFreeMessages);
      expect(service.isInitialized, isTrue);
      expect(service.hasSynced, isFalse);
    });

    test('syncFromServer updates remaining and marks synced', () async {
      await service.init();

      bool notified = false;
      service.addListener(() {
        notified = true;
      });

      service.syncFromServer(3);

      expect(service.remainingMessages, 3);
      expect(service.hasSynced, isTrue);
      expect(notified, isTrue);
    });

    test('syncFromServer clamps to valid range', () async {
      await service.init();

      service.syncFromServer(-1);
      expect(service.remainingMessages, 0);

      service.syncFromServer(99);
      expect(service.remainingMessages, FreemiumService.maxFreeMessages);
    });

    test('markDepleted sets remaining to zero', () async {
      await service.init();

      service.markDepleted();

      expect(service.remainingMessages, 0);
      expect(service.canSendMessage, isFalse);
    });

    test('reset restores defaults', () async {
      await service.init();
      service.syncFromServer(0);

      expect(service.canSendMessage, isFalse);

      service.reset();

      expect(service.remainingMessages, FreemiumService.maxFreeMessages);
      expect(service.isInitialized, isFalse);
      expect(service.hasSynced, isFalse);
    });
  });
}
