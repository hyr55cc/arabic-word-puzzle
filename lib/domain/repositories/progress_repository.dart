import '../entities/level_progress.dart';

/// مستودع حفظ التقدم.
abstract interface class ProgressRepository {
  Map<int, LevelProgress> loadAll();

  Future<void> save(LevelProgress progress);

  Future<void> clear();
}
