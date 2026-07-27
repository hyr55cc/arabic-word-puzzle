import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/arabic_utils.dart';
import '../../domain/entities/level.dart';
import '../../domain/entities/level_progress.dart';
import 'app_providers.dart';

/// نتيجة محاولة تكوين كلمة.
enum SubmitResult { correct, bonus, duplicate, invalid, tooShort, levelWon }

/// حالة اللعب داخل مرحلة واحدة.
class GameState {
  const GameState({
    required this.level,
    required this.shuffledLetters,
    required this.foundWords,
    required this.foundBonusWords,
    required this.revealedLetters,
    required this.selection,
    required this.hintsUsed,
    required this.isWon,
    required this.lastResult,
    required this.lastWord,
    required this.solutionRevealed,
  });

  factory GameState.initial(Level level, LevelProgress progress) {
    return GameState(
      level: level,
      shuffledLetters: List<String>.of(level.letters)..shuffle(Random()),
      foundWords: Set<String>.of(progress.foundWords),
      foundBonusWords: Set<String>.of(progress.foundBonusWords),
      revealedLetters: const <String, Set<int>>{},
      selection: const <int>[],
      hintsUsed: progress.hintsUsed,
      isWon: progress.completed,
      lastResult: null,
      lastWord: '',
      solutionRevealed: false,
    );
  }

  final Level level;

  /// ترتيب عرض الحروف على العجلة.
  final List<String> shuffledLetters;
  final Set<String> foundWords;
  final Set<String> foundBonusWords;

  /// حروف كُشفت بالتلميح لكل كلمة: {الكلمة: مواضع الحروف}.
  final Map<String, Set<int>> revealedLetters;

  /// مؤشرات الحروف المحددة حاليًا بالسحب.
  final List<int> selection;
  final int hintsUsed;
  final bool isWon;
  final SubmitResult? lastResult;
  final String lastWord;
  final bool solutionRevealed;

  String get currentWord =>
      selection.map((int i) => shuffledLetters[i]).join();

  bool get allWordsFound =>
      level.words.every((String w) => foundWords.contains(w));

  double get progressRatio =>
      level.words.isEmpty ? 0 : foundWords.length / level.words.length;

  GameState copyWith({
    List<String>? shuffledLetters,
    Set<String>? foundWords,
    Set<String>? foundBonusWords,
    Map<String, Set<int>>? revealedLetters,
    List<int>? selection,
    int? hintsUsed,
    bool? isWon,
    SubmitResult? lastResult,
    bool clearLastResult = false,
    String? lastWord,
    bool? solutionRevealed,
  }) {
    return GameState(
      level: level,
      shuffledLetters: shuffledLetters ?? this.shuffledLetters,
      foundWords: foundWords ?? this.foundWords,
      foundBonusWords: foundBonusWords ?? this.foundBonusWords,
      revealedLetters: revealedLetters ?? this.revealedLetters,
      selection: selection ?? this.selection,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      isWon: isWon ?? this.isWon,
      lastResult: clearLastResult ? null : (lastResult ?? this.lastResult),
      lastWord: lastWord ?? this.lastWord,
      solutionRevealed: solutionRevealed ?? this.solutionRevealed,
    );
  }
}

/// متحكم اللعب: التحديد، التحقق، التلميحات، الفوز.
class GameController extends FamilyNotifier<GameState, Level> {
  final Random _random = Random();

  @override
  GameState build(Level arg) {
    final LevelProgress progress = ref.read(progressProvider.notifier).of(arg.id);
    return GameState.initial(arg, progress);
  }

  // ------------------------------------------------------------------ تحديد

  void startSelection(int index) {
    ref.read(audioServiceProvider).select();
    ref.read(hapticsServiceProvider).lightTap();
    state = state.copyWith(
      selection: <int>[index],
      clearLastResult: true,
    );
  }

  void addToSelection(int index) {
    if (state.selection.contains(index)) return;
    ref.read(audioServiceProvider).select();
    ref.read(hapticsServiceProvider).lightTap();
    state = state.copyWith(selection: <int>[...state.selection, index]);
  }

  /// التراجع عند العودة إلى الحرف قبل الأخير.
  void maybeBacktrack(int index) {
    final List<int> sel = state.selection;
    if (sel.length >= 2 && sel[sel.length - 2] == index) {
      state = state.copyWith(selection: sel.sublist(0, sel.length - 1));
    }
  }

  Future<SubmitResult> endSelection() async {
    final String word = state.currentWord;
    state = state.copyWith(selection: const <int>[]);
    if (word.length < 2) {
      state = state.copyWith(lastResult: SubmitResult.tooShort, lastWord: word);
      return SubmitResult.tooShort;
    }
    return _submit(word);
  }

  Future<SubmitResult> _submit(String raw) async {
    final String word = ArabicUtils.normalize(raw);
    final GameState s = state;

    if (s.foundWords.contains(word) || s.foundBonusWords.contains(word)) {
      state = s.copyWith(
        lastResult: SubmitResult.duplicate,
        lastWord: word,
      );
      return SubmitResult.duplicate;
    }

    if (s.level.words.contains(word)) {
      final Set<String> found = <String>{...s.foundWords, word};
      ref.read(audioServiceProvider).correct();
      ref.read(hapticsServiceProvider).success();
      await ref.read(statsProvider.notifier).addWordFound(isBonus: false);
      state = s.copyWith(
        foundWords: found,
        lastResult: SubmitResult.correct,
        lastWord: word,
      );
      await _persist();
      if (state.allWordsFound && !state.isWon) {
        await _handleWin();
        return SubmitResult.levelWon;
      }
      return SubmitResult.correct;
    }

    if (s.level.bonusWords.contains(word)) {
      ref.read(audioServiceProvider).bonus();
      ref.read(hapticsServiceProvider).success();
      await ref.read(statsProvider.notifier).addWordFound(isBonus: true);
      state = s.copyWith(
        foundBonusWords: <String>{...s.foundBonusWords, word},
        lastResult: SubmitResult.bonus,
        lastWord: word,
      );
      await _persist();
      return SubmitResult.bonus;
    }

    ref.read(audioServiceProvider).wrong();
    ref.read(hapticsServiceProvider).failure();
    await ref.read(statsProvider.notifier).breakStreak();
    state = s.copyWith(lastResult: SubmitResult.invalid, lastWord: word);
    return SubmitResult.invalid;
  }

