/// أدوات معالجة النصوص العربية.
///
/// التطبيع المعتمد في اللعبة:
/// * أ / إ / آ / ٱ  →  ا
/// * ى  →  ي
/// * ة  →  ه
/// * حذف التشكيل بالكامل.
abstract final class ArabicUtils {
  static final RegExp _tashkeel = RegExp(r'[ً-ْٰ]');

  /// يعيد الكلمة بصيغة مُطبَّعة موحدة للمقارنة.
  static String normalize(String input) {
    return input
        .replaceAll(_tashkeel, '')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ٱ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .trim();
  }

  /// هل النص مكوَّن من حروف عربية فقط؟
  static bool isArabic(String input) {
    if (input.isEmpty) return false;
    return input.runes.every((int r) => r >= 0x0621 && r <= 0x064A);
  }

  /// هل يمكن تكوين [word] من مجموعة [letters] (مع مراعاة التكرار)؟
  static bool canFormFrom(String word, List<String> letters) {
    final Map<String, int> pool = <String, int>{};
    for (final String l in letters) {
      pool[l] = (pool[l] ?? 0) + 1;
    }
    for (final String c in word.split('')) {
      final int available = pool[c] ?? 0;
      if (available <= 0) return false;
      pool[c] = available - 1;
    }
    return true;
  }

  /// تحويل رقم إلى أرقام مشرقية (١٢٣).
  static String toArabicDigits(int value) {
    const List<String> digits = <String>[
      '٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩',
    ];
    return value
        .toString()
        .split('')
        .map((String d) => d == '-' ? '-' : digits[int.parse(d)])
        .join();
  }

  /// تنسيق مدة زمنية بالعربية (مثال: ٣ س ٢٥ د).
  static String formatDuration(Duration d) {
    final int hours = d.inHours;
    final int minutes = d.inMinutes % 60;
    if (hours > 0) {
      return '${toArabicDigits(hours)} س ${toArabicDigits(minutes)} د';
    }
    if (minutes > 0) return '${toArabicDigits(minutes)} د';
    return '${toArabicDigits(d.inSeconds)} ث';
  }
}
