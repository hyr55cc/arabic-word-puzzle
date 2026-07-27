import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';

/// خدمة الأصوات: مؤثرات قصيرة عبر مجموعة مشغّلات متناوبة
/// حتى لا يقطع صوتٌ صوتًا آخر.
class AudioService {
  AudioService() {
    for (int i = 0; i < _poolSize; i++) {
      final AudioPlayer p = AudioPlayer();
      p.setReleaseMode(ReleaseMode.stop);
      _pool.add(p);
    }
  }

  static const int _poolSize = 4;
  final List<AudioPlayer> _pool = <AudioPlayer>[];
  final AudioPlayer _musicPlayer = AudioPlayer();
  int _next = 0;
  bool _musicStarted = false;

  bool soundEnabled = true;

  /// تشغيل موسيقى الخلفية الهادئة في حلقة متكررة.
  Future<void> startMusic() async {
    try {
      if (_musicStarted) {
        await _musicPlayer.resume();
        return;
      }
      _musicStarted = true;
      await _musicPlayer.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer.play(
        AssetSource(AppConstants.backgroundMusic),
        volume: 0.45,
      );
    } catch (e) {
      debugPrint('تعذر تشغيل الموسيقى: $e');
    }
  }

  Future<void> stopMusic() async {
    try {
      await _musicPlayer.pause();
    } catch (e) {
      debugPrint('تعذر إيقاف الموسيقى: $e');
    }
  }

  Future<void> _play(String asset) async {
    if (!soundEnabled) return;
    try {
      final AudioPlayer player = _pool[_next];
      _next = (_next + 1) % _pool.length;
      await player.stop();
      await player.play(AssetSource(asset), volume: 0.9);
    } catch (e) {
      debugPrint('تعذر تشغيل الصوت $asset: $e');
    }
  }

  Future<void> select() => _play(AppConstants.sfxSelect);
  Future<void> correct() => _play(AppConstants.sfxCorrect);
  Future<void> wrong() => _play(AppConstants.sfxWrong);
  Future<void> bonus() => _play(AppConstants.sfxBonus);
  Future<void> hint() => _play(AppConstants.sfxHint);
  Future<void> win() => _play(AppConstants.sfxWin);
  Future<void> shuffle() => _play(AppConstants.sfxShuffle);

  Future<void> dispose() async {
    await _musicPlayer.dispose();
    for (final AudioPlayer p in _pool) {
      await p.dispose();
    }
  }
}
