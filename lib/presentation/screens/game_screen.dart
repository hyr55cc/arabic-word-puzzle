import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/arabic_utils.dart';
import '../../domain/entities/level.dart';
import '../providers/app_providers.dart';
import '../providers/game_controller.dart';
import '../widgets/bouncy_button.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/glass_card.dart';
import '../widgets/hint_bar.dart';
import '../widgets/letter_wheel.dart';
import '../widgets/stars_row.dart';
import '../widgets/word_grid.dart';
import '../../core/utils/color_compat.dart';

/// شاشة اللعب.
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({required this.levelId, super.key});

  final int levelId;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  final Stopwatch _stopwatch = Stopwatch()..start();

  @override
  void dispose() {
    _stopwatch.stop();
    super.dispose();
  }

  void _recordTime() {
    final int seconds = _stopwatch.elapsed.inSeconds;
    if (seconds > 0) {
      ref.read(statsProvider.notifier).addPlayTime(seconds);
      _stopwatch.reset();
    }
  }

  void _goToLevel(int id) {
    _recordTime();
    context.pushReplacement(AppRoutes.gamePath(id));
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Level>> levelsAsync = ref.watch(levelsProvider);
    return levelsAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (Object e, StackTrace st) => Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('تعذر تحميل المرحلة')),
      ),
      data: (List<Level> levels) {
        final Level level = levels.firstWhere(
          (Level l) => l.id == widget.levelId,
          orElse: () => levels.first,
        );
        return _GameView(
          level: level,
          onNavigate: _goToLevel,
          onExit: _recordTime,
        );
      },
    );
  }
}

class _GameView extends ConsumerStatefulWidget {
  const _GameView({
    required this.level,
    required this.onNavigate,
    required this.onExit,
  });

  final Level level;
  final void Function(int levelId) onNavigate;
  final VoidCallback onExit;

  @override
  ConsumerState<_GameView> createState() => _GameViewState();
}

