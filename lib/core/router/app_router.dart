import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/players/presentation/pages/player_management_page.dart';
import '../widgets/home_shell.dart';

/// A tiny helper that turns a Riverpod stream into something GoRouter's
/// `refreshListenable` can listen to, so the router automatically redirects
/// to Login/Home the instant auth state changes - no manual navigation
/// calls scattered around the app.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen(authStateProvider, (_, __) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRefreshNotifier(ref);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authValue = ref.read(authStateProvider);
      final loggedIn = authValue.value != null;
      final goingToLogin = state.matchedLocation == '/login';

      if (authValue.isLoading) return null; // splash handled by builder below
      if (!loggedIn && !goingToLogin) return '/login';
      if (loggedIn && goingToLogin) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(path: '/', builder: (context, state) => const HomeShell()),
      GoRoute(
        path: '/players',
        builder: (context, state) => const PlayerManagementPage(),
      ),
      // Module 2 adds: /team-generator, /match-setup, /toss
      // Module 3 adds: /live-scoring/:matchId
      // Module 4 adds: /history, /match/:matchId
      // Module 5 adds: /leaderboards, /player/:playerId
    ],
  );
});
