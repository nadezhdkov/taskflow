import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/providers.dart';
import '../../models/column.dart';
import '../../models/task.dart';

final taskDetailProvider = FutureProvider.family<Task, String>((ref, taskId) {
  return ref.watch(taskRepositoryProvider).getTask(taskId);
});

final taskBoardColumnsProvider = FutureProvider.family<List<TaskColumn>, String>((ref, boardId) {
  return ref.watch(columnRepositoryProvider).getColumns(boardId);
});

final todayTasksProvider = FutureProvider<List<Task>>((ref) {
  return ref.watch(dailyTaskRepositoryProvider).getToday();
});

final overdueTasksProvider = FutureProvider<List<Task>>((ref) {
  return ref.watch(dailyTaskRepositoryProvider).getOverdue();
});
