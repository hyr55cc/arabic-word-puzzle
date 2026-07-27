import 'dart:convert';

import 'package:hive/hive.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/level_progress.dart';
import '../../domain/repositories/progress_repository.dart';

/// حفظ التقدم محليًا عبر Hive (يعمل دون اتصال).
class ProgressRepositoryImpl implements ProgressRepository {
  ProgressRepositoryImpl() : _box = Hive.box<dynamic>(AppConstants.progressBox);

  final Box<dynamic> _box;

  @override
  Map<int, LevelProgress> loadAll() {
    final Map<int, LevelProgress> result = <int, LevelProgress>{};
    for (final dynamic key in _box.keys) {
      final String? raw = _box.get(key) as String?;
      if (raw == null) continue;
      final LevelProgress progress =
          LevelProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      result[progress.levelId] = progress;
    }
    return result;
  }

  @override
  Future<void> save(LevelProgress progress) async {
    await _box.put(progress.levelId, jsonEncode(progress.toJson()));
  }

  @override
  Future<void> clear() => _box.clear();
}
