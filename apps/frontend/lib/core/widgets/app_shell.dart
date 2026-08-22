import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_providers.dart';
import '../../features/boards/board_members_providers.dart';
import '../../models/board.dart';
import '../../models/board_invite.dart';
import '../../models/user_profile.dart';
import '../config/providers.dart';
import '../theme/taskflow_colors.dart';
import 'app_icon.dart';

const _switcherSize = 40.0;
const _panelWidth = 260.0;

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
  bool _menuOpen = false;
  bool _userMenuOpen = false;
  bool _notificationsOpen = false;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final boardsAsync = ref.watch(boardsListProvider);
    final user = ref.watch(authNotifierProvider).valueOrNull?.user;
    final invitesCount = ref.watch(myInvitesProvider).valueOrNull?.length ?? 0;

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Container(
                height: 72,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: TaskFlowColors.borderSubtle)),
                ),
                child: Row(
                  children: [
                    _SwitcherButton(
                      open: _menuOpen,
                      onTap: () => setState(() => _menuOpen = !_menuOpen),
                    ),
                    const SizedBox(width: 14),
                    Image.asset('assets/logo_taskflow.png', width: 34, height: 34),
                    const SizedBox(width: 20),
                    for (var i = 0; i < widget.breadcrumb.length; i++) ...[
                      if (i > 0) const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('/')),
                      Text(
                        widget.breadcrumb[i],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: i == widget.breadcrumb.length - 1 ? FontWeight.bold : FontWeight.normal,
                          color: i == widget.breadcrumb.length - 1
                              ? TaskFlowColors.textPrimary
                              : TaskFlowColors.textSecondary,
                        ),
                      ),
                    ],
                    const Spacer(),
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
                    _NotificationBellButton(
                      count: invitesCount,
                      open: _notificationsOpen,
                      onTap: () => setState(() {
                        _notificationsOpen = !_notificationsOpen;
                        _userMenuOpen = false;
                      }),
                    ),
                    const SizedBox(width: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(19),
                      onTap: () => setState(() {
                        _userMenuOpen = !_userMenuOpen;
                        _notificationsOpen = false;
                      }),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(color: Color(0xFFDEDEDE), shape: BoxShape.circle),
                        child: const Center(child: AppIcon('avatar', size: 25)),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: widget.child),
            ],
          ),
          // Barreira transparente para fechar qualquer painel aberto ao
          // clicar fora dele.
          if (_menuOpen || _userMenuOpen || _notificationsOpen)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() {
                  _menuOpen = false;
                  _userMenuOpen = false;
                  _notificationsOpen = false;
                }),
                child: Container(color: Colors.transparent),
              ),
            ),
          // Painel tipo "carrossel/card" (estilo app switcher) que substitui a
          // sidebar fixa — aparece ancorado abaixo do botão ao clicar nele.
          AnimatedPositioned(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            top: _menuOpen ? 64 : 54,
            left: 20,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: _menuOpen ? 1 : 0,
              child: IgnorePointer(
                ignoring: !_menuOpen,
                child: _SwitcherPanel(
                  location: location,
                  boardsAsync: boardsAsync,
                  onNavigate: (route) {
                    setState(() => _menuOpen = false);
                    context.go(route);
                  },
                ),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            top: _notificationsOpen ? 64 : 54,
            right: 78,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: _notificationsOpen ? 1 : 0,
              child: IgnorePointer(
                ignoring: !_notificationsOpen,
                child: _NotificationsPanel(
                  onClose: () => setState(() => _notificationsOpen = false),
                ),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            top: _userMenuOpen ? 64 : 54,
            right: 20,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: _userMenuOpen ? 1 : 0,
              child: IgnorePointer(
                ignoring: !_userMenuOpen,
                child: _UserMenuPanel(
                  user: user,
                  onEditProfile: () {
                    setState(() => _userMenuOpen = false);
                    context.go('/settings/profile');
                  },
                  onLogout: () {
                    setState(() => _userMenuOpen = false);
                    ref.read(authNotifierProvider.notifier).logout();
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserMenuPanel extends StatelessWidget {
  final UserProfile? user;
  final VoidCallback onEditProfile;
  final VoidCallback onLogout;

  const _UserMenuPanel({required this.user, required this.onEditProfile, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 220,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: TaskFlowColors.surfaceCard,
          border: Border.all(color: TaskFlowColors.borderSubtle),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(user?.name ?? '', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
            const SizedBox(height: 2),
            Text(user?.email ?? '', style: const TextStyle(fontSize: 12, color: TaskFlowColors.textSecondary)),
            const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),
            InkWell(
              borderRadius: BorderRadius.circular(9),
              onTap: onEditProfile,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Editar perfil', style: TextStyle(fontSize: 14)),
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(9),
              onTap: onLogout,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Sair', style: TextStyle(fontSize: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwitcherButton extends StatelessWidget {
  final bool open;
  final VoidCallback onTap;

  const _SwitcherButton({required this.open, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Menu',
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: Container(
          width: _switcherSize,
          height: _switcherSize,
          decoration: BoxDecoration(
            color: open ? TaskFlowColors.surfaceHover : TaskFlowColors.surfaceSubtle,
            border: Border.all(color: TaskFlowColors.borderSubtle),
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Icon(Icons.apps_rounded, size: 21, color: TaskFlowColors.textSecondary),
        ),
      ),
    );
  }
}

class _SwitcherPanel extends StatelessWidget {
  final String location;
  final AsyncValue<List<Board>> boardsAsync;
  final ValueChanged<String> onNavigate;

  const _SwitcherPanel({required this.location, required this.boardsAsync, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: _panelWidth,
        constraints: const BoxConstraints(maxHeight: 460),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: TaskFlowColors.surfaceCard,
          border: Border.all(color: TaskFlowColors.borderSubtle),
          borderRadius: BorderRadius.circular(14),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _NavItem(icon: 'daily', label: 'Visão Diária', route: '/daily', active: location.startsWith('/daily'), onTap: onNavigate),
              _NavItem(
                  icon: 'projects',
                  label: 'Projetos',
                  route: '/dashboard',
                  active: location == '/dashboard' || location == '/',
                  onTap: onNavigate),
              _NavItem(icon: 'history', label: 'Histórico', route: '/history', active: location.startsWith('/history'), onTap: onNavigate),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Divider(height: 1),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Text('Projetos', style: TextStyle(fontSize: 11, color: TaskFlowColors.textSecondary.withValues(alpha: 0.9))),
              ),
              boardsAsync.when(
                data: (boards) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: boards
                      .map((b) => _ProjectPill(
                            label: b.name,
                            active: location == '/boards/${b.id}',
                            onTap: () => onNavigate('/boards/${b.id}'),
                          ))
                      .toList(),
                ),
                loading: () => const Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))),
                ),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ],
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
  final ValueChanged<String> onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: () => onTap(route),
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

/// Sininho de notificações no topbar — hoje só mostra convites pendentes,
/// mas fica no topbar (não escondido dentro do menu lateral) justamente
/// para servir de ponto único de notificações no app conforme o app for
/// ganhando outros tipos no futuro.
class _NotificationBellButton extends StatelessWidget {
  final int count;
  final bool open;
  final VoidCallback onTap;

  const _NotificationBellButton({required this.count, required this.open, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Notificações',
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: open ? TaskFlowColors.surfaceHover : TaskFlowColors.surfaceSubtle,
            border: Border.all(color: TaskFlowColors.borderSubtle),
            shape: BoxShape.circle,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Center(child: Icon(Icons.notifications_outlined, size: 20, color: TaskFlowColors.textSecondary)),
              if (count > 0)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(color: TaskFlowColors.priorityUrgent, borderRadius: BorderRadius.circular(9)),
                    child: Text('$count', style: const TextStyle(fontSize: 10, color: Colors.white)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationsPanel extends ConsumerWidget {
  final VoidCallback onClose;

  const _NotificationsPanel({required this.onClose});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invitesAsync = ref.watch(myInvitesProvider);

    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 340,
        constraints: const BoxConstraints(maxHeight: 420),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: TaskFlowColors.surfaceCard,
          border: Border.all(color: TaskFlowColors.borderSubtle),
          borderRadius: BorderRadius.circular(14),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Notificações', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
              const SizedBox(height: 12),
              invitesAsync.when(
                data: (invites) => invites.isEmpty
                    ? const Text('Nenhuma notificação por aqui.', style: TextStyle(color: TaskFlowColors.textSecondary))
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: invites.map((i) => _InviteRow(invite: i)).toList(),
                      ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Erro: $e'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InviteRow extends ConsumerWidget {
  final BoardInvite invite;

  const _InviteRow({required this.invite});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(invite.board.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                Text(
                  'Convite de ${invite.invitedBy.name} — ${_roleLabels[invite.role] ?? invite.role}',
                  style: const TextStyle(fontSize: 12, color: TaskFlowColors.textSecondary),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(inviteRepositoryProvider).decline(invite.id);
              ref.invalidate(myInvitesProvider);
            },
            child: const Text('Recusar'),
          ),
          FilledButton(
            onPressed: () async {
              await ref.read(inviteRepositoryProvider).accept(invite.id);
              ref.invalidate(myInvitesProvider);
              ref.invalidate(boardsListProvider);
            },
            style: FilledButton.styleFrom(backgroundColor: TaskFlowColors.btnPrimaryBg),
            child: const Text('Aceitar'),
          ),
        ],
      ),
    );
  }
}

const _roleLabels = {'owner': 'Dono', 'editor': 'Editor', 'viewer': 'Leitor'};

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
