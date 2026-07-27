import 'dart:convert';

import 'package:hive/hive.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/game_stats.dart';
import '../../domain/repositories/stats_repository.dart';

/// حفظ الإحصائيات محليًا عبر Hive.
class StatsRepositoryImpl implements StatsRepository {
  StatsRepositoryImpl() : _box = Hive.box<dynamic>(AppConstants.statsBox);

  static const String _key = 'game_stats';

  final Box<dynamic> _box;

  @override
  GameStats load() {
    final String? raw = _box.get(_key) as String?;
    if (raw == null) return const GameStats();
    return GameStats.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> save(GameStats stats) async {
    await _box.put(_key, jsonEncode(stats.toJson()));
  }

  @override
  Future<void> clear() => _box.delete(_key);
}
