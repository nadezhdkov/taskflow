import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/taskflow_colors.dart';
import '../../../models/column.dart';
import '../../../models/task.dart';
import '../board_providers.dart';
import 'task_card.dart';

class KanbanColumn extends ConsumerWidget {
  final String boardId;
  final TaskColumn column;
  final List<Task> tasks;

  const KanbanColumn({super.key, required this.boardId, required this.column, required this.tasks});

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
              Padding(
                padding: const EdgeInsets.fromLTRB(7, 5, 7, 13),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(column.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                    Text('${tasks.length}', style: const TextStyle(color: TaskFlowColors.textSecondary, fontSize: 16)),
                  ],
                ),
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
