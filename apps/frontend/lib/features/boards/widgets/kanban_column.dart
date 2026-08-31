import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/l10n_extension.dart';
import '../../../core/config/providers.dart';
import '../../../core/theme/taskflow_colors.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../models/column.dart';
import '../../../models/task.dart';
import '../../tasks/utils/markdown_task_import.dart';
import '../board_providers.dart';
import 'task_card.dart';

class KanbanColumn extends ConsumerWidget {
  final String boardId;
  final TaskColumn column;
  final List<Task> tasks;

  const KanbanColumn({
    super.key,
    required this.boardId,
    required this.column,
    required this.tasks,
  });

  Future<void> _addTask(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.newTaskTitle),
        content: TextField(controller: controller, decoration: InputDecoration(hintText: l10n.taskTitleHint)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(l10n.create)),
        ],
      ),
    );
    if (title == null || title.trim().isEmpty) return;
    await ref.read(boardProvider(boardId).notifier).addTask(column.id, title: title.trim());
  }

  /// Importa um arquivo `.md` como tarefa nova: título e descrição vêm do
  /// texto, checkboxes `- [ ]`/`- [x]` viram checklists de verdade. São
  /// várias chamadas sequenciais (cria a tarefa, depois cada
  /// checklist/item) — reaproveita a API existente em vez de um endpoint
  /// bulk, aceitável pro volume de um app pessoal local.
  Future<void> _importMarkdown(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['md'],
      withData: true,
    );
    final file = result?.files.single;
    if (file == null || file.bytes == null) return;

    final content = utf8.decode(file.bytes!);
    final parsed = parseMarkdownTask(
      content,
      fallbackTitle: l10n.untitledTask,
      defaultChecklistTitle: l10n.checklistSectionTitle,
    );

    messenger.showSnackBar(SnackBar(content: Text(l10n.importingMarkdown), duration: const Duration(seconds: 30)));

    try {
      final task = await ref.read(taskRepositoryProvider).createTask(
            boardId,
            title: parsed.title,
            description: parsed.descriptionDeltaJson,
            columnId: column.id,
          );
      final checklistRepo = ref.read(checklistRepositoryProvider);
      for (final group in parsed.checklists) {
        final checklist = await checklistRepo.createChecklist(task.id, title: group.title);
        for (final item in group.items) {
          final created = await checklistRepo.createItem(checklist.id, title: item.title);
          if (item.done) {
            await checklistRepo.updateItem(created.id, done: true);
          }
        }
      }
      ref.invalidate(boardProvider(boardId));
    } finally {
      messenger.hideCurrentSnackBar();
    }
  }

  Future<void> _renameColumn(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final controller = TextEditingController(text: column.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.renameColumnTitle),
        content: TextField(controller: controller, decoration: InputDecoration(hintText: l10n.columnNameHint)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(l10n.save)),
        ],
      ),
    );
    if (name == null || name.trim().isEmpty || name.trim() == column.name) return;
    await ref.read(boardProvider(boardId).notifier).renameColumn(column.id, name.trim());
  }

  Future<void> _deleteColumn(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final taskCount = tasks.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteColumnTitle),
        content: Text(
          taskCount > 0
              ? l10n.deleteColumnWithTasks(column.name, taskCount)
              : l10n.deleteColumnConfirm(column.name),
        ),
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
    await ref.read(boardProvider(boardId).notifier).deleteColumn(column.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = TaskFlowColors.of(context);
    return Container(
      width: 253,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        border: Border.all(color: const Color(0xFFD8D8DA)),
        borderRadius: BorderRadius.circular(15),
      ),
      // Cabeçalho fixo; a lista de tarefas rola dentro do espaço restante —
      // sem isso, colunas com muitas tarefas ficavam mais altas que a tela e
      // não tinha como descer até o botão "+ Adicionar tarefa".
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ColumnHeader(
            column: column,
            taskCount: tasks.length,
            onRename: () => _renameColumn(context, ref),
            onDelete: () => _deleteColumn(context, ref),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Scrollbar(
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TaskDropZone(boardId: boardId, columnId: column.id, after: tasks.isEmpty ? null : tasks.first),
                          for (var i = 0; i < tasks.length; i++) ...[
                            TaskCard(task: tasks[i], boardId: boardId),
                            if (i + 1 < tasks.length)
                              TaskDropZone(boardId: boardId, columnId: column.id, before: tasks[i], after: tasks[i + 1]),
                          ],
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => _addTask(context, ref),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    decoration: BoxDecoration(
                                      color: colors.surfaceCard.withValues(alpha: 0.5),
                                      border: Border.all(color: colors.borderSubtle),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        context.l10n.addTask,
                                        style: TextStyle(color: colors.textSecondary, fontSize: 13),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Tooltip(
                                message: context.l10n.importMarkdownTooltip,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => _importMarkdown(context, ref),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: colors.surfaceCard.withValues(alpha: 0.5),
                                      border: Border.all(color: colors.borderSubtle),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(Icons.upload_file_outlined, size: 16, color: colors.textSecondary),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TaskDropZone(boardId: boardId, columnId: column.id, before: tasks.isNotEmpty ? tasks.last : null),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Cabeçalho da coluna — só o handle de arraste (pega a coluna) e o botão de
/// renomear/excluir. Onde soltar para reordenar é responsabilidade de
/// [ColumnDropZone], não daqui — ver o comentário na classe.
class _ColumnHeader extends StatelessWidget {
  final TaskColumn column;
  final int taskCount;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  const _ColumnHeader({
    required this.column,
    required this.taskCount,
    required this.onRename,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TaskFlowColors.of(context);
    final l10n = context.l10n;
    return Draggable<TaskColumn>(
      data: column,
      axis: Axis.horizontal,
      feedback: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 220,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          color: colors.surfaceCard,
          child: Text(column.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(7, 5, 7, 13),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppIcon('drag', size: 15, color: colors.textSecondary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(column.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
            ),
            Text('$taskCount', style: TextStyle(color: colors.textSecondary, fontSize: 16)),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz, size: 18),
              padding: EdgeInsets.zero,
              tooltip: '',
              onSelected: (value) {
                if (value == 'rename') onRename();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 'rename', child: Text(l10n.rename)),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(l10n.deleteColumnTitle, style: const TextStyle(color: TaskFlowColors.priorityUrgent)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Zona de soltar para reordenar colunas — uma faixa fina no *vão* entre
/// duas colunas (ou antes da primeira / depois da última), não em cima do
/// cabeçalho de uma coluna. Antes, soltar sobre o cabeçalho sempre inseria
/// "logo antes dessa coluna", o que tornava impossível mover uma coluna para
/// o fim da lista e fazia colunas vizinhas "brigarem" pelo mesmo alvo de
/// soltura. Cada vão agora é um alvo único e sem ambiguidade — dropar aqui
/// sempre significa exatamente esta posição, incluindo depois da última.
class ColumnDropZone extends ConsumerWidget {
  final String boardId;
  final TaskColumn? before;
  final TaskColumn? after;

  const ColumnDropZone({super.key, required this.boardId, this.before, this.after});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = TaskFlowColors.of(context);
    return DragTarget<TaskColumn>(
      onWillAcceptWithDetails: (details) {
        // Soltar no vão imediatamente ao lado de onde a coluna já está é
        // no-op (ela não teria pra onde se mover).
        final dragged = details.data;
        return dragged.id != before?.id && dragged.id != after?.id;
      },
      onAcceptWithDetails: (details) {
        ref.read(boardProvider(boardId).notifier).moveColumn(details.data, before: before, after: after);
      },
      builder: (context, candidateColumns, rejectedColumns) {
        final active = candidateColumns.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: active ? 32 : 15,
          height: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 4),
          alignment: Alignment.center,
          child: active
              ? Container(
                  width: 3,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: colors.btnPrimaryBg,
                    borderRadius: BorderRadius.circular(2),
                  ),
                )
              : null,
        );
      },
    );
  }
}

/// Mesma ideia do [ColumnDropZone], mas para reordenar tarefas dentro (ou
/// entre) colunas — uma faixa fina no vão entre dois cards, ou antes do
/// primeiro/depois do último. Antes, o alvo de soltura era a coluna inteira,
/// que sempre inseria a tarefa arrastada logo no topo — impossível encaixá-la
/// numa posição específica no meio da lista.
class TaskDropZone extends ConsumerWidget {
  final String boardId;
  final String columnId;
  final Task? before;
  final Task? after;

  const TaskDropZone({
    super.key,
    required this.boardId,
    required this.columnId,
    this.before,
    this.after,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = TaskFlowColors.of(context);
    return DragTarget<Task>(
      onWillAcceptWithDetails: (details) {
        final dragged = details.data;
        return dragged.id != before?.id && dragged.id != after?.id;
      },
      onAcceptWithDetails: (details) {
        ref.read(boardProvider(boardId).notifier).moveTask(details.data, columnId, before: before, after: after);
      },
      builder: (context, candidateTasks, rejectedTasks) {
        final active = candidateTasks.isNotEmpty;
        final indicator = active
            ? Container(
                width: double.infinity,
                height: 3,
                decoration: BoxDecoration(
                  color: colors.btnPrimaryBg,
                  borderRadius: BorderRadius.circular(2),
                ),
              )
            : null;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: double.infinity,
          height: active ? 24 : 8,
          margin: const EdgeInsets.symmetric(vertical: 2),
          alignment: Alignment.center,
          child: indicator,
        );
      },
    );
  }
}
