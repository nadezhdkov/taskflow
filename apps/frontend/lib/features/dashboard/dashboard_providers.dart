import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/providers.dart';
import '../../models/board.dart';
import '../../models/task.dart';

class DashboardStats {
  final int total;
  final int completed;
  final int pending;

  DashboardStats({required this.total, required this.completed, required this.pending});
}

final todayStatsProvider = FutureProvider<DashboardStats>((ref) async {
  final repo = ref.watch(dailyTaskRepositoryProvider);
  final today = await repo.getToday();
  final overdue = await repo.getOverdue();
  final tasks = [...today, ...overdue];
  final completed = tasks.where((t) => t.isCompleted).length;
  return DashboardStats(total: tasks.length, completed: completed, pending: tasks.length - completed);
});

class BoardProgress {
  final Board board;
  final int total;
  final int completed;

  BoardProgress({required this.board, required this.total, required this.completed});

  double get ratio => total == 0 ? 0 : completed / total;
}

final boardsProgressProvider = FutureProvider<List<BoardProgress>>((ref) async {
  final boardRepo = ref.watch(boardRepositoryProvider);
  final taskRepo = ref.watch(taskRepositoryProvider);
  final boards = await boardRepo.getBoards();

  final progress = <BoardProgress>[];
  for (final board in boards) {
    final List<Task> tasks = await taskRepo.getTasks(board.id);
    final completed = tasks.where((t) => t.isCompleted).length;
    progress.add(BoardProgress(board: board, total: tasks.length, completed: completed));
  }
  return progress;
});
