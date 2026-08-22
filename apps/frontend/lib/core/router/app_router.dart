import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_providers.dart';
import '../../features/auth/login_screen.dart';
import '../../features/boards/board_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/history/history_screen.dart';
import '../../features/settings/profile_settings_screen.dart';
import '../../features/tasks/daily_view_screen.dart';
import '../widgets/app_shell.dart';

/// Ponte entre o `AsyncNotifier` de auth (Riverpod) e o `refreshListenable`
/// do GoRouter (que espera um `Listenable` clássico) — reavalia o guard de
/// rota sempre que o estado de sessão muda (login, logout, refresh falho).
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen(authNotifierProvider, (_, __) => notifyListeners());
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: CircularProgressIndicator()));
}

final routerProvider = Provider<GoRouter>((ref) {
  final authRefresh = _AuthRefreshNotifier(ref);
  ref.onDispose(authRefresh.dispose);

  return GoRouter(
    initialLocation: '/dashboard',
    refreshListenable: authRefresh,
    redirect: (context, state) {
      final authAsync = ref.read(authNotifierProvider);
      final loc = state.matchedLocation;

      // Bootstrap ainda tentando o refresh silencioso — evita renderizar (e
      // disparar chamadas de) uma tela protegida antes de saber se há sessão.
      if (authAsync.isLoading) {
        return loc == '/splash' ? null : '/splash';
      }
      final authed = authAsync.valueOrNull != null;
      if (!authed) {
        return loc == '/login' ? null : '/login';
      }
      if (loc == '/login' || loc == '/splash') return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const _SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) {
          final breadcrumb = switch (state.matchedLocation) {
            '/dashboard' => const ['Projetos', 'Visão Geral'],
            '/daily' => const ['Visão Diária'],
            '/history' => const ['Histórico'],
            '/settings/profile' => const ['Perfil'],
            // Board: o nome do projeto já aparece como h1 na própria tela —
            // repetir "TaskFlow" na topbar seria redundante com a sidebar.
            '/boards/:boardId' => const <String>[],
            _ => const <String>[],
          };
          return AppShell(breadcrumb: breadcrumb, child: child);
        },
        routes: [
          GoRoute(path: '/', redirect: (_, __) => '/dashboard'),
          GoRoute(path: '/dashboard', builder: (context, state) => const DashboardScreen()),
          GoRoute(path: '/daily', builder: (context, state) => const DailyViewScreen()),
          GoRoute(path: '/history', builder: (context, state) => const HistoryScreen()),
          GoRoute(path: '/settings/profile', builder: (context, state) => const ProfileSettingsScreen()),
          GoRoute(
            path: '/boards/:boardId',
            builder: (context, state) => BoardScreen(boardId: state.pathParameters['boardId']!),
          ),
        ],
      ),
    ],
  );
});
