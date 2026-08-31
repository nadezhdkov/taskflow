import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/board.dart';
import '../config/app_preferences.dart';
import '../config/l10n_extension.dart';
import '../config/providers.dart';
import '../theme/taskflow_colors.dart';
import 'app_icon.dart';

const _switcherSize = 40.0;
const _panelWidth = 260.0;

final boardsListProvider = FutureProvider<List<Board>>((ref) {
  return ref.watch(boardRepositoryProvider).getBoards();
});

/// Widgets embutidos via iframe (ver `DrawingCanvas`) são elementos DOM reais
/// e "comem" cliques por baixo de qualquer overlay Flutter — nenhum Z-order
/// de widget normal os bloqueia. Telas assim observam este provider e
/// desligam `pointer-events` no próprio elemento HTML enquanto um menu/painel
/// do shell estiver aberto por cima.
final shellOverlayOpenProvider = StateProvider<bool>((ref) => false);

class AppShell extends ConsumerStatefulWidget {
  final Widget child;
  final List<String> breadcrumb;

  const AppShell({super.key, required this.child, required this.breadcrumb});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  bool _menuOpen = false;
  bool _settingsOpen = false;

  void _setMenuOpen(bool open) {
    setState(() {
      _menuOpen = open;
      if (!open) _settingsOpen = false;
    });
    ref.read(shellOverlayOpenProvider.notifier).state = open;
  }

  void _toggleSettings() => setState(() => _settingsOpen = !_settingsOpen);

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final boardsAsync = ref.watch(boardsListProvider);
    final colors = TaskFlowColors.of(context);

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Container(
                height: 72,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: colors.borderSubtle)),
                ),
                child: Row(
                  children: [
                    _SwitcherButton(
                      open: _menuOpen,
                      onTap: () => _setMenuOpen(!_menuOpen),
                    ),
                    const SizedBox(width: 14),
                    Tooltip(
                      message: context.l10n.goToProjects,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => context.go('/dashboard'),
                        child: Image.asset(
                          Theme.of(context).brightness == Brightness.dark
                              ? 'assets/logo_dark.png'
                              : 'assets/logo_light.png',
                          width: 34,
                          height: 34,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    for (var i = 0; i < widget.breadcrumb.length; i++) ...[
                      if (i > 0) const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('/')),
                      Text(
                        widget.breadcrumb[i],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: i == widget.breadcrumb.length - 1 ? FontWeight.bold : FontWeight.normal,
                          color: i == widget.breadcrumb.length - 1 ? colors.textPrimary : colors.textSecondary,
                        ),
                      ),
                    ],
                    const Spacer(),
                    Container(
                      height: 40,
                      width: 220,
                      padding: const EdgeInsets.symmetric(horizontal: 11),
                      decoration: BoxDecoration(
                        border: Border.all(color: colors.borderSubtle),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          AppIcon('search', size: 18, color: colors.textSecondary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              decoration: InputDecoration(
                                hintText: context.l10n.search,
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: colors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Ctrl+K',
                              style: TextStyle(fontSize: 11, color: colors.textSecondary),
                            ),
                          ),
                        ],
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
          if (_menuOpen)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _setMenuOpen(false),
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
                  settingsOpen: _settingsOpen,
                  onToggleSettings: _toggleSettings,
                  onNavigate: (route) {
                    _setMenuOpen(false);
                    context.go(route);
                  },
                ),
              ),
            ),
          ),
          // Flyout lateral de Configurações (tema/idioma), ancorado ao lado do
          // painel switcher — nunca abre como página própria, só um submenu
          // aninhado, no estilo do menu de conta do Trello.
          if (_menuOpen)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              top: _menuOpen ? 64 : 54,
              left: 20 + _panelWidth + 8,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 160),
                opacity: _settingsOpen ? 1 : 0,
                child: IgnorePointer(
                  ignoring: !_settingsOpen,
                  child: const _SettingsFlyout(),
                ),
              ),
            ),
        ],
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
    final colors = TaskFlowColors.of(context);
    return Tooltip(
      message: context.l10n.menu,
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: Container(
          width: _switcherSize,
          height: _switcherSize,
          decoration: BoxDecoration(
            color: open ? colors.surfaceHover : colors.surfaceSubtle,
            border: Border.all(color: colors.borderSubtle),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(Icons.apps_rounded, size: 21, color: colors.textSecondary),
        ),
      ),
    );
  }
}

class _SwitcherPanel extends StatelessWidget {
  final String location;
  final AsyncValue<List<Board>> boardsAsync;
  final bool settingsOpen;
  final VoidCallback onToggleSettings;
  final ValueChanged<String> onNavigate;

