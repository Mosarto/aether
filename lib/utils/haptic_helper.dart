import 'package:flutter/services.dart';

class HapticHelper {
  /// Um "sopro" muito sutil
  static void lightImpact() {
    HapticFeedback.lightImpact();
  }

  /// Feedback mais definido, geralmente para abrir algo importante
  static void heavyImpact() {
    HapticFeedback.heavyImpact();
  }
}
