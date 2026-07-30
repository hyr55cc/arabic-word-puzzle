import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/level.dart';
import '../providers/game_controller.dart';
import '../../core/utils/color_compat.dart';

/// عجلة الحروف: يسحب اللاعب إصبعه بين الحروف لتكوين كلمة،
/// مع خط اتصال متدرج متوهج وحروف تتوهج عند التحديد.
class LetterWheel extends ConsumerStatefulWidget {
  const LetterWheel({required this.level, super.key});

  final Level level;

  @override
  ConsumerState<LetterWheel> createState() => _LetterWheelState();
}

class _LetterWheelState extends ConsumerState<LetterWheel> {
  Offset? _pointer;
  bool _dragging = false;

  List<Offset> _centers(Size size, int count) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.shortestSide / 2 * 0.68;
    return List<Offset>.generate(count, (int i) {
      final double angle = -pi / 2 + (2 * pi * i) / count;
      return center + Offset(cos(angle) * radius, sin(angle) * radius);
    });
  }

  int? _hitTest(Offset local, Size size, int count) {
    final List<Offset> centers = _centers(size, count);
    // مساحة لمس أكبر من الحرف المرسوم لتسهيل السحب بالإصبع.
    final double hitRadius = size.shortestSide / 2 * 0.28;
    for (int i = 0; i < centers.length; i++) {
      if ((centers[i] - local).distance <= hitRadius) return i;
    }
    return null;
  }

  void _onPanStart(Offset local, Size size) {
    final GameState state =
        ref.read(gameControllerProvider(widget.level));
    final int? hit = _hitTest(local, size, state.shuffledLetters.length);
    if (hit == null) return;
    _dragging = true;
    setState(() => _pointer = local);
    ref.read(gameControllerProvider(widget.level).notifier).startSelection(hit);
  }

  void _onPanUpdate(Offset local, Size size) {
    if (!_dragging) {
      _onPanStart(local, size);
      return;
    }
    setState(() => _pointer = local);
    final GameState state =
        ref.read(gameControllerProvider(widget.level));
    final int? hit = _hitTest(local, size, state.shuffledLetters.length);
    if (hit == null) return;
    final GameController controller =
        ref.read(gameControllerProvider(widget.level).notifier);
    if (state.selection.isNotEmpty && state.selection.last == hit) return;
    if (state.selection.contains(hit)) {
      controller.maybeBacktrack(hit);
    } else {
      controller.addToSelection(hit);
    }
  }

  Future<void> _onPanEnd() async {
    if (!_dragging) return;
    _dragging = false;
    setState(() => _pointer = null);
    await ref
        .read(gameControllerProvider(widget.level).notifier)
        .endSelection();
  }

  @override
  Widget build(BuildContext context) {
    final GameState state = ref.watch(gameControllerProvider(widget.level));
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size size = Size(constraints.maxWidth, constraints.maxHeight);
        final List<Offset> centers =
            _centers(size, state.shuffledLetters.length);
        final double nodeRadius = size.shortestSide / 2 * 0.215;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (DragStartDetails d) =>
              _onPanStart(d.localPosition, size),
          onPanUpdate: (DragUpdateDetails d) =>
              _onPanUpdate(d.localPosition, size),
          onPanEnd: (_) => _onPanEnd(),
          onPanCancel: _onPanEnd,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              // قرص خلفي زجاجي.
              Center(
                child: Container(
                  width: size.shortestSide * 0.98,
                  height: size.shortestSide * 0.98,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (isDark ? Colors.white : AppColors.primary)
                        .withValues(alpha: isDark ? 0.06 : 0.08),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                ),
              ),
              // خط الاتصال.
              Positioned.fill(
                child: CustomPaint(
                  painter: _ConnectionPainter(
                    points: <Offset>[
                      for (final int i in state.selection) centers[i],
                      if (_pointer != null && state.selection.isNotEmpty)
                        _pointer!,
                    ],
                    strokeWidth: nodeRadius * 0.45,
                  ),
                ),
              ),
              // الحروف.
              for (int i = 0; i < state.shuffledLetters.length; i++)
                _LetterNode(
                  key: ValueKey<String>('node_$i${state.shuffledLetters[i]}'),
                  letter: state.shuffledLetters[i],
                  center: centers[i],
                  radius: nodeRadius,
                  selected: state.selection.contains(i),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _LetterNode extends StatelessWidget {
  const _LetterNode({
    required this.letter,
    required this.center,
    required this.radius,
    required this.selected,
    super.key,
  });

  final String letter;
  final Offset center;
  final double radius;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: center.dx - radius,
      top: center.dy - radius,
      width: radius * 2,
      height: radius * 2,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        scale: selected ? 1.18 : 1.0,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: selected
                  ? AppColors.letterSelectedGradient
                  : AppColors.letterGradient,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: (selected ? AppColors.accent : AppColors.primary)
                    .withValues(alpha: selected ? 0.65 : 0.35),
                blurRadius: selected ? 22 : 10,
                spreadRadius: selected ? 2 : 0,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            letter,
            style: TextStyle(
              fontSize: radius * 0.95,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _ConnectionPainter extends CustomPainter {
  _ConnectionPainter({required this.points, required this.strokeWidth});

  final List<Offset> points;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final Path path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final Offset p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }

    // توهج خارجي.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.accent.withValues(alpha: 0.30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // الخط الأساسي المتدرج.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = const LinearGradient(
          colors: AppColors.letterSelectedGradient,
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_ConnectionPainter oldDelegate) =>
      oldDelegate.points != points;
}
