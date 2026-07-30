import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../providers/game_controller.dart';
import '../../core/utils/color_compat.dart';

/// شبكة الكلمات المطلوبة: صناديق حروف تنكشف بحركة جميلة عند إيجاد الكلمة.
class WordGrid extends StatelessWidget {
  const WordGrid({required this.state, super.key});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final List<String> words = List<String>.of(state.level.words)
      ..sort((String a, String b) {
        final int byLength = a.length.compareTo(b.length);
        return byLength != 0 ? byLength : a.compareTo(b);
      });

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int longest = words.fold<int>(
          2,
          (int m, String w) => w.length > m ? w.length : m,
        );
        // حجم صندوق الحرف بحسب العرض المتاح وأطول كلمة.
        final double cell = (constraints.maxWidth / (longest + 1.5))
            .clamp(26.0, 46.0)
            .toDouble();

        return SingleChildScrollView(
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 10,
            children: <Widget>[
              for (final String word in words)
                _WordRow(
                  word: word,
                  found: state.foundWords.contains(word),
                  revealed: state.revealedLetters[word] ?? const <int>{},
                  cell: cell,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _WordRow extends StatelessWidget {
  const _WordRow({
    required this.word,
    required this.found,
    required this.revealed,
    required this.cell,
  });

  final String word;
  final bool found;
  final Set<int> revealed;
  final double cell;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.rtl,
      children: <Widget>[
        for (int i = 0; i < word.length; i++)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 3),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutBack,
              width: cell,
              height: cell,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(cell * 0.28),
                gradient: found
                    ? const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          AppColors.success,
                          Color(0xFF1E9E5A),
                        ],
                      )
                    : null,
                color: found
                    ? null
                    : (isDark ? Colors.white : AppColors.primary)
                        .withValues(alpha: isDark ? 0.10 : 0.10),
                border: Border.all(
                  color: found
                      ? Colors.transparent
                      : Colors.white.withValues(alpha: 0.35),
                ),
                boxShadow: found
                    ? <BoxShadow>[
                        BoxShadow(
                          color:
                              AppColors.success.withValues(alpha: 0.4),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                transitionBuilder:
                    (Widget child, Animation<double> animation) =>
                        ScaleTransition(scale: animation, child: child),
                child: (found || revealed.contains(i))
                    ? Text(
                        word[i],
                        key: ValueKey<String>('l$i${word[i]}$found'),
                        style: TextStyle(
                          fontSize: cell * 0.55,
                          fontWeight: FontWeight.w800,
                          height: 1,
                          color: found
                              ? Colors.white
                              : Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.color,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
      ],
    );
  }
}
