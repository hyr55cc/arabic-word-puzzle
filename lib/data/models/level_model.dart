import '../../domain/entities/level.dart';

/// نموذج بيانات المرحلة (JSON ⇄ كيان).
class LevelModel extends Level {
  const LevelModel({
    required super.id,
    required super.letters,
    required super.words,
    required super.bonusWords,
    required super.reward,
  });

  factory LevelModel.fromJson(Map<String, dynamic> json) {
    return LevelModel(
      id: (json['id'] as num).toInt(),
      letters: (json['letters'] as List<dynamic>).cast<String>(),
      words: (json['words'] as List<dynamic>).cast<String>(),
      bonusWords:
          (json['bonus'] as List<dynamic>? ?? <dynamic>[]).cast<String>(),
      reward: (json['reward'] as num?)?.toInt() ?? 10,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'letters': letters,
        'words': words,
        'bonus': bonusWords,
        'reward': reward,
      };
}
