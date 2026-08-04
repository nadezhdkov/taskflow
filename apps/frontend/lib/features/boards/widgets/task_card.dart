import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/priority_color.dart';
import '../../../core/theme/taskflow_colors.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final String boardId;

  const TaskCard({super.key, required this.task, required this.boardId});

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
      decoration: BoxDecoration(
        color: TaskFlowColors.surfaceCard,
        border: Border.all(color: TaskFlowColors.borderSubtle),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                    color: task.isCompleted ? TaskFlowColors.textSecondary : TaskFlowColors.textPrimary,
                  ),
                ),
              ),
              const AppIcon('drag', size: 15, color: TaskFlowColors.textSecondary),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: priorityColor(task.priority.name), shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(task.priority.label, style: const TextStyle(fontSize: 12, color: TaskFlowColors.textSecondary)),
              if (task.dueDate != null) ...[
                const SizedBox(width: 10),
                const AppIcon('calendar_small', size: 15, color: TaskFlowColors.textSecondary),
                const SizedBox(width: 4),
                Text(TaskFlowDateFormat.formatIso(task.dueDate!),
                    style: const TextStyle(fontSize: 12, color: TaskFlowColors.textSecondary)),
              ],
              if (task.isCompleted) ...[
                const SizedBox(width: 10),
                const AppIcon('done', size: 15, color: TaskFlowColors.textSecondary),
              ],
            ],
          ),
        ],
      ),
    );

    return InkWell(
      onTap: () => context.go('/boards/$boardId/tasks/${task.id}'),
      borderRadius: BorderRadius.circular(12),
      child: Draggable<Task>(
        data: task,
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
