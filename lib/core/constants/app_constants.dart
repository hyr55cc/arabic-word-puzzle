/// ثوابت عامة للتطبيق.
abstract final class AppConstants {
  static const String appNameAr = 'لعبة حروف بسمة';
  static const String appTaglineAr = 'اربط الحروف واكتشف الكلمات';

  static const int totalLevels = 100;

  // Hive boxes.
  static const String settingsBox = 'settings_box';
  static const String progressBox = 'progress_box';
  static const String statsBox = 'stats_box';

  // Assets.
  static const String levelsAsset = 'assets/data/levels.json';
  static const String dictionaryAsset = 'assets/data/dictionary.txt';

  // Audio.
  static const String sfxSelect = 'audio/select.wav';
  static const String sfxCorrect = 'audio/correct.wav';
  static const String sfxWrong = 'audio/wrong.wav';
  static const String sfxBonus = 'audio/bonus.wav';
  static const String sfxHint = 'audio/hint.wav';
  static const String sfxWin = 'audio/win.wav';
  static const String sfxShuffle = 'audio/shuffle.wav';
  static const String backgroundMusic = 'audio/music.wav';

  // Firestore.
  static const String playersCollection = 'players';
}
