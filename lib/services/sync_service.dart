import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../core/constants/app_constants.dart';
import '../domain/entities/game_stats.dart';
import '../domain/entities/level_progress.dart';
import '../firebase/firebase_bootstrap.dart';

/// مزامنة سحابية "دون اتصال أولًا":
///
/// * التقدم يُحفظ محليًا دائمًا وفورًا (Hive).
/// * عند توفر الإنترنت وFirebase تُدفع البيانات إلى Firestore تلقائيًا.
/// * عند الإقلاع تُدمج البيانات السحابية مع المحلية (الأفضل يفوز).
class SyncService {
  SyncService();

  static const String _playerIdKey = 'sync_player_id';

  String _playerId() {
    final Box<dynamic> box = Hive.box<dynamic>(AppConstants.settingsBox);
    String? id = box.get(_playerIdKey) as String?;
    if (id == null) {
      id = 'p_${DateTime.now().microsecondsSinceEpoch}_'
          '${Random().nextInt(0xFFFFFF).toRadixString(16)}';
      box.put(_playerIdKey, id);
    }
    return id;
  }

  DocumentReference<Map<String, dynamic>>? _doc() {
    if (!FirebaseBootstrap.isAvailable) return null;
    return FirebaseFirestore.instance
        .collection(AppConstants.playersCollection)
        .doc(_playerId());
  }

  /// دفع الحالة الكاملة إلى السحابة. يفشل بصمت دون اتصال.
  Future<void> push({
    required Map<int, LevelProgress> progress,
    required GameStats stats,
  }) async {
    final DocumentReference<Map<String, dynamic>>? doc = _doc();
    if (doc == null) return;
    try {
      await doc.set(<String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
        'stats': stats.toJson(),
        'progress': <String, dynamic>{
          for (final LevelProgress p in progress.values)
            '${p.levelId}': jsonEncode(p.toJson()),
        },
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('تعذرت المزامنة الآن، سيُعاد المحاولة لاحقًا: $e');
    }
  }

  /// سحب الحالة من السحابة ودمجها (يُعيد null دون اتصال).
  Future<({Map<int, LevelProgress> progress, GameStats stats})?> pull() async {
    final DocumentReference<Map<String, dynamic>>? doc = _doc();
    if (doc == null) return null;
    try {
      final DocumentSnapshot<Map<String, dynamic>> snap = await doc.get();
      final Map<String, dynamic>? data = snap.data();
      if (data == null) return null;
      final Map<int, LevelProgress> progress = <int, LevelProgress>{};
      final Map<String, dynamic> rawProgress =
          (data['progress'] as Map<String, dynamic>? ?? <String, dynamic>{});
      for (final MapEntry<String, dynamic> e in rawProgress.entries) {
        final LevelProgress p = LevelProgress.fromJson(
          jsonDecode(e.value as String) as Map<String, dynamic>,
        );
        progress[p.levelId] = p;
      }
      final GameStats stats = GameStats.fromJson(
        (data['stats'] as Map<String, dynamic>? ?? <String, dynamic>{}),
      );
      return (progress: progress, stats: stats);
    } catch (e) {
      debugPrint('تعذر سحب البيانات السحابية: $e');
      return null;
    }
  }

  /// دمج تقدّمين: الأكثر إنجازًا يفوز لكل مرحلة.
  static Map<int, LevelProgress> mergeProgress(
    Map<int, LevelProgress> local,
    Map<int, LevelProgress> remote,
  ) {
    final Map<int, LevelProgress> merged = Map<int, LevelProgress>.of(local);
    for (final MapEntry<int, LevelProgress> e in remote.entries) {
      final LevelProgress? mine = merged[e.key];
      if (mine == null) {
        merged[e.key] = e.value;
        continue;
      }
      final bool remoteBetter = e.value.foundWords.length >
              mine.foundWords.length ||
          (e.value.completed && !mine.completed) ||
          e.value.stars > mine.stars;
      if (remoteBetter) merged[e.key] = e.value;
    }
    return merged;
  }

  /// دمج إحصائيتين: القيم الأكبر تفوز.
  static GameStats mergeStats(GameStats a, GameStats b) {
    int mx(int x, int y) => x > y ? x : y;
    return GameStats(
      levelsCompleted: mx(a.levelsCompleted, b.levelsCompleted),
      wordsFound: mx(a.wordsFound, b.wordsFound),
      bonusWordsFound: mx(a.bonusWordsFound, b.bonusWordsFound),
      secondsPlayed: mx(a.secondsPlayed, b.secondsPlayed),
      bestStreak: mx(a.bestStreak, b.bestStreak),
      currentStreak: mx(a.currentStreak, b.currentStreak),
      totalScore: mx(a.totalScore, b.totalScore),
    );
  }
}
