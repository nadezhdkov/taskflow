import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/taskflow_colors.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../models/column.dart';
import '../../../models/task.dart';
import '../board_providers.dart';
import 'task_card.dart';

class KanbanColumn extends ConsumerWidget {
  final String boardId;
  final TaskColumn column;
  final List<Task> tasks;
  final List<TaskColumn> allColumns;

  const KanbanColumn({
    super.key,
    required this.boardId,
    required this.column,
    required this.tasks,
    required this.allColumns,
  });

  Future<void> _addTask(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nova tarefa'),
        content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Título da tarefa')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Criar')),
        ],
      ),
    );
    if (title == null || title.trim().isEmpty) return;
    await ref.read(boardProvider(boardId).notifier).addTask(column.id, title: title.trim());
  }

  Future<void> _renameColumn(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController(text: column.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renomear coluna'),
        content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Nome da coluna')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Salvar')),
        ],
      ),
    );
    if (name == null || name.trim().isEmpty || name.trim() == column.name) return;
    await ref.read(boardProvider(boardId).notifier).renameColumn(column.id, name.trim());
  }

  Future<void> _deleteColumn(BuildContext context, WidgetRef ref) async {
    final taskCount = tasks.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir coluna'),
        content: Text(
          taskCount > 0
              ? 'A coluna "${column.name}" tem $taskCount tarefa${taskCount == 1 ? '' : 's'}. '
                  'Excluir a coluna apaga essas tarefas junto — essa ação não pode ser desfeita.'
              : 'Tem certeza que quer excluir a coluna "${column.name}"? Essa ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: TaskFlowColors.priorityUrgent),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(boardProvider(boardId).notifier).deleteColumn(column.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DragTarget<Task>(
      onAcceptWithDetails: (details) {
        final dragged = details.data;
        Task? before;
        Task? after;
        for (final t in tasks) {
          if (t.id == dragged.id) continue;
          after = t;
          break;
        }
        ref.read(boardProvider(boardId).notifier).moveTask(dragged, column.id, before: before, after: after);
      },
      builder: (context, candidateData, rejectedData) {
        return Container(
          width: 253,
          constraints: const BoxConstraints(minHeight: 535),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: candidateData.isNotEmpty ? TaskFlowColors.surfaceHover : TaskFlowColors.surfaceSubtle,
            border: Border.all(color: const Color(0xFFD8D8DA)),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ColumnHeader(
                boardId: boardId,
                column: column,
                allColumns: allColumns,
                taskCount: tasks.length,
                onRename: () => _renameColumn(context, ref),
                onDelete: () => _deleteColumn(context, ref),
              ),
              ...tasks.map((t) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TaskCard(task: t, boardId: boardId),
                  )),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _addTask(context, ref),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: TaskFlowColors.surfaceCard.withValues(alpha: 0.5),
                    border: Border.all(color: TaskFlowColors.borderSubtle),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text(
                      '+ Adicionar tarefa',
                      style: TextStyle(color: TaskFlowColors.textSecondary, fontSize: 13),
                    ),
                  ),
                ),
              ),
              // Zona de soltar no fim da coluna (append).
              Expanded(
                child: DragTarget<Task>(
                  onAcceptWithDetails: (details) {
                    ref
                        .read(boardProvider(boardId).notifier)
                        .moveTask(details.data, column.id, before: tasks.isNotEmpty ? tasks.last : null);
                  },
                  builder: (context, _, __) => const SizedBox.expand(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Cabeçalho da coluna — handle de arraste (reordenar colunas inteiras) e
/// botão de renomear. Um par Draggable/DragTarget<TaskColumn> separado do
/// DragTarget<Task> da coluna inteira, para não competir com o drop de
/// tarefas em qualquer ponto do corpo.
class _ColumnHeader extends ConsumerWidget {
  final String boardId;
  final TaskColumn column;
  final List<TaskColumn> allColumns;
  final int taskCount;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  const _ColumnHeader({
    required this.boardId,
    required this.column,
    required this.allColumns,
    required this.taskCount,
    required this.onRename,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DragTarget<TaskColumn>(
      onWillAcceptWithDetails: (details) => details.data.id != column.id,
      onAcceptWithDetails: (details) {
        // Soltar sobre o cabeçalho de `column` insere a coluna arrastada
        // imediatamente antes dela.
        final dragged = details.data;
        final index = allColumns.indexWhere((c) => c.id == column.id);
        final previous = index > 0 ? allColumns[index - 1] : null;
        final before = previous?.id == dragged.id ? null : previous;
        ref.read(boardProvider(boardId).notifier).moveColumn(dragged, before: before, after: column);
      },
      builder: (context, candidateColumns, rejectedColumns) {
        return Draggable<TaskColumn>(
          data: column,
          axis: Axis.horizontal,
          feedback: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 220,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              color: TaskFlowColors.surfaceCard,
              child: Text(column.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            ),
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(7, 5, 7, 13),
            decoration: BoxDecoration(
              color: candidateColumns.isNotEmpty ? TaskFlowColors.surfaceHover : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const AppIcon('drag', size: 15, color: TaskFlowColors.textSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(column.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                ),
                Text('$taskCount', style: const TextStyle(color: TaskFlowColors.textSecondary, fontSize: 16)),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_horiz, size: 18),
                  padding: EdgeInsets.zero,
                  tooltip: '',
                  onSelected: (value) {
                    if (value == 'rename') onRename();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'rename', child: Text('Renomear')),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Excluir coluna', style: TextStyle(color: TaskFlowColors.priorityUrgent)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
