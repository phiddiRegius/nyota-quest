import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants.dart';
import '../core/supabase_client.dart';
import '../features/auth/login_screen.dart';
import '../features/map/map_screen.dart';
import '../features/explore/explore_screen.dart';
import '../features/quests/quest_list_screen.dart';
import '../features/quests/quest_detail_screen.dart';
import '../features/inventory/inventory_screen.dart';
import '../features/profile/profile_screen.dart';
import 'shell_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppConstants.devMode
        ? '/'
        : (SupabaseClientHelper.isAuthenticated ? '/' : '/login'),
    redirect: (context, state) {
      if (AppConstants.devMode) return null;

      final isLoggedIn = SupabaseClientHelper.isAuthenticated;
      final isLoginRoute = state.matchedLocation == '/login';

      if (!isLoggedIn && !isLoginRoute) return '/login';
      if (isLoggedIn && isLoginRoute) return '/';
      return null;
    },
    routes: [
      // Login (no bottom nav)
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),

      // Main app with bottom navigation shell
      // 3 tabs: Map / Explore / Journey
      ShellRoute(
        builder: (context, state, child) => ShellScreen(child: child),
        routes: [
          // Tab 1: Map (game map with joystick, encounter nodes)
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MapScreen(),
            ),
          ),

          // Tab 2: Explore (quest discovery, category filters, trending)
          GoRoute(
            path: '/explore',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ExploreScreen(),
            ),
          ),

          // Tab 3: Journey (profile, journal, history)
          GoRoute(
            path: '/journey',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),

          // Sub-routes (accessible from any tab)
          GoRoute(
            path: '/quests',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: QuestListScreen(),
            ),
          ),
          GoRoute(
            path: '/quests/:id',
            builder: (context, state) => QuestDetailScreen(
              questId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: '/inventory',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: InventoryScreen(),
            ),
          ),
        ],
      ),
    ],
  );
});
