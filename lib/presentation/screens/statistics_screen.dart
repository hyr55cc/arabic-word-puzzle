import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/arabic_utils.dart';
import '../../domain/entities/game_stats.dart';
import '../providers/app_providers.dart';
import '../widgets/glass_card.dart';
import '../../core/utils/color_compat.dart';

/// شاشة الإحصائيات.
class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GameStats stats = ref.watch(statsProvider);

    final List<(IconData, String, String)> items =
        <(IconData, String, String)>[
      (
        Icons.flag_rounded,
        'المراحل المكتملة',
        '${ArabicUtils.toArabicDigits(stats.levelsCompleted)} من '
            '${ArabicUtils.toArabicDigits(AppConstants.totalLevels)}',
      ),
      (
        Icons.abc_rounded,
        'الكلمات المكتشفة',
        ArabicUtils.toArabicDigits(stats.wordsFound),
      ),
      (
        Icons.star_rounded,
        'الكلمات الإضافية',
        ArabicUtils.toArabicDigits(stats.bonusWordsFound),
      ),
      (
        Icons.timer_rounded,
        'وقت اللعب',
        ArabicUtils.formatDuration(Duration(seconds: stats.secondsPlayed)),
      ),
      (
        Icons.local_fire_department_rounded,
        'أفضل سلسلة',
        ArabicUtils.toArabicDigits(stats.bestStreak),
      ),
      (
        Icons.emoji_events_rounded,
        'مجموع النقاط',
        ArabicUtils.toArabicDigits(stats.totalScore),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('الإحصائيات')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: <Widget>[
                  // ملخص التقدم الدائري.
                  GlassCard(
                    child: Row(
                      children: <Widget>[
                        SizedBox(
                          width: 84,
                          height: 84,
                          child: Stack(
                            fit: StackFit.expand,
                            children: <Widget>[
                              CircularProgressIndicator(
                                value: stats.levelsCompleted /
                                    AppConstants.totalLevels,
                                strokeWidth: 8,
                                backgroundColor: AppColors.primary
                                    .withValues(alpha: 0.15),
                                valueColor:
                                    const AlwaysStoppedAnimation<Color>(
                                  AppColors.secondary,
                                ),
                              ),
                              Center(
                                child: Text(
                                  '${ArabicUtils.toArabicDigits((stats.levelsCompleted * 100 / AppConstants.totalLevels).round())}٪',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'تقدمك في اللعبة',
                                style:
                                    Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'واصل اللعب لاكتشاف كل الكلمات!',
                                style:
                                    Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 260,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: 110,
                      ),
                      itemCount: items.length,
                      itemBuilder: (BuildContext context, int index) {
                        final (IconData, String, String) item = items[index];
                        return GlassCard(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Icon(item.$1,
                                  color: AppColors.primary, size: 28),
                              const SizedBox(height: 6),
                              Text(
                                item.$3,
                                style:
                                    Theme.of(context).textTheme.titleLarge,
                              ),
                              Text(
                                item.$2,
                                style:
                                    Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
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
