import 'package:arabic_word_puzzle/core/utils/arabic_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ArabicUtils.normalize', () {
    test('يوحد الهمزات إلى ألف', () {
      expect(ArabicUtils.normalize('أحمد'), 'احمد');
      expect(ArabicUtils.normalize('إسلام'), 'اسلام');
      expect(ArabicUtils.normalize('آمال'), 'امال');
      expect(ArabicUtils.normalize('ٱقرأ'), 'اقرا');
    });

    test('يحول ى إلى ي و ة إلى ه', () {
      expect(ArabicUtils.normalize('مستشفى'), 'مستشفي');
      expect(ArabicUtils.normalize('مدرسة'), 'مدرسه');
    });

    test('يحذف التشكيل', () {
      expect(ArabicUtils.normalize('كَتَبَ'), 'كتب');
      expect(ArabicUtils.normalize('مُدَرِّسَة'), 'مدرسه');
    });
  });

  group('ArabicUtils.canFormFrom', () {
    test('يقبل الكلمات القابلة للتكوين', () {
      expect(ArabicUtils.canFormFrom('قلم', <String>['ق', 'ل', 'م', 'ا']), isTrue);
    });

    test('يرفض عند نقص تكرار حرف', () {
      expect(ArabicUtils.canFormFrom('ملل', <String>['م', 'ل', 'ق']), isFalse);
    });

    test('يرفض الحروف غير الموجودة', () {
      expect(ArabicUtils.canFormFrom('باب', <String>['ق', 'ل', 'م']), isFalse);
    });
  });

  group('ArabicUtils.toArabicDigits', () {
    test('يحول الأرقام إلى مشرقية', () {
      expect(ArabicUtils.toArabicDigits(123), '١٢٣');
      expect(ArabicUtils.toArabicDigits(0), '٠');
    });
  });

  group('ArabicUtils.formatDuration', () {
    test('ينسق المدد', () {
      expect(ArabicUtils.formatDuration(const Duration(seconds: 30)), '٣٠ ث');
      expect(ArabicUtils.formatDuration(const Duration(minutes: 5)), '٥ د');
      expect(
        ArabicUtils.formatDuration(const Duration(hours: 2, minutes: 15)),
        '٢ س ١٥ د',
      );
    });
  });
}
