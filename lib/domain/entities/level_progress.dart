/// تقدم اللاعب في مرحلة واحدة.
class LevelProgress {
  const LevelProgress({
    required this.levelId,
    this.foundWords = const <String>{},
    this.foundBonusWords = const <String>{},
    this.completed = false,
    this.stars = 0,
    this.hintsUsed = 0,
  });

  final int levelId;
  final Set<String> foundWords;
  final Set<String> foundBonusWords;
  final bool completed;

  /// 0 إلى 3 نجوم.
  final int stars;
  final int hintsUsed;

  LevelProgress copyWith({
    Set<String>? foundWords,
    Set<String>? foundBonusWords,
    bool? completed,
    int? stars,
    int? hintsUsed,
  }) {
    return LevelProgress(
      levelId: levelId,
      foundWords: foundWords ?? this.foundWords,
      foundBonusWords: foundBonusWords ?? this.foundBonusWords,
      completed: completed ?? this.completed,
      stars: stars ?? this.stars,
      hintsUsed: hintsUsed ?? this.hintsUsed,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'levelId': levelId,
        'foundWords': foundWords.toList(),
        'foundBonusWords': foundBonusWords.toList(),
        'completed': completed,
        'stars': stars,
        'hintsUsed': hintsUsed,
      };

  factory LevelProgress.fromJson(Map<String, dynamic> json) {
    return LevelProgress(
      levelId: (json['levelId'] as num).toInt(),
      foundWords:
          (json['foundWords'] as List<dynamic>? ?? <dynamic>[]).cast<String>().toSet(),
      foundBonusWords: (json['foundBonusWords'] as List<dynamic>? ?? <dynamic>[])
          .cast<String>()
          .toSet(),
      completed: json['completed'] as bool? ?? false,
      stars: (json['stars'] as num?)?.toInt() ?? 0,
      hintsUsed: (json['hintsUsed'] as num?)?.toInt() ?? 0,
    );
  }
}
