/// كيان "المرحلة": حروفها وكلماتها وكلماتها الإضافية ومكافأتها.
class Level {
  const Level({
    required this.id,
    required this.letters,
    required this.words,
    required this.bonusWords,
    required this.reward,
  });

  /// رقم المرحلة (يبدأ من 1).
  final int id;

  /// حروف المرحلة (مُطبَّعة).
  final List<String> letters;

  /// الكلمات المطلوبة لإكمال المرحلة (مُطبَّعة).
  final List<String> words;

  /// كلمات إضافية صحيحة تُحتسب كمكافأة.
  final List<String> bonusWords;

  /// نقاط مكافأة إكمال المرحلة.
  final int reward;

  int get wordCount => words.length;
}
