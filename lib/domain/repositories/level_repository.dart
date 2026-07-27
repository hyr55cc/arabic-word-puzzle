import '../entities/level.dart';

/// مستودع المراحل والقاموس.
abstract interface class LevelRepository {
  /// تحميل جميع المراحل (100 مرحلة).
  Future<List<Level>> loadLevels();

  /// تحميل قاموس الكلمات العربية المُطبَّعة.
  Future<Set<String>> loadDictionary();
}
