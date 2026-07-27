import 'package:arabic_word_puzzle/domain/entities/app_settings.dart';
import 'package:arabic_word_puzzle/domain/entities/game_stats.dart';
import 'package:arabic_word_puzzle/domain/entities/level_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('LevelProgress: حفظ واستعادة JSON دون فقد', () {
    const LevelProgress original = LevelProgress(
      levelId: 7,
      foundWords: <String>{'قلم', 'علم'},
      foundBonusWords: <String>{'لمع'},
      completed: true,
      stars: 3,
      hintsUsed: 0,
    );
    final LevelProgress restored =
        LevelProgress.fromJson(original.toJson());
    expect(restored.levelId, 7);
    expect(restored.foundWords, <String>{'قلم', 'علم'});
    expect(restored.foundBonusWords, <String>{'لمع'});
    expect(restored.completed, isTrue);
    expect(restored.stars, 3);
  });

  test('GameStats: حفظ واستعادة JSON دون فقد', () {
    const GameStats original = GameStats(
      levelsCompleted: 12,
      wordsFound: 80,
      bonusWordsFound: 9,
      secondsPlayed: 3600,
      bestStreak: 15,
      currentStreak: 3,
      totalScore: 640,
    );
    final GameStats restored = GameStats.fromJson(original.toJson());
    expect(restored.levelsCompleted, 12);
    expect(restored.wordsFound, 80);
    expect(restored.bestStreak, 15);
    expect(restored.totalScore, 640);
  });

  test('AppSettings: القيم الافتراضية واستعادة JSON', () {
    const AppSettings defaults = AppSettings();
    expect(defaults.musicEnabled, isTrue);
    expect(defaults.darkMode, isFalse);

    final AppSettings restored = AppSettings.fromJson(
      defaults.copyWith(darkMode: true).toJson(),
    );
    expect(restored.darkMode, isTrue);
  });
}