class _GameViewState extends ConsumerState<_GameView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  bool _showVictory = false;

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Level level = widget.level;
    final GameState state = ref.watch(gameControllerProvider(level));

    // ردود أفعال بصرية على نتيجة آخر محاولة.
    ref.listen(gameControllerProvider(level), (GameState? prev, GameState next) {
      if (prev?.lastResult != next.lastResult && next.lastResult != null) {
        if (next.lastResult == SubmitResult.invalid) {
          _shakeController.forward(from: 0);
        }
      }
      if (!(prev?.isWon ?? false) && next.isWon) {
        setState(() => _showVictory = true);
      }
    });

    final bool landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'المرحلة ${ArabicUtils.toArabicDigits(level.id)}',
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
          tooltip: 'رجوع',
          onPressed: () {
            widget.onExit();
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.home);
            }
          },
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'المرحلة السابقة',
            onPressed: level.id > 1
                ? () => widget.onNavigate(level.id - 1)
                : null,
            icon: const Icon(Icons.skip_next_rounded),
          ),
          IconButton(
            tooltip: 'تخطي إلى المرحلة التالية',
            onPressed: level.id < AppConstants.totalLevels
                ? () => widget.onNavigate(level.id + 1)
                : null,
            icon: const Icon(Icons.skip_previous_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: landscape
                  ? Row(
                      children: <Widget>[
                        Expanded(child: _buildBoard(state)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildWheelArea(state)),
                      ],
                    )
                  : Column(
                      children: <Widget>[
                        Expanded(flex: 4, child: _buildBoard(state)),
                        Expanded(flex: 7, child: _buildWheelArea(state)),
                      ],
                    ),
            ),
            // القصاصات الاحتفالية.
            Positioned.fill(child: ConfettiOverlay(play: _showVictory)),
            if (_showVictory) _VictoryOverlay(
              level: widget.level,
              onReplay: () {
                setState(() => _showVictory = false);
                ref
                    .read(gameControllerProvider(widget.level).notifier)
                    .replay();
              },
              onNext: widget.level.id < AppConstants.totalLevels
                  ? () => widget.onNavigate(widget.level.id + 1)
                  : null,
              onLevels: () {
                widget.onExit();
                context.go(AppRoutes.levels);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoard(GameState state) {
    return Column(
      children: <Widget>[
        const SizedBox(height: 8),
        // شريط التقدم والمكافآت.
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          borderRadius: 18,
          child: Row(
            children: <Widget>[
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: state.progressRatio,
                    minHeight: 8,
                    backgroundColor:
                        AppColors.primary.withValues(alpha: 0.15),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.secondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${ArabicUtils.toArabicDigits(state.foundWords.length)}'
                ' / '
                '${ArabicUtils.toArabicDigits(state.level.wordCount)}',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              if (state.foundBonusWords.isNotEmpty) ...<Widget>[
                const SizedBox(width: 10),
                const Icon(
                  Icons.star_rounded,
                  color: AppColors.star,
                  size: 18,
                ),
                Text(
                  ArabicUtils.toArabicDigits(
                    state.foundBonusWords.length,
                  ),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(child: WordGrid(state: state)),
      ],
    );
  }

  Widget _buildWheelArea(GameState state) {
    return Column(
      children: <Widget>[
        // معاينة الكلمة الحالية مع اهتزاز عند الخطأ.
        AnimatedBuilder(
          animation: _shakeController,
          builder: (BuildContext context, Widget? child) {
            final double t = _shakeController.value;
            final double offset = sin(t * pi * 5) * (1 - t) * 10;
            return Transform.translate(
              offset: Offset(offset, 0),
              child: child,
            );
          },
          child: _CurrentWordChip(state: state),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: LetterWheel(level: widget.level),
            ),
          ),
        ),
        HintBar(level: widget.level),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _CurrentWordChip extends StatelessWidget {
  const _CurrentWordChip({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final String word = state.currentWord;
    final SubmitResult? result = state.lastResult;
    String text = word;
    Color color = AppColors.primary;
    if (word.isEmpty) {
      switch (result) {
        case SubmitResult.invalid:
          text = 'ليست كلمة صحيحة';
          color = AppColors.error;
        case SubmitResult.duplicate:
          text = 'وجدتها من قبل';
          color = AppColors.accent;
        case SubmitResult.bonus:
          text = 'كلمة إضافية! ${state.lastWord}';
          color = AppColors.star;
        case SubmitResult.correct:
        case SubmitResult.levelWon:
          text = 'أحسنت! ${state.lastWord}';
          color = AppColors.success;
        case SubmitResult.tooShort:
        case null:
          text = 'اسحب بين الحروف لتكوين كلمة';
          color = AppColors.primary;
      }
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: color.withValues(alpha: word.isEmpty ? 0.12 : 0.9),
      ),
      child: Text(
        text.isEmpty ? ' ' : text,
        style: TextStyle(
          fontSize: word.isEmpty ? 15 : 24,
          fontWeight: FontWeight.w800,
          color: word.isEmpty ? null : Colors.white,
        ),
      ),
    );
  }
}

/// نافذة الفوز.
class _VictoryOverlay extends ConsumerWidget {
  const _VictoryOverlay({
    required this.level,
    required this.onReplay,
    required this.onLevels,
    this.onNext,
  });

  final Level level;
  final VoidCallback onReplay;
  final VoidCallback onLevels;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int stars =
        ref.watch(progressProvider)[level.id]?.stars ?? 1;

    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.55),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.7, end: 1),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutBack,
          builder: (BuildContext context, double scale, Widget? child) =>
              Transform.scale(scale: scale, child: child),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'أحسنت!',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'أكملت المرحلة ${ArabicUtils.toArabicDigits(level.id)}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 12),
                  StarsRow(stars: stars, size: 42),
                  const SizedBox(height: 8),
                  Text(
                    '+${ArabicUtils.toArabicDigits(level.reward)} نقطة',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(color: AppColors.secondary),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      _VictoryAction(
                        icon: Icons.replay_rounded,
                        label: 'إعادة',
                        onPressed: onReplay,
                      ),
                      const SizedBox(width: 10),
                      _VictoryAction(
                        icon: Icons.grid_view_rounded,
                        label: 'المراحل',
                        onPressed: onLevels,
                      ),
                      if (onNext != null) ...<Widget>[
                        const SizedBox(width: 10),
                        _VictoryAction(
                          icon: Icons.navigate_before_rounded,
                          label: 'التالية',
                          onPressed: onNext!,
                          highlighted: true,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VictoryAction extends StatelessWidget {
  const _VictoryAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return BouncyButton(
      onPressed: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: highlighted
              ? const LinearGradient(colors: AppColors.letterGradient)
              : null,
          color: highlighted
              ? null
              : AppColors.primary.withValues(alpha: 0.12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              icon,
              color: highlighted ? Colors.white : AppColors.primary,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: highlighted ? Colors.white : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
