import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/l10n_extension.dart';
import '../../../core/config/providers.dart';
import '../../../core/theme/taskflow_colors.dart';
import '../../../core/utils/color_utils.dart';
import '../../../core/widgets/color_swatch_picker.dart';
import '../board_providers.dart';

/// Card grande de subprojeto — mesma ideia do card de projeto do Dashboard
/// (`dashboard_screen.dart`), só que maior e com fundo colorido em vez de
/// superfície neutra, já que um board pode ter vários subprojetos e a cor
/// ajuda a diferenciá-los rapidamente.
class SubProjectCard extends ConsumerStatefulWidget {
  final SubProjectProgress progress;

  const SubProjectCard({super.key, required this.progress});

  @override
  ConsumerState<SubProjectCard> createState() => _SubProjectCardState();
}

class _SubProjectCardState extends ConsumerState<SubProjectCard> {
  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final board = widget.progress.board;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteProjectConfirmTitle),
        content: Text(l10n.deleteProjectConfirmBody(board.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: TaskFlowColors.priorityUrgent),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(boardRepositoryProvider).deleteBoard(board.id);
    ref.invalidate(boardChildrenProvider(board.parentBoardId!));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final board = widget.progress.board;
    final color = board.color != null ? hexToColor(board.color!) : TaskFlowColors.priorityNormal;

    return SizedBox(
      width: 320,
      height: 180,
      child: Stack(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => context.go('/boards/${board.id}'),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color, Color.lerp(color, Colors.black, 0.25)!],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    board.name,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.percentComplete((widget.progress.ratio * 100).round()),
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: widget.progress.ratio,
                      minHeight: 5,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation(Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: Tooltip(
              message: l10n.deleteProjectTooltip,
              child: IconButton(
                icon: const Icon(Icons.delete_outline, size: 18),
                color: Colors.white,
                visualDensity: VisualDensity.compact,
                onPressed: () => _delete(context, ref),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card fantasma "+ Novo subprojeto" — abre o mesmo diálogo usado pelo botão
/// no cabeçalho do board (ver [showCreateSubProjectDialog]).
class NewSubProjectCard extends ConsumerStatefulWidget {
  final String parentBoardId;

  const NewSubProjectCard({super.key, required this.parentBoardId});

  @override
  ConsumerState<NewSubProjectCard> createState() => _NewSubProjectCardState();
}

class _NewSubProjectCardState extends ConsumerState<NewSubProjectCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = TaskFlowColors.of(context);
    return SizedBox(
      width: 320,
      height: 180,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor: SystemMouseCursors.click,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => showCreateSubProjectDialog(context, ref, widget.parentBoardId),
          child: Container(
            decoration: BoxDecoration(
              color: _hovered ? colors.surfaceHover : colors.surfaceSubtle,
              border: Border.all(color: colors.borderSubtle),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, color: colors.textSecondary, size: 28),
                  const SizedBox(height: 6),
                  Text(context.l10n.newSubProject, style: TextStyle(color: colors.textSecondary)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Diálogo de criação de subprojeto — nome + paleta de cor (mesmos swatches
/// livres usados pelas labels, já que subprojeto também foge do design
/// system monocromático por pedido do usuário).
Future<void> showCreateSubProjectDialog(BuildContext context, WidgetRef ref, String parentBoardId) async {
  final l10n = context.l10n;
  final controller = TextEditingController();
  var selectedColor = presetLabelColors.first;

  final result = await showDialog<String>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(l10n.newSubProject),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(hintText: l10n.subProjectNameHint),
            ),
            const SizedBox(height: 16),
            Text(l10n.selectColor, style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 8),
            ColorSwatchPicker(
              selectedColor: selectedColor,
              onChanged: (hex) => setState(() => selectedColor = hex),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, selectedColor), child: Text(l10n.create)),
        ],
      ),
    ),
  );
  if (result == null || controller.text.trim().isEmpty) return;

  await ref.read(boardRepositoryProvider).createBoard(
        name: controller.text.trim(),
        parentBoardId: parentBoardId,
        color: result,
      );
  ref.invalidate(boardChildrenProvider(parentBoardId));
}
