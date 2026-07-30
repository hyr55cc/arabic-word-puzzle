import '../../domain/entities/level.dart';
import '../../domain/repositories/level_repository.dart';
import '../datasources/level_asset_datasource.dart';

/// تنفيذ مستودع المراحل مع تخزين مؤقت في الذاكرة لسرعة الإقلاع.
class LevelRepositoryImpl implements LevelRepository {
  LevelRepositoryImpl(this._dataSource);

  final LevelAssetDataSource _dataSource;

  List<Level>? _levelsCache;
  Set<String>? _dictionaryCache;

  @override
  Future<List<Level>> loadLevels() async {
    // مهم: ننسخ إلى List<Level> صريحة. لو أعدنا List<LevelModel> مباشرةً
    // لبقي نوعها الفعلي وقت التشغيل List<LevelModel>، فتفشل عمليات مثل
    // firstWhere(orElse: () => Level(...)) على الويب بخطأ نوع.
    return _levelsCache ??= List<Level>.of(await _dataSource.loadLevels());
  }

  @override
  Future<Set<String>> loadDictionary() async {
    return _dictionaryCache ??= await _dataSource.loadDictionary();
  }
}
