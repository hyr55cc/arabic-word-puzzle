import 'package:flutter/services.dart';

/// خدمة الاهتزاز (ردود لمسية).
///
/// ملاحظة: كانت تستخدم selectionClick وهو خفيف جدًا لدرجة أن كثيرًا من
/// الأجهزة لا تُظهره أصلًا. استُبدل بمستويات أقوى وواضحة.
class HapticsService {
  bool enabled = true;

  /// عند لمس حرف.
  void lightTap() {
    if (!enabled) return;
    HapticFeedback.lightImpact();
  }

  /// عند إيجاد كلمة صحيحة.
  void success() {
    if (!enabled) return;
    HapticFeedback.mediumImpact();
  }

  /// عند كلمة خاطئة — اهتزازة واضحة.
  void failure() {
    if (!enabled) return;
    HapticFeedback.vibrate();
  }

  /// عند الفوز — نبضتان متتاليتان.
  void victory() {
    if (!enabled) return;
    HapticFeedback.heavyImpact();
    Future<void>.delayed(
      const Duration(milliseconds: 160),
      HapticFeedback.heavyImpact,
    );
  }
}
