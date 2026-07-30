import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/arabic_utils.dart';
import '../../domain/entities/level.dart';
import '../../domain/entities/level_progress.dart';
import '../providers/app_providers.dart';
import '../widgets/bouncy_button.dart';
import '../widgets/stars_row.dart';
import '../../core/utils/color_compat.dart';

/// شاشة اختيار المراحل: كل المراحل مفتوحة دائمًا.
class LevelSelectScreen extends ConsumerWidget {
  const LevelSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Level>> levelsAsync = ref.watch(levelsProvider);
    final Map<int, LevelProgress> progress = ref.watch(progressProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('المراحل')),
      body: SafeArea(
        child: levelsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object e, StackTrace st) => Center(
            child: Text(
              'تعذر تحميل المراحل',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          data: (List<Level> levels) => LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final int columns =
                  (constraints.maxWidth / 110).floor().clamp(3, 8).toInt();
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: levels.length,
                itemBuilder: (BuildContext context, int index) {
                  final Level level = levels[index];
                  final LevelProgress p =
                      progress[level.id] ?? LevelProgress(levelId: level.id);
                  return _LevelTile(level: level, progress: p);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({required this.level, required this.progress});

  final Level level;
  final LevelProgress progress;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool done = progress.completed;
    final bool started = !done && progress.foundWords.isNotEmpty;

    return BouncyButton(
      onPressed: () => context.push(AppRoutes.gamePath(level.id)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: done
              ? const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: <Color>[AppColors.secondary, Color(0xFF00997F)],
                )
              : started
                  ? const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: AppColors.letterGradient,
                    )
                  : null,
          color: done || started
              ? null
              : (isDark ? Colors.white : AppColors.primary)
                  .withValues(alpha: isDark ? 0.08 : 0.08),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
          ),
          boxShadow: done
              ? <BoxShadow>[
                  BoxShadow(
                    color: AppColors.secondary.withValues(alpha: 0.35),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              ArabicUtils.toArabicDigits(level.id),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: done || started
                    ? Colors.white
                    : Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(height: 2),
            if (done)
              StarsRow(stars: progress.stars, size: 15)
            else
              Text(
                '${ArabicUtils.toArabicDigits(level.wordCount)} كلمات',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: started
                      ? Colors.white70
                      : Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
