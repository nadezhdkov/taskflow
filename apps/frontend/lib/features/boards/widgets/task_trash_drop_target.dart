import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/l10n_extension.dart';
import '../../../core/theme/taskflow_colors.dart';
import '../../../models/task.dart';
import '../board_providers.dart';

/// Lixeira flutuante no rodapé do board — só aparece enquanto um card está
/// sendo arrastado. Soltar a tarefa aqui exclui ela; era a única forma que
/// faltava de excluir uma tarefa (só dava pra excluir a coluna inteira).
class TaskTrashDropTarget extends ConsumerWidget {
  final String boardId;

  const TaskTrashDropTarget({super.key, required this.boardId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = ref.watch(draggingTaskProvider) != null;

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: visible ? 1 : 0,
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 150),
          offset: visible ? Offset.zero : const Offset(0, 0.4),
          child: DragTarget<Task>(
            onAcceptWithDetails: (details) {
              ref.read(draggingTaskProvider.notifier).state = null;
              ref.read(boardProvider(boardId).notifier).deleteTask(details.data.id);
            },
            builder: (context, candidateTasks, rejectedTasks) {
              final colors = TaskFlowColors.of(context);
              final hovering = candidateTasks.isNotEmpty;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: hovering ? TaskFlowColors.priorityUrgent : colors.textPrimary,
                      shape: BoxShape.circle,
                      boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 14, offset: Offset(0, 6))],
                    ),
                    child: Icon(Icons.delete_outline, color: Colors.white, size: hovering ? 32 : 26),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hovering ? context.l10n.dropToDelete : context.l10n.dragHereToDelete,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: hovering ? TaskFlowColors.priorityUrgent : colors.textSecondary,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
