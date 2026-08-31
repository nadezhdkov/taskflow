import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/l10n_extension.dart';
import '../../core/config/providers.dart';
import '../../core/theme/taskflow_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/app_icon.dart';
import '../../models/task.dart';
import 'task_detail_dialog.dart';
import 'task_providers.dart';
import 'widgets/completion_checkbox.dart';

class DailyViewScreen extends ConsumerWidget {
  const DailyViewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayAsync = ref.watch(todayTasksProvider);
    final overdueAsync = ref.watch(overdueTasksProvider);
    final colors = TaskFlowColors.of(context);
    final l10n = context.l10n;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.todayHeader(TaskFlowDateFormat.format(DateTime.now())),
              style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w500, letterSpacing: -1.5)),
          const SizedBox(height: 10),
          todayAsync.when(
            data: (tasks) => Padding(
              padding: const EdgeInsets.only(bottom: 32),
              child: Text(l10n.taskCountLabel(tasks.length),
                  style: TextStyle(fontSize: 18, color: colors.textSecondary)),
            ),
            loading: () => const SizedBox.shrink(),
            error: (e, _) => const SizedBox.shrink(),
          ),
          overdueAsync.when(
            data: (overdue) => todayAsync.when(
              data: (today) => Column(
                children: [
                  ...overdue.map((t) => _DailyItem(task: t, overdue: true)),
                  ...today.map((t) => _DailyItem(task: t, overdue: false)),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text(l10n.errorLabel(e.toString())),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text(l10n.errorLabel(e.toString())),
          ),
        ],
      ),
    );
  }
}

class _DailyItem extends ConsumerWidget {
  final Task task;
  final bool overdue;

  const _DailyItem({required this.task, required this.overdue});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = TaskFlowColors.of(context);
    final l10n = context.l10n;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        border: Border.all(color: const Color(0xFFD7D7D9)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CompletionCheckbox(
            completed: task.isCompleted,
            onTap: () async {
              await ref.read(taskRepositoryProvider).updateTask(task.id, completed: !task.isCompleted);
              ref.invalidate(todayTasksProvider);
              ref.invalidate(overdueTasksProvider);
            },
          ),
          const SizedBox(width: 15),
          Expanded(
            child: InkWell(
              onTap: () => showTaskDetailDialog(context, boardId: task.boardId, taskId: task.id),
              child: Text(task.title, style: const TextStyle(fontSize: 18)),
            ),
          ),
          Row(
            children: [
              AppIcon(overdue ? 'event_busy' : 'calendar_small',
                  size: 18, color: overdue ? TaskFlowColors.priorityUrgent : colors.textSecondary),
              const SizedBox(width: 8),
              Text(overdue ? l10n.overdueLabel : l10n.today,
                  style: TextStyle(color: overdue ? TaskFlowColors.priorityUrgent : colors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}
