import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/level.dart';
import '../providers/game_controller.dart';
import 'bouncy_button.dart';
import 'glass_card.dart';

/// شريط التلميحات: كل الأدوات متاحة بلا حدود وبلا قيود.
class HintBar extends ConsumerWidget {
  const HintBar({required this.level, super.key});

  final Level level;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GameController controller =
        ref.read(gameControllerProvider(level).notifier);

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: <Widget>[
        _HintButton(
          icon: Icons.text_fields_rounded,
          label: 'كشف حرف',
          onPressed: () => controller.revealLetter(),
        ),
        _HintButton(
          icon: Icons.wysiwyg_rounded,
          label: 'كشف كلمة',
          onPressed: () => controller.revealWord(),
        ),
        _HintButton(
          icon: Icons.auto_awesome_rounded,
          label: 'كشف الحل',
          onPressed: () => controller.revealSolution(),
        ),
        _HintButton(
          icon: Icons.shuffle_rounded,
          label: 'خلط',
          onPressed: controller.shuffleLetters,
        ),
      ],
    );
  }
}

class _HintButton extends StatelessWidget {
  const _HintButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BouncyButton(
      onPressed: onPressed,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        borderRadius: 18,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 20),
            const SizedBox(width: 6),
            Text(label, style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
      ),
    );
  }
}
