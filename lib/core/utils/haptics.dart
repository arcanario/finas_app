import 'package:flutter/services.dart';

class Haptics {
  static Future<void> light() async {
    HapticFeedback.lightImpact();
  }

  static Future<void> medium() async {
    HapticFeedback.mediumImpact();
  }
}
