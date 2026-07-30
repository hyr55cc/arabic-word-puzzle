import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/color_compat.dart';

/// قصاصات احتفالية أصلية مرسومة يدويًا (بدون مكتبات خارجية).
class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({required this.play, super.key});

  final bool play;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _Particle {
  _Particle(Random r)
      : x = r.nextDouble(),
        speed = 0.25 + r.nextDouble() * 0.5,
        drift = (r.nextDouble() - 0.5) * 0.25,
        size = 5 + r.nextDouble() * 7,
        color = AppColors.confetti[r.nextInt(AppColors.confetti.length)],
        rotationSpeed = (r.nextDouble() - 0.5) * 10,
        delay = r.nextDouble() * 0.5,
        isCircle = r.nextBool();

  final double x;
  final double speed;
  final double drift;
  final double size;
  final Color color;
  final double rotationSpeed;
  final double delay;
  final bool isCircle;
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final Random r = Random();
    _particles = List<_Particle>.generate(90, (_) => _Particle(r));
    if (widget.play) _controller.forward();
  }

  @override
  void didUpdateWidget(covariant ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.play && !oldWidget.play) {
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          if (_controller.value == 0) return const SizedBox.shrink();
          return CustomPaint(
            size: Size.infinite,
            painter: _ConfettiPainter(_particles, _controller.value),
          );
        },
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.particles, this.t);

  final List<_Particle> particles;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint();
    for (final _Particle p in particles) {
      final double local = (t - p.delay).clamp(0.0, 1.0).toDouble();
      if (local <= 0) continue;
      final double y = local * p.speed * 4 * size.height - p.size;
      if (y > size.height) continue;
      final double x =
          (p.x + sin(local * 6) * p.drift) * size.width;
      final double opacity = (1 - local).clamp(0.0, 1.0).toDouble();
      paint.color = p.color.withValues(alpha: opacity);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(local * p.rotationSpeed);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * 0.6,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => oldDelegate.t != t;
}
