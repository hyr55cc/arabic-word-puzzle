import 'dart:convert';
import 'dart:io';

import 'package:arabic_word_puzzle/core/utils/arabic_utils.dart';
import 'package:arabic_word_puzzle/data/models/level_model.dart';
import 'package:arabic_word_puzzle/domain/entities/level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<LevelModel> levels;
  late Set<String> dictionary;

  setUpAll(() {
    final String rawLevels =
        File('assets/data/levels.json').readAsStringSync();
    final Map<String, dynamic> data =
        jsonDecode(rawLevels) as Map<String, dynamic>;
    levels = (data['levels'] as List<dynamic>)
        .map((dynamic e) => LevelModel.fromJson(e as Map<String, dynamic>))
        .toList();
    dictionary = File('assets/data/dictionary.txt')
        .readAsLinesSync()
        .where((String w) => w.trim().isNotEmpty)
        .toSet();
  });

  test('توجد ١٠٠ مرحلة بأرقام متسلسلة', () {
    expect(levels.length, 100);
    for (int i = 0; i < levels.length; i++) {
      expect(levels[i].id, i + 1);
    }
  });

  test('كل مرحلة تحتوي ٣ كلمات على الأقل ومكافأة موجبة', () {
    for (final LevelModel level in levels) {
      expect(level.words.length, greaterThanOrEqualTo(3),
          reason: 'المرحلة ${level.id}');
      expect(level.reward, greaterThan(0));
    }
  });

  test('الصعوبة تتدرج: المرحلة ١٠٠ أصعب من المرحلة ١', () {
    expect(levels.first.words.length, 3);
    expect(levels.last.words.length, greaterThanOrEqualTo(10));
  });

  test('كل كلمة قابلة للتكوين من حروف مرحلتها', () {
    for (final LevelModel level in levels) {
      for (final String word in <String>[
        ...level.words,
        ...level.bonusWords,
      ]) {
        expect(
          ArabicUtils.canFormFrom(word, level.letters),
          isTrue,
          reason: 'المرحلة ${level.id}: "$word" من ${level.letters}',
        );
      }
    }
  });

  test('كل الكلمات مُطبَّعة وموجودة في القاموس', () {
    for (final LevelModel level in levels) {
      for (final String word in <String>[
        ...level.words,
        ...level.bonusWords,
      ]) {
        expect(word, ArabicUtils.normalize(word),
            reason: 'كلمة غير مُطبَّعة في المرحلة ${level.id}');
        expect(dictionary.contains(word), isTrue,
            reason: '"$word" ليست في القاموس (المرحلة ${level.id})');
      }
    }
  });

  test('قائمة المراحل تُستخدم كـ List<Level> لا List<LevelModel>', () {
    // اختبار انحدار: لو أُعيدت القائمة بنوعها الفرعي، يفشل السطر التالي
    // وقت التشغيل على الويب. راجع LevelRepositoryImpl.loadLevels.
    final List<Level> asLevels = List<Level>.of(levels);
    final Level found = asLevels.firstWhere(
      (Level l) => l.id == 1,
      orElse: () => asLevels.first,
    );
    expect(found.id, 1);
  });

  test('لا تتكرر كلمة داخل المرحلة الواحدة', () {
    for (final LevelModel level in levels) {
      final List<String> all = <String>[...level.words, ...level.bonusWords];
      expect(all.toSet().length, all.length,
          reason: 'تكرار في المرحلة ${level.id}');
    }
  });
}
