import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/board.dart';
import '../config/providers.dart';
import '../theme/taskflow_colors.dart';
import 'app_icon.dart';

const sidebarWidth = 240.0; // corrige divergência #2 (220px no protótipo)
const _toggleSize = 32.0;

final boardsListProvider = FutureProvider<List<Board>>((ref) {
  return ref.watch(boardRepositoryProvider).getBoards();
});

class AppShell extends ConsumerStatefulWidget {
  final Widget child;
  final List<String> breadcrumb;

  const AppShell({super.key, required this.child, required this.breadcrumb});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final boardsAsync = ref.watch(boardsListProvider);

    return Scaffold(
      body: Stack(
        children: [
          Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOut,
                width: _collapsed ? 0 : sidebarWidth,
                clipBehavior: Clip.hardEdge,
                decoration: const BoxDecoration(
                  color: TaskFlowColors.surfaceBackground,
                  border: Border(right: BorderSide(color: TaskFlowColors.borderSubtle)),
                ),
                child: OverflowBox(
                  minWidth: sidebarWidth,
                  maxWidth: sidebarWidth,
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: sidebarWidth,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 25),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 42),
                            child: Row(
                              children: [
                                Image.asset('assets/logo_taskflow.png', width: 44, height: 44),
                                const SizedBox(width: 10),
                                const Text('TaskFlow', style: TextStyle(fontSize: 23, letterSpacing: -0.7)),
                              ],
                            ),
                          ),
                          _NavItem(
                              icon: 'daily',
                              label: 'Visão Diária',
                              route: '/daily',
                              active: location.startsWith('/daily')),
                          _NavItem(
                              icon: 'projects',
                              label: 'Projetos',
                              route: '/dashboard',
                              active: location == '/dashboard' || location == '/'),
                          _NavItem(
                              icon: 'history',
                              label: 'Histórico',
                              route: '/history',
                              active: location.startsWith('/history')),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: boardsAsync.when(
                              data: (boards) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: boards
                                    .map((b) => _ProjectPill(
                                          label: b.name,
                                          active: location == '/boards/${b.id}',
                                          onTap: () => context.go('/boards/${b.id}'),
                                        ))
                                    .toList(),
                              ),
                              loading: () => const SizedBox.shrink(),
                              error: (_, __) => const SizedBox.shrink(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 72,
                      padding: EdgeInsets.only(left: _collapsed ? 28 + _toggleSize + 10 : 28, right: 28),
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: TaskFlowColors.borderSubtle)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              for (var i = 0; i < widget.breadcrumb.length; i++) ...[
                                if (i > 0)
                                  const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('/')),
                                Text(
                                  widget.breadcrumb[i],
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight:
                                        i == widget.breadcrumb.length - 1 ? FontWeight.bold : FontWeight.normal,
                                    color: i == widget.breadcrumb.length - 1
                                        ? TaskFlowColors.textPrimary
                                        : TaskFlowColors.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Row(
                            children: [
                              Container(
                                height: 40,
                                width: 220,
                                padding: const EdgeInsets.symmetric(horizontal: 11),
                                decoration: BoxDecoration(
                                  border: Border.all(color: TaskFlowColors.borderSubtle),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    const AppIcon('search', size: 18, color: TaskFlowColors.textSecondary),
                                    const SizedBox(width: 8),
                                    const Expanded(
                                      child: TextField(
                                        decoration: InputDecoration(
                                          hintText: 'Buscar',
                                          border: InputBorder.none,
                                          isDense: true,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: TaskFlowColors.surfaceSubtle,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'Ctrl+K',
                                        style: TextStyle(fontSize: 11, color: TaskFlowColors.textSecondary),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 38,
                                height: 38,
                                decoration: const BoxDecoration(color: Color(0xFFDEDEDE), shape: BoxShape.circle),
                                child: const Center(child: AppIcon('avatar', size: 25)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(child: widget.child),
                  ],
                ),
              ),
            ],
          ),
          // Botão de retrair/expandir a sidebar — sempre visível no canto
          // superior esquerdo, ancorado à borda da sidebar quando expandida.
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            top: 21,
            left: _collapsed ? 14 : sidebarWidth - _toggleSize - 14,
            child: _SidebarToggleButton(
              collapsed: _collapsed,
              onTap: () => setState(() => _collapsed = !_collapsed),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarToggleButton extends StatelessWidget {
  final bool collapsed;
  final VoidCallback onTap;

  const _SidebarToggleButton({required this.collapsed, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: collapsed ? 'Expandir menu' : 'Recolher menu',
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          width: _toggleSize,
          height: _toggleSize,
          decoration: BoxDecoration(
            color: TaskFlowColors.surfaceCard,
            border: Border.all(color: TaskFlowColors.borderSubtle),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            collapsed ? Icons.chevron_right : Icons.chevron_left,
            size: 20,
            color: TaskFlowColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String icon;
  final String label;
  final String route;
  final bool active;

  const _NavItem({required this.icon, required this.label, required this.route, required this.active});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: () => context.go(route),
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: active ? TaskFlowColors.surfaceHover : null,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          children: [
            AppIcon(icon, size: 22),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

class _ProjectPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ProjectPill({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? TaskFlowColors.surfaceHover : null,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: active ? TaskFlowColors.textPrimary : TaskFlowColors.textSecondary,
            fontWeight: active ? FontWeight.w500 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
