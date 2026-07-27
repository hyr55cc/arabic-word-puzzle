import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// تهيئة Firebase بشكل اختياري.
///
/// اللعبة تعمل دون اتصال بالكامل. عند إضافة ملفات الإعداد
/// (google-services.json و GoogleService-Info.plist) تُفعَّل المزامنة
/// السحابية تلقائيًا دون أي تغيير في الشيفرة.
abstract final class FirebaseBootstrap {
  static bool _available = false;

  /// هل Firebase مهيأ ومتاح؟
  static bool get isAvailable => _available;

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      _available = true;
    } catch (e) {
      // لا توجد ملفات إعداد — نتابع بوضع عدم الاتصال.
      _available = false;
      debugPrint('Firebase غير مهيأ، اللعبة تعمل دون اتصال: $e');
    }
  }
}
