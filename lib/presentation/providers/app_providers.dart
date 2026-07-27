import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/level_asset_datasource.dart';
import '../../data/repositories/level_repository_impl.dart';
import '../../data/repositories/progress_repository_impl.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../data/repositories/stats_repository_impl.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/game_stats.dart';
import '../../domain/entities/level.dart';
import '../../domain/entities/level_progress.dart';
import '../../domain/repositories/level_repository.dart';
import '../../domain/repositories/progress_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/stats_repository.dart';
import '../../services/audio_service.dart';
import '../../services/haptics_service.dart';
import '../../services/sync_service.dart';

// ---------------------------------------------------------------------------
// المستودعات والخدمات
// ---------------------------------------------------------------------------

final Provider<LevelRepository> levelRepositoryProvider =
    Provider<LevelRepository>(
  (Ref ref) => LevelRepositoryImpl(const LevelAssetDataSource()),
);

final Provider<ProgressRepository> progressRepositoryProvider =
    Provider<ProgressRepository>((Ref ref) => ProgressRepositoryImpl());

final Provider<SettingsRepository> settingsRepositoryProvider =
    Provider<SettingsRepository>((Ref ref) => SettingsRepositoryImpl());

final Provider<StatsRepository> statsRepositoryProvider =
    Provider<StatsRepository>((Ref ref) => StatsRepositoryImpl());

final Provider<AudioService> audioServiceProvider = Provider<AudioService>(
  (Ref ref) {
    final AudioService service = AudioService();
    ref.onDispose(service.dispose);
    return service;
  },
);

final Provider<HapticsService> hapticsServiceProvider =
    Provider<HapticsService>((Ref ref) => HapticsService());

final Provider<SyncService> syncServiceProvider =
    Provider<SyncService>((Ref ref) => SyncService());

// ---------------------------------------------------------------------------
// المراحل والقاموس
// ---------------------------------------------------------------------------

final FutureProvider<List<Level>> levelsProvider =
    FutureProvider<List<Level>>((Ref ref) {
  return ref.watch(levelRepositoryProvider).loadLevels();
});

final FutureProvider<Set<String>> dictionaryProvider =
    FutureProvider<Set<String>>((Ref ref) {
  return ref.watch(levelRepositoryProvider).loadDictionary();
});

// ---------------------------------------------------------------------------
// الإعدادات
// ---------------------------------------------------------------------------

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final AppSettings settings = ref.read(settingsRepositoryProvider).load();
    _apply(settings);
    return settings;
  }

  void _apply(AppSettings settings) {
    final AudioService audio = ref.read(audioServiceProvider);
    audio.soundEnabled = settings.soundEnabled;
    ref.read(hapticsServiceProvider).enabled = settings.vibrationEnabled;
    if (settings.musicEnabled) {
      audio.startMusic();
    } else {
      audio.stopMusic();
    }
  }

  Future<void> _update(AppSettings next) async {
    state = next;
    _apply(next);
    await ref.read(settingsRepositoryProvider).save(next);
  }

  Future<void> setMusic(bool value) =>
      _update(state.copyWith(musicEnabled: value));

  Future<void> setSound(bool value) =>
      _update(state.copyWith(soundEnabled: value));

  Future<void> setVibration(bool value) =>
      _update(state.copyWith(vibrationEnabled: value));

  Future<void> setDarkMode(bool value) =>
      _update(state.copyWith(darkMode: value));
}

final NotifierProvider<SettingsNotifier, AppSettings> settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

// ---------------------------------------------------------------------------
// التقدم
// ---------------------------------------------------------------------------

class ProgressNotifier extends Notifier<Map<int, LevelProgress>> {
  @override
  Map<int, LevelProgress> build() {
    final Map<int, LevelProgress> local =
        ref.read(progressRepositoryProvider).loadAll();
    _mergeFromCloud(local);
    return local;
  }

  Future<void> _mergeFromCloud(Map<int, LevelProgress> local) async {
    final ({Map<int, LevelProgress> progress, GameStats stats})? remote =
        await ref.read(syncServiceProvider).pull();
    if (remote == null) return;
    final Map<int, LevelProgress> merged =
        SyncService.mergeProgress(local, remote.progress);
    state = merged;
    for (final LevelProgress p in merged.values) {
      await ref.read(progressRepositoryProvider).save(p);
    }
  }

  LevelProgress of(int levelId) =>
      state[levelId] ?? LevelProgress(levelId: levelId);

  Future<void> save(LevelProgress progress) async {
    state = <int, LevelProgress>{...state, progress.levelId: progress};
    await ref.read(progressRepositoryProvider).save(progress);
    // مزامنة سحابية غير معطِّلة.
    ref.read(syncServiceProvider).push(
          progress: state,
          stats: ref.read(statsProvider),
        );
  }

  Future<void> reset() async {
    state = <int, LevelProgress>{};
    await ref.read(progressRepositoryProvider).clear();
  }
}

final NotifierProvider<ProgressNotifier, Map<int, LevelProgress>>
    progressProvider =
    NotifierProvider<ProgressNotifier, Map<int, LevelProgress>>(
  ProgressNotifier.new,
);

// ---------------------------------------------------------------------------
// الإحصائيات
// ---------------------------------------------------------------------------

class StatsNotifier extends Notifier<GameStats> {
  @override
  GameStats build() => ref.read(statsRepositoryProvider).load();

  Future<void> _save(GameStats next) async {
    state = next;
    await ref.read(statsRepositoryProvider).save(next);
  }

  Future<void> addWordFound({required bool isBonus}) async {
    final int streak = state.currentStreak + 1;
    await _save(
      state.copyWith(
        wordsFound: state.wordsFound + (isBonus ? 0 : 1),
        bonusWordsFound: state.bonusWordsFound + (isBonus ? 1 : 0),
        currentStreak: streak,
        bestStreak: streak > state.bestStreak ? streak : state.bestStreak,
      ),
    );
  }

  Future<void> breakStreak() => _save(state.copyWith(currentStreak: 0));

  Future<void> addLevelCompleted(int reward) => _save(
        state.copyWith(
          levelsCompleted: state.levelsCompleted + 1,
          totalScore: state.totalScore + reward,
        ),
      );

  Future<void> addPlayTime(int seconds) =>
      _save(state.copyWith(secondsPlayed: state.secondsPlayed + seconds));

  Future<void> reset() async {
    state = const GameStats();
    await ref.read(statsRepositoryProvider).clear();
  }
}

final NotifierProvider<StatsNotifier, GameStats> statsProvider =
    NotifierProvider<StatsNotifier, GameStats>(StatsNotifier.new);
