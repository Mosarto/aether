import 'package:flutter/foundation.dart';
import 'package:aether/data/services/api_client.dart';

/// Server-synced freemium quota cache (in-memory only).
///
/// The server (Firestore transaction) is the sole source of truth.
/// This service holds the last known `remaining` value from the API
/// purely for UI display. No local persistence — cannot be tampered with.
/// On fresh app start, assumes max until the first API response corrects it.
class FreemiumService extends ChangeNotifier {
  static final FreemiumService _instance = FreemiumService._internal();
  factory FreemiumService() => _instance;
  FreemiumService._internal();

  static const int maxFreeMessages = 5;

  int _remaining = maxFreeMessages;
  bool _isInitialized = false;
  bool _hasSynced = false;

  int get remainingMessages => _remaining;
  bool get canSendMessage => _remaining > 0;
  bool get isInitialized => _isInitialized;

  /// Whether the server has provided quota data at least once this session.
  bool get hasSynced => _hasSynced;

  /// Initialize the service. Starts optimistic (max) until server syncs.
  Future<void> init() async {
    if (_isInitialized) return;
    _remaining = maxFreeMessages;
    _isInitialized = true;
    notifyListeners();
  }

  /// Fetch quota from server and sync locally. Fire-and-forget safe.
  Future<void> syncQuota() async {
    try {
      final data = await ApiClient().get('/user/quota');
      if (data is Map<String, dynamic> && data.containsKey('remaining')) {
        syncFromServer(data['remaining'] as int);
      }
    } catch (e) {
      debugPrint('[FreemiumService] syncQuota failed: $e');
      // Fail silently — optimistic value stays until first chat response.
    }
  }

  /// Sync from server response. This is the authoritative update.
  void syncFromServer(int remaining) {
    _remaining = remaining.clamp(0, maxFreeMessages);
    _hasSynced = true;
    notifyListeners();
  }

  /// Mark quota as depleted (e.g., on 429 from server).
  void markDepleted() {
    syncFromServer(0);
  }

  /// Reset on logout.
  void reset() {
    _remaining = maxFreeMessages;
    _isInitialized = false;
    _hasSynced = false;
    notifyListeners();
  }
}
