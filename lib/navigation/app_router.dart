import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:retro_arcade_collection/features/home/presentation/pages/home_page.dart';
import 'package:retro_arcade_collection/features/common/presentation/pages/coming_soon_page.dart';
import 'package:retro_arcade_collection/features/leaderboard/presentation/pages/leaderboard_page.dart';
import 'package:retro_arcade_collection/features/settings/presentation/pages/settings_page.dart';
import 'package:retro_arcade_collection/features/settings/presentation/pages/licenses_page.dart';
import 'package:retro_arcade_collection/features/blocks/blocks_page.dart';
import 'package:retro_arcade_collection/features/retro_tanks/retro_tanks_page.dart';

class AppRouter {
  static const String home = '/';
  static const String tetris = '/tetris';
  static const String tankBattle = '/tank-battle';
  static const String leaderboard = '/leaderboard';
  static const String settings = '/settings';
  static const String licenses = '/licenses';

  static GoRouter get router => _router;

  static final GoRouter _router = GoRouter(
    initialLocation: home,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: home,
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: tetris,
        name: 'tetris',
        builder: (context, state) => const BlocksPage(),
      ),

      GoRoute(
        path: tankBattle,
        name: 'tank-battle',
        builder: (context, state) => const RetroTanksPage(),
      ),
      GoRoute(
        path: leaderboard,
        name: 'leaderboard',
        builder: (context, state) => const LeaderboardPage(),
      ),
      GoRoute(
        path: settings,
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: licenses,
        name: 'licenses',
        builder: (context, state) => const LicensesPage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.uri.toString(),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(home),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );

  static void goHome(BuildContext context) => context.go(home);

  static void goToTetris(BuildContext context) => context.go(tetris);

  static void goToTankBattle(BuildContext context) => context.go(tankBattle);

  static void goToLeaderboard(BuildContext context) => context.go(leaderboard);

  static void goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(home);
    }
  }
}