  // --------------------------------------------------------------- تلميحات

  /// كشف حرف عشوائي من كلمة غير مكتملة.
  Future<void> revealLetter() async {
    final GameState s = state;
    final List<String> remaining = s.level.words
        .where((String w) => !s.foundWords.contains(w))
        .toList();
    if (remaining.isEmpty) return;
    ref.read(audioServiceProvider).hint();

    // نختار الكلمة ذات أقل حروف مكشوفة.
    remaining.sort(
      (String a, String b) => (s.revealedLetters[a]?.length ?? 0)
          .compareTo(s.revealedLetters[b]?.length ?? 0),
    );
    final String word = remaining.first;
    final Set<int> revealed = Set<int>.of(s.revealedLetters[word] ?? <int>{});
    final List<int> hidden = <int>[
      for (int i = 0; i < word.length; i++)
        if (!revealed.contains(i)) i,
    ];
    if (hidden.isEmpty) return;
    revealed.add(hidden[_random.nextInt(hidden.length)]);

    final Map<String, Set<int>> next =
        Map<String, Set<int>>.of(s.revealedLetters);
    next[word] = revealed;
    state = s.copyWith(revealedLetters: next, hintsUsed: s.hintsUsed + 1);

    // إن اكتملت الكلمة بالكشف تُحتسب كموجودة.
    if (revealed.length == word.length) {
      await _forceFind(word);
    } else {
      await _persist();
    }
  }

  /// كشف كلمة كاملة غير مكتملة.
  Future<void> revealWord() async {
    final GameState s = state;
    final List<String> remaining = s.level.words
        .where((String w) => !s.foundWords.contains(w))
        .toList();
    if (remaining.isEmpty) return;
    ref.read(audioServiceProvider).hint();
    state = s.copyWith(hintsUsed: s.hintsUsed + 1);
    await _forceFind(remaining.first);
  }

  /// كشف الحل بالكامل.
  Future<void> revealSolution() async {
    final GameState s = state;
    if (s.allWordsFound) return;
    ref.read(audioServiceProvider).hint();
    state = s.copyWith(
      hintsUsed: s.hintsUsed + s.level.words.length,
      solutionRevealed: true,
    );
    final Set<String> all = <String>{...s.foundWords, ...s.level.words};
    state = state.copyWith(foundWords: all);
    await _persist();
    if (!state.isWon) await _handleWin();
  }

  Future<void> _forceFind(String word) async {
    state = state.copyWith(foundWords: <String>{...state.foundWords, word});
    await _persist();
    if (state.allWordsFound && !state.isWon) {
      await _handleWin();
    }
  }

  /// خلط ترتيب الحروف.
  void shuffleLetters() {
    ref.read(audioServiceProvider).shuffle();
    ref.read(hapticsServiceProvider).lightTap();
    final List<String> next = List<String>.of(state.shuffledLetters);
    // نضمن تغيّر الترتيب فعليًا.
    final String before = next.join();
    do {
      next.shuffle(_random);
    } while (next.length > 1 && next.join() == before);
    state = state.copyWith(selection: const <int>[], shuffledLetters: next);
  }

  // ------------------------------------------------------------------- فوز

  Future<void> _handleWin() async {
    final GameState s = state;
    final int stars = s.solutionRevealed
        ? 1
        : s.hintsUsed == 0
            ? 3
            : 2;
    // لا تُحتسب المرحلة في الإحصائيات إلا عند إكمالها لأول مرة.
    final bool firstCompletion =
        !ref.read(progressProvider.notifier).of(s.level.id).completed;
    state = s.copyWith(isWon: true);
    ref.read(audioServiceProvider).win();
    ref.read(hapticsServiceProvider).victory();
    if (firstCompletion) {
      await ref
          .read(statsProvider.notifier)
          .addLevelCompleted(s.level.reward);
    }
    await _persist(completed: true, stars: stars);
  }

  Future<void> _persist({bool completed = false, int? stars}) async {
    final GameState s = state;
    final LevelProgress previous =
        ref.read(progressProvider.notifier).of(s.level.id);
    final int newStars = stars ?? previous.stars;
    await ref.read(progressProvider.notifier).save(
          LevelProgress(
            levelId: s.level.id,
            foundWords: s.foundWords,
            foundBonusWords: s.foundBonusWords,
            completed: completed || previous.completed,
            stars: newStars > previous.stars ? newStars : previous.stars,
            hintsUsed: s.hintsUsed,
          ),
        );
  }

  /// إعادة لعب المرحلة من الصفر.
  void replay() {
    state = GameState.initial(
      state.level,
      LevelProgress(levelId: state.level.id),
    );
  }
}

final NotifierProviderFamily<GameController, GameState, Level>
    gameControllerProvider =
    NotifierProvider.family<GameController, GameState, Level>(
  GameController.new,
);
