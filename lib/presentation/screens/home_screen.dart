import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/arabic_utils.dart';
import '../../domain/entities/game_stats.dart';
import '../providers/app_providers.dart';
import '../widgets/bouncy_button.dart';
import '../widgets/glass_card.dart';
import '../../core/utils/color_compat.dart';

/// الشاشة الرئيسية.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GameStats stats = ref.watch(statsProvider);
    final int nextLevel =
        (stats.levelsCompleted + 1).clamp(1, AppConstants.totalLevels).toInt();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // الشعار.
                  Container(
                    width: 96,
                    height: 96,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: AppColors.letterGradient,
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.45),
                          blurRadius: 30,
                        ),
                      ],
                    ),
                    child: const Text(
                      'ح',
                      style: TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppConstants.appNameAr,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  Text(
                    AppConstants.appTaglineAr,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 36),
                  BouncyButton(
                    onPressed: () =>
                        context.push(AppRoutes.gamePath(nextLevel)),
                    child: _MenuCard(
                      icon: Icons.play_arrow_rounded,
                      title: 'ابدأ اللعب',
                      subtitle:
                          'المرحلة ${ArabicUtils.toArabicDigits(nextLevel)}',
                      highlighted: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  BouncyButton(
                    onPressed: () => context.push(AppRoutes.levels),
                    child: const _MenuCard(
                      icon: Icons.grid_view_rounded,
                      title: 'المراحل',
                      subtitle: 'اختر أي مرحلة من ١٠٠',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: BouncyButton(
                          onPressed: () =>
                              context.push(AppRoutes.statistics),
                          child: const _MenuCard(
                            icon: Icons.insights_rounded,
                            title: 'الإحصائيات',
                            compact: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: BouncyButton(
                          onPressed: () => context.push(AppRoutes.settings),
                          child: const _MenuCard(
                            icon: Icons.settings_rounded,
                            title: 'الإعدادات',
                            compact: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  BouncyButton(
                    onPressed: () => context.push(AppRoutes.about),
                    child: const _MenuCard(
                      icon: Icons.info_outline_rounded,
                      title: 'حول اللعبة',
                      compact: true,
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

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.icon,
    required this.title,
    this.subtitle,
    this.highlighted = false,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool highlighted;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final Widget content = Row(
      mainAxisAlignment:
          compact ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: highlighted
                ? Colors.white.withValues(alpha: 0.25)
                : AppColors.primary.withValues(alpha: 0.12),
          ),
          child: Icon(
            icon,
            size: 26,
            color: highlighted ? Colors.white : AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: highlighted ? Colors.white : null,
                    ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: highlighted ? Colors.white70 : null,
                      ),
                ),
            ],
          ),
        ),
      ],
    );

    if (highlighted) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: AppColors.letterGradient,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: content,
      );
    }
    return GlassCard(padding: const EdgeInsets.all(16), child: content);
  }
}
