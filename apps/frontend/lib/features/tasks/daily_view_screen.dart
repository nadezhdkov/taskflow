import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/providers.dart';
import '../../core/theme/priority_color.dart';
import '../../core/theme/taskflow_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/app_icon.dart';
import '../../models/task.dart';
import 'task_providers.dart';

class DailyViewScreen extends ConsumerWidget {
  const DailyViewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayAsync = ref.watch(todayTasksProvider);
    final overdueAsync = ref.watch(overdueTasksProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hoje — ${TaskFlowDateFormat.format(DateTime.now())}',
              style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w500, letterSpacing: -1.5)),
          const SizedBox(height: 10),
          todayAsync.when(
            data: (tasks) => Padding(
              padding: const EdgeInsets.only(bottom: 32),
              child: Text('${tasks.length} tarefas', style: const TextStyle(fontSize: 18, color: TaskFlowColors.textSecondary)),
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
              error: (e, _) => Text('Erro: $e'),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Erro: $e'),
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
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
      decoration: BoxDecoration(
        color: TaskFlowColors.surfaceCard,
        border: Border.all(color: const Color(0xFFD7D7D9)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () async {
              await ref.read(taskRepositoryProvider).updateTask(task.id, completed: !task.isCompleted);
              ref.invalidate(todayTasksProvider);
              ref.invalidate(overdueTasksProvider);
            },
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF888888), width: 2),
                borderRadius: BorderRadius.circular(7),
                color: task.isCompleted ? const Color(0xFF808084) : TaskFlowColors.surfaceCard,
              ),
              child: task.isCompleted
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: InkWell(
              onTap: () => context.go('/boards/${task.boardId}/tasks/${task.id}'),
              child: Text(task.title, style: const TextStyle(fontSize: 18)),
            ),
          ),
          Row(
            children: [
              AppIcon(overdue ? 'event_busy' : 'calendar_small',
                  size: 18, color: overdue ? TaskFlowColors.priorityUrgent : TaskFlowColors.textSecondary),
              const SizedBox(width: 8),
              Text(overdue ? 'Atrasada' : 'Hoje',
                  style: TextStyle(color: overdue ? TaskFlowColors.priorityUrgent : TaskFlowColors.textSecondary)),
              const SizedBox(width: 9),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: priorityColor(task.priority.name), shape: BoxShape.circle),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
