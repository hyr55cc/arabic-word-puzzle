/// إحصائيات اللاعب العامة.
class GameStats {
  const GameStats({
    this.levelsCompleted = 0,
    this.wordsFound = 0,
    this.bonusWordsFound = 0,
    this.secondsPlayed = 0,
    this.bestStreak = 0,
    this.currentStreak = 0,
    this.totalScore = 0,
  });

  final int levelsCompleted;
  final int wordsFound;
  final int bonusWordsFound;
  final int secondsPlayed;

  /// أفضل سلسلة إجابات صحيحة متتالية.
  final int bestStreak;
  final int currentStreak;
  final int totalScore;

  GameStats copyWith({
    int? levelsCompleted,
    int? wordsFound,
    int? bonusWordsFound,
    int? secondsPlayed,
    int? bestStreak,
    int? currentStreak,
    int? totalScore,
  }) {
    return GameStats(
      levelsCompleted: levelsCompleted ?? this.levelsCompleted,
      wordsFound: wordsFound ?? this.wordsFound,
      bonusWordsFound: bonusWordsFound ?? this.bonusWordsFound,
      secondsPlayed: secondsPlayed ?? this.secondsPlayed,
      bestStreak: bestStreak ?? this.bestStreak,
      currentStreak: currentStreak ?? this.currentStreak,
      totalScore: totalScore ?? this.totalScore,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'levelsCompleted': levelsCompleted,
        'wordsFound': wordsFound,
        'bonusWordsFound': bonusWordsFound,
        'secondsPlayed': secondsPlayed,
        'bestStreak': bestStreak,
        'currentStreak': currentStreak,
        'totalScore': totalScore,
      };

  factory GameStats.fromJson(Map<String, dynamic> json) {
    int read(String key) => (json[key] as num?)?.toInt() ?? 0;
    return GameStats(
      levelsCompleted: read('levelsCompleted'),
      wordsFound: read('wordsFound'),
      bonusWordsFound: read('bonusWordsFound'),
      secondsPlayed: read('secondsPlayed'),
      bestStreak: read('bestStreak'),
      currentStreak: read('currentStreak'),
      totalScore: read('totalScore'),
    );
  }
}
