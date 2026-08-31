import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/l10n_extension.dart';
import '../../core/theme/taskflow_colors.dart';
import 'board_providers.dart';
import 'widgets/add_column_slot.dart';
import 'widgets/kanban_column.dart';
import 'widgets/sub_project_card.dart';
import 'widgets/task_trash_drop_target.dart';

class BoardScreen extends ConsumerStatefulWidget {
  final String boardId;

  const BoardScreen({super.key, required this.boardId});

  @override
  ConsumerState<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends ConsumerState<BoardScreen> {
  final _hScrollController = ScrollController();

  @override
  void dispose() {
    _hScrollController.dispose();
    super.dispose();
  }

  // Roda do mouse é vertical por padrão — sem isso, quem não tem trackpad
  // (que já manda deltaX com Shift) não conseguia rolar a lista de colunas
  // na horizontal. Registra no `pointerSignalResolver` (mesmo mecanismo que
  // um `Scrollable` usa) para que, se o ponteiro estiver sobre a lista de
  // tarefas de uma coluna (scroll vertical próprio), aquele scroll vertical
  // sempre tem prioridade — isso só entra quando não há nada vertical para
  // rolar ali embaixo do cursor.
  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_hScrollController.hasClients) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (event) {
      final e = event as PointerScrollEvent;
      final position = _hScrollController.position;
      final target = (position.pixels + e.scrollDelta.dy).clamp(0.0, position.maxScrollExtent);
      _hScrollController.jumpTo(target);
    });
  }

  Widget _buildColumnsView(BuildContext context, BoardState state) {
    final boardId = widget.boardId;
    return Stack(
      children: [
        Listener(
          onPointerSignal: _handlePointerSignal,
          child: Scrollbar(
            controller: _hScrollController,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _hScrollController,
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ColumnDropZone(boardId: boardId, after: state.columns.isEmpty ? null : state.columns.first),
                  for (var i = 0; i < state.columns.length; i++) ...[
                    KanbanColumn(
                      boardId: boardId,
                      column: state.columns[i],
                      tasks: state.tasksFor(state.columns[i].id),
                    ),
                    ColumnDropZone(
                      boardId: boardId,
                      before: state.columns[i],
                      after: i + 1 < state.columns.length ? state.columns[i + 1] : null,
                    ),
                  ],
                  AddColumnSlot(boardId: boardId),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 24,
          left: 0,
          right: 0,
          child: Center(child: TaskTrashDropTarget(boardId: boardId)),
        ),
      ],
    );
  }

  Widget _buildSubProjectPicker(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(subProjectsProgressProvider(widget.boardId));
    return progressAsync.when(
      data: (progressList) => SingleChildScrollView(
        child: Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final progress in progressList) SubProjectCard(progress: progress),
            NewSubProjectCard(parentBoardId: widget.boardId),
          ],
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text(context.l10n.errorLabel(e.toString())),
    );
  }

  @override
  Widget build(BuildContext context) {
    final boardAsync = ref.watch(boardProvider(widget.boardId));
    final childrenAsync = ref.watch(boardChildrenProvider(widget.boardId));
    final boardId = widget.boardId;
    final colors = TaskFlowColors.of(context);

    return boardAsync.when(
      data: (state) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  tooltip: context.l10n.backToProjects,
                  color: colors.textSecondary,
                  onPressed: () {
                    final parentBoardId = state.board.parentBoardId;
                    context.go(parentBoardId != null ? '/boards/$parentBoardId' : '/dashboard');
                  },
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(state.board.name, style: const TextStyle(fontSize: 29)),
                      if (state.board.description != null)
                        Text(state.board.description!, style: TextStyle(color: colors.textSecondary)),
                    ],
                  ),
                ),
                Tooltip(
                  message: context.l10n.addSubProjectTooltip,
                  child: OutlinedButton.icon(
                    onPressed: () => showCreateSubProjectDialog(context, ref, boardId),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(context.l10n.newSubProject),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            Expanded(
              child: childrenAsync.when(
                data: (children) => children.isEmpty
                    ? _buildColumnsView(context, state)
                    : _buildSubProjectPicker(context, ref),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text(context.l10n.errorLabel(e.toString())),
              ),
            ),
          ],
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(context.l10n.loadBoardError(e.toString()))),
    );
  }
}
