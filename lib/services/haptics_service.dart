import 'package:flutter/services.dart';

/// خدمة الاهتزاز (ردود لمسية).
class HapticsService {
  bool enabled = true;

  void lightTap() {
    if (!enabled) return;
    HapticFeedback.selectionClick();
  }

  void success() {
    if (!enabled) return;
    HapticFeedback.mediumImpact();
  }

  void failure() {
    if (!enabled) return;
    HapticFeedback.heavyImpact();
  }

  void victory() {
    if (!enabled) return;
    HapticFeedback.heavyImpact();
    Future<void>.delayed(
      const Duration(milliseconds: 120),
      HapticFeedback.mediumImpact,
    );
  }
}
