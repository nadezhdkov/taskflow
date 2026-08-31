import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/config/providers.dart';
import '../../../core/theme/taskflow_colors.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../models/task.dart';
import '../../tasks/task_detail_dialog.dart';
import '../../tasks/widgets/completion_checkbox.dart';
import '../../tasks/widgets/label_chip.dart';
import '../board_providers.dart';

class TaskCard extends ConsumerWidget {
  final Task task;
  final String boardId;

  const TaskCard({super.key, required this.task, required this.boardId});

  Future<void> _toggleCompleted(WidgetRef ref) async {
    await ref.read(taskRepositoryProvider).updateTask(task.id, completed: !task.isCompleted);
    ref.invalidate(boardProvider(boardId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = TaskFlowColors.of(context);
    final content = Container(
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        border: Border.all(color: colors.borderSubtle),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (task.bannerImageUrl != null)
            Image.network(
              '${AppConfig.apiBaseUrl}${task.bannerImageUrl}',
              height: 100,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (task.labels.isNotEmpty) ...[
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: task.labels.map((l) => LabelStrip(l)).toList(),
                  ),
                  const SizedBox(height: 8),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CompletionCheckbox(
                      completed: task.isCompleted,
                      onTap: () => _toggleCompleted(ref),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                          color: task.isCompleted ? colors.textSecondary : colors.textPrimary,
                        ),
                      ),
                    ),
                    AppIcon('drag', size: 15, color: colors.textSecondary),
                  ],
                ),
                const SizedBox(height: 9),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 4,
                  children: [
                    if (task.dueDate != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIcon('calendar_small', size: 15, color: colors.textSecondary),
                          const SizedBox(width: 4),
                          Text(TaskFlowDateFormat.formatIso(task.dueDate!),
                              style: TextStyle(fontSize: 12, color: colors.textSecondary)),
                        ],
                      ),
                    if (task.checklistTotalCount > 0)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIcon('checklist', size: 15, color: colors.textSecondary),
                          const SizedBox(width: 4),
                          Text('${task.checklistDoneCount}/${task.checklistTotalCount}',
                              style: TextStyle(fontSize: 12, color: colors.textSecondary)),
                        ],
                      ),
                    if (task.comments.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.mode_comment_outlined, size: 14, color: colors.textSecondary),
                          const SizedBox(width: 4),
                          Text('${task.comments.length}',
                              style: TextStyle(fontSize: 12, color: colors.textSecondary)),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return InkWell(
      onTap: () => showTaskDetailDialog(context, boardId: boardId, taskId: task.id),
      borderRadius: BorderRadius.circular(12),
      child: Draggable<Task>(
        data: task,
        onDragStarted: () => ref.read(draggingTaskProvider.notifier).state = task,
        onDragEnd: (_) => ref.read(draggingTaskProvider.notifier).state = null,
        feedback: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(width: 253, child: content),
        ),
        childWhenDragging: Opacity(opacity: 0.3, child: content),
        child: content,
      ),
    );
  }
}