  const _SwitcherPanel({
    required this.location,
    required this.boardsAsync,
    required this.settingsOpen,
    required this.onToggleSettings,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TaskFlowColors.of(context);
    final l10n = context.l10n;
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: _panelWidth,
        constraints: const BoxConstraints(maxHeight: 460),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colors.surfaceCard,
          border: Border.all(color: colors.borderSubtle),
          borderRadius: BorderRadius.circular(14),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _NavItem(icon: 'daily', label: l10n.navDaily, active: location.startsWith('/daily'), onTap: () => onNavigate('/daily')),
              _NavItem(
                  icon: 'projects',
                  label: l10n.navProjects,
                  active: location == '/dashboard' || location == '/',
                  onTap: () => onNavigate('/dashboard')),
              _NavItem(icon: 'history', label: l10n.navHistory, active: location.startsWith('/history'), onTap: () => onNavigate('/history')),
              _NavItem(icon: 'drawings', label: l10n.navDrawings, active: location.startsWith('/drawings'), onTap: () => onNavigate('/drawings')),
              _NavItem(
                icon: 'settings',
                label: l10n.navSettings,
                active: settingsOpen,
                onTap: onToggleSettings,
                showChevron: true,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Divider(height: 1, color: colors.borderSubtle),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Text(l10n.navProjects,
                    style: TextStyle(fontSize: 11, color: colors.textSecondary.withValues(alpha: 0.9))),
              ),
              boardsAsync.when(
                data: (boards) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: boards
                      .map((b) => _ProjectPill(
                            board: b,
                            active: location == '/boards/${b.id}',
                            onTap: () => onNavigate('/boards/${b.id}'),
                            onDeleted: () {
                              if (location == '/boards/${b.id}') onNavigate('/dashboard');
                            },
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
  final bool active;
  final VoidCallback onTap;
  final bool showChevron;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.showChevron = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TaskFlowColors.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: active ? colors.surfaceHover : null,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          children: [
            AppIcon(icon, size: 22),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
            if (showChevron) Icon(Icons.chevron_right, size: 18, color: colors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _ProjectPill extends ConsumerStatefulWidget {
  final Board board;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback onDeleted;

  const _ProjectPill({required this.board, required this.active, required this.onTap, required this.onDeleted});

  @override
  ConsumerState<_ProjectPill> createState() => _ProjectPillState();
}

class _ProjectPillState extends ConsumerState<_ProjectPill> {
  bool _confirmingDelete = false;

  Future<void> _confirmDelete() async {
    await ref.read(boardRepositoryProvider).deleteBoard(widget.board.id);
    ref.invalidate(boardsListProvider);
    widget.onDeleted();
  }

  @override
  Widget build(BuildContext context) {
    final colors = TaskFlowColors.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        color: widget.active ? colors.surfaceHover : null,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(9),
              onTap: _confirmingDelete ? null : widget.onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Text(
                  widget.board.name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: widget.active ? colors.textPrimary : colors.textSecondary,
                    fontWeight: widget.active ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),
              ),
            ),
          ),
          if (_confirmingDelete) ...[
            Tooltip(
              message: context.l10n.cancel,
              child: IconButton(
                icon: const Icon(Icons.close, size: 16),
                visualDensity: VisualDensity.compact,
                color: colors.textSecondary,
                onPressed: () => setState(() => _confirmingDelete = false),
              ),
            ),
            Tooltip(
              message: context.l10n.confirmDelete,
              child: IconButton(
                icon: const Icon(Icons.check, size: 16),
                visualDensity: VisualDensity.compact,
                color: TaskFlowColors.priorityUrgent,
                onPressed: _confirmDelete,
              ),
            ),
          ] else
            Tooltip(
              message: context.l10n.deleteProject,
              child: IconButton(
                icon: const Icon(Icons.delete_outline, size: 16),
                visualDensity: VisualDensity.compact,
                color: colors.textSecondary,
                onPressed: () => setState(() => _confirmingDelete = true),
              ),
            ),
        ],
      ),
    );
  }
}

/// Submenu de Configurações (tema + idioma) — ancorado ao lado do painel
/// switcher em vez de abrir uma página própria, no mesmo espírito do
/// flyout "Theme" do menu de conta do Trello.
class _SettingsFlyout extends ConsumerWidget {
  const _SettingsFlyout();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = TaskFlowColors.of(context);
    final l10n = context.l10n;
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 220,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: colors.surfaceCard,
          border: Border.all(color: colors.borderSubtle),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _FlyoutSectionLabel(l10n.themeSection),
            _FlyoutRadioRow<ThemeMode>(
              value: ThemeMode.light,
              groupValue: themeMode,
              label: l10n.themeLight,
              onTap: () => ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light),
            ),
            _FlyoutRadioRow<ThemeMode>(
              value: ThemeMode.dark,
              groupValue: themeMode,
              label: l10n.themeDark,
              onTap: () => ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark),
            ),
            _FlyoutRadioRow<ThemeMode>(
              value: ThemeMode.system,
              groupValue: themeMode,
              label: l10n.themeSystem,
              onTap: () => ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.system),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Divider(height: 1, color: colors.borderSubtle),
            ),
            _FlyoutSectionLabel(l10n.languageSection),
            _FlyoutRadioRow<Locale>(
              value: const Locale('pt', 'BR'),
              groupValue: locale,
              label: l10n.languagePtBr,
              onTap: () => ref.read(localeProvider.notifier).setLocale(const Locale('pt', 'BR')),
            ),
            _FlyoutRadioRow<Locale>(
              value: const Locale('en', 'US'),
              groupValue: locale,
              label: l10n.languageEnUs,
              onTap: () => ref.read(localeProvider.notifier).setLocale(const Locale('en', 'US')),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlyoutSectionLabel extends StatelessWidget {
  final String label;

  const _FlyoutSectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    final colors = TaskFlowColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: colors.textSecondary),
      ),
    );
  }
}

class _FlyoutRadioRow<T> extends StatelessWidget {
  final T value;
  final T groupValue;
  final String label;
  final VoidCallback onTap;

  const _FlyoutRadioRow({
    required this.value,
    required this.groupValue,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TaskFlowColors.of(context);
    final selected = value == groupValue;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              size: 18,
              color: selected ? colors.textPrimary : colors.textSecondary,
            ),
            const SizedBox(width: 10),
            Text(label, style: TextStyle(fontSize: 14, color: colors.textPrimary)),
          ],
        ),
      ),
    );
  }
}
