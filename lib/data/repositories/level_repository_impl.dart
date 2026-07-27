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
    return _levelsCache ??= await _dataSource.loadLevels();
  }

  @override
  Future<Set<String>> loadDictionary() async {
    return _dictionaryCache ??= await _dataSource.loadDictionary();
  }
}
