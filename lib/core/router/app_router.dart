import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/screens/about_screen.dart';
import '../../presentation/screens/game_screen.dart';
import '../../presentation/screens/home_screen.dart';
import '../../presentation/screens/level_select_screen.dart';
import '../../presentation/screens/settings_screen.dart';
import '../../presentation/screens/splash_screen.dart';
import '../../presentation/screens/statistics_screen.dart';

/// مسارات التطبيق.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
  static const String levels = '/levels';
  static const String game = '/game/:id';
  static const String settings = '/settings';
  static const String statistics = '/statistics';
  static const String about = '/about';

  static String gamePath(int levelId) => '/game/$levelId';
}

/// انتقال صفحات ناعم (تلاشي + انزلاق خفيف).
CustomTransitionPage<void> _page(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 320),
    transitionsBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      final CurvedAnimation curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.splash,
      pageBuilder: (BuildContext context, GoRouterState state) =>
          _page(state, const SplashScreen()),
    ),
    GoRoute(
      path: AppRoutes.home,
      pageBuilder: (BuildContext context, GoRouterState state) =>
          _page(state, const HomeScreen()),
    ),
    GoRoute(
      path: AppRoutes.levels,
      pageBuilder: (BuildContext context, GoRouterState state) =>
          _page(state, const LevelSelectScreen()),
    ),
    GoRoute(
      path: AppRoutes.game,
      pageBuilder: (BuildContext context, GoRouterState state) {
        final int id =
            int.tryParse(state.pathParameters['id'] ?? '1') ?? 1;
        return _page(state, GameScreen(levelId: id));
      },
    ),
    GoRoute(
      path: AppRoutes.settings,
      pageBuilder: (BuildContext context, GoRouterState state) =>
          _page(state, const SettingsScreen()),
    ),
    GoRoute(
      path: AppRoutes.statistics,
      pageBuilder: (BuildContext context, GoRouterState state) =>
          _page(state, const StatisticsScreen()),
    ),
    GoRoute(
      path: AppRoutes.about,
      pageBuilder: (BuildContext context, GoRouterState state) =>
          _page(state, const AboutScreen()),
    ),
  ],
);
