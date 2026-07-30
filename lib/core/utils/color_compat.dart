import 'package:flutter/material.dart';

/// طبقة توافق للألوان بين إصدارات Flutter.
///
/// الإصدارات الحديثة من Flutter توفّر `Color.withValues(alpha: ...)` مباشرةً،
/// وفي هذه الحالة يتجاهل Dart هذا الامتداد تلقائيًا ويستخدم الدالة الأصلية.
///
/// أما الإصدارات الأقدم فلا تملك تلك الدالة، فيتكفّل هذا الامتداد بتوفيرها
/// بالسلوك نفسه. بهذا يعمل المشروع على الإصدارين دون أي تغيير في بقية الشيفرة.
extension ColorCompat on Color {
  /// يعيد اللون نفسه بقيمة شفافية جديدة ([alpha] بين 0.0 و 1.0).
  Color withValues({required double alpha}) {
    final int a = (alpha.clamp(0.0, 1.0) * 255).round();
    // ignore: deprecated_member_use
    return Color.fromARGB(a, red, green, blue);
  }
}
