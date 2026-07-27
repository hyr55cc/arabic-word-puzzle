import '../entities/game_stats.dart';

/// مستودع الإحصائيات.
abstract interface class StatsRepository {
  GameStats load();

  Future<void> save(GameStats stats);

  Future<void> clear();
}
