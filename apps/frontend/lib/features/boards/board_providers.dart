import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/providers.dart';
import '../../models/column.dart';
import '../../models/task.dart';

class BoardState {
  final List<TaskColumn> columns;
  final List<Task> tasks;

  BoardState({required this.columns, required this.tasks});

  List<Task> tasksFor(String columnId) {
    final list = tasks.where((t) => t.columnId == columnId).toList();
    list.sort((a, b) => a.position.compareTo(b.position));
    return list;
  }
}

class BoardNotifier extends FamilyAsyncNotifier<BoardState, String> {
  @override
  Future<BoardState> build(String boardId) async {
    return _load(boardId);
  }

  Future<BoardState> _load(String boardId) async {
    final columns = await ref.read(columnRepositoryProvider).getColumns(boardId);
    final tasks = await ref.read(taskRepositoryProvider).getTasks(boardId);
    return BoardState(columns: columns, tasks: tasks);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _load(arg));
  }

  Future<void> addColumn(String name) async {
    await ref.read(columnRepositoryProvider).createColumn(arg, name: name);
    await refresh();
  }

  Future<void> addTask(String columnId, {required String title, String? priority}) async {
    await ref.read(taskRepositoryProvider).createTask(
          arg,
          title: title,
          columnId: columnId,
        );
    await refresh();
  }

  /// Move otimista: atualiza o estado local imediatamente, reverte se a
  /// chamada à API falhar.
  Future<void> moveTask(Task task, String targetColumnId, {Task? before, Task? after}) async {
    final previous = state.value;
    if (previous == null) return;

    double newPosition;
    if (before != null && after != null) {
      newPosition = (before.position + after.position) / 2;
    } else if (after != null) {
      newPosition = after.position / 2;
    } else if (before != null) {
      newPosition = before.position + 1.0;
    } else {
      newPosition = 1.0;
    }

    final optimisticTasks = previous.tasks.map((t) {
      if (t.id == task.id) {
        return Task(
          id: t.id,
          title: t.title,
          description: t.description,
          priority: t.priority,
          dueDate: t.dueDate,
          boardId: t.boardId,
          columnId: targetColumnId,
          position: newPosition,
          completedAt: t.completedAt,
        );
      }
      return t;
    }).toList();

    state = AsyncData(BoardState(columns: previous.columns, tasks: optimisticTasks));

    try {
      await ref.read(taskRepositoryProvider).updateTask(
            task.id,
            columnId: targetColumnId,
            position: newPosition,
          );
    } catch (_) {
      state = AsyncData(previous);
    }
  }

  Future<void> toggleComplete(Task task) async {
    final previous = state.value;
    if (previous == null) return;
    try {
      await ref.read(taskRepositoryProvider).updateTask(task.id, completed: !task.isCompleted);
      await refresh();
    } catch (_) {
      state = AsyncData(previous);
    }
  }
}

final boardProvider = AsyncNotifierProvider.family<BoardNotifier, BoardState, String>(BoardNotifier.new);
