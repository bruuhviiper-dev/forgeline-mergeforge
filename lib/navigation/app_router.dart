import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/common/app_state.dart';
import '../data/models/recent_file.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/paywall/paywall_screen.dart';
import '../screens/merge/merge_screen.dart';
import '../screens/split/split_screen.dart';
import '../screens/reorder/reorder_screen.dart';
import '../screens/remove/remove_screen.dart';
import '../screens/result/result_screen.dart';
import '../shared/main_shell.dart';

class _ResultFallback extends StatelessWidget {
  const _ResultFallback();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Done')),
      body: const Center(child: Text('No result available.')),
    );
  }
}

final appRouter = GoRouter(
  initialLocation: '/home',
  redirect: (context, state) {
    final appState = context.read<AppState>();
    if (!appState.onboardingDone &&
        !state.matchedLocation.startsWith('/onboarding')) {
      return '/onboarding';
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/onboarding',
      builder: (_, _) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/paywall',
      builder: (_, _) => const PaywallScreen(),
    ),
    GoRoute(
      path: '/merge',
      builder: (_, _) => const MergeScreen(),
    ),
    GoRoute(
      path: '/split',
      builder: (_, _) => const SplitScreen(),
    ),
    GoRoute(
      path: '/reorder',
      builder: (_, _) => const ReorderScreen(),
    ),
    GoRoute(
      path: '/remove',
      builder: (_, _) => const RemoveScreen(),
    ),
    GoRoute(
      path: '/result',
      builder: (_, state) {
        final extra = state.extra;
        if (extra is! RecentFile) return const _ResultFallback();
        return ResultScreen(result: extra);
      },
    ),
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/home',     builder: (_, _) => const HomeScreen()),
        GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      ],
    ),
  ],
);
