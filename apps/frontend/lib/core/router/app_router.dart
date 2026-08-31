import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/boards/board_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/drawings/drawings_screen.dart';
import '../../features/history/history_screen.dart';
import '../../features/tasks/daily_view_screen.dart';
import '../config/l10n_extension.dart';
import '../widgets/app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/dashboard',
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          final l10n = context.l10n;
          final breadcrumb = switch (state.matchedLocation) {
            '/dashboard' => [l10n.navProjects, l10n.breadcrumbOverview],
            '/daily' => [l10n.navDaily],
            '/history' => [l10n.navHistory],
            '/drawings' => [l10n.navDrawings],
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
          GoRoute(path: '/drawings', builder: (context, state) => const DrawingsScreen()),
          GoRoute(
            path: '/boards/:boardId',
            builder: (context, state) => BoardScreen(boardId: state.pathParameters['boardId']!),
          ),
        ],
      ),
    ],
  );
});
