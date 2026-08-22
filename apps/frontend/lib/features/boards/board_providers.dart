import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/providers.dart';
import '../../models/board.dart';
import '../../models/column.dart';
import '../../models/task.dart';
import '../../services/board_socket.dart';
import '../auth/auth_providers.dart';

class BoardState {
  final Board board;
  final List<TaskColumn> columns;
  final List<Task> tasks;

  BoardState({required this.board, required this.columns, required this.tasks});

  List<Task> tasksFor(String columnId) {
    final list = tasks.where((t) => t.columnId == columnId).toList();
    list.sort((a, b) => a.position.compareTo(b.position));
    return list;
  }
}

class BoardNotifier extends FamilyAsyncNotifier<BoardState, String> {
  BoardSocket? _socket;
  StreamSubscription<Map<String, dynamic>>? _socketSub;

  @override
  Future<BoardState> build(String boardId) async {
    ref.onDispose(() {
      _socketSub?.cancel();
      _socket?.dispose();
    });
    _connectSocket(boardId);
    return _load(boardId);
  }

  /// Conecta ao board via WebSocket e, ao receber qualquer evento de outro
  /// colaborador, simplesmente recarrega o board inteiro — mais simples e
  /// menos propenso a bugs do que reconciliar cada tipo de evento no estado
  /// otimista já existente, e barato o bastante na escala deste projeto.
  void _connectSocket(String boardId) {
    _socket = BoardSocket(
      boardId: boardId,
      getAccessToken: () => ref.read(authNotifierProvider).valueOrNull?.accessToken,
    );
    _socketSub = _socket!.connect().listen((_) => refresh());
  }

  Future<BoardState> _load(String boardId) async {
    final board = await ref.read(boardRepositoryProvider).getBoard(boardId);
    final columns = await ref.read(columnRepositoryProvider).getColumns(boardId);
    final tasks = await ref.read(taskRepositoryProvider).getTasks(boardId);
    return BoardState(board: board, columns: columns, tasks: tasks);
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

    final optimisticTasks = previous.tasks
        .map((t) => t.id == task.id ? t.copyWith(columnId: targetColumnId, position: newPosition) : t)
        .toList();

    state = AsyncData(BoardState(board: previous.board, columns: previous.columns, tasks: optimisticTasks));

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

  /// Move otimista de coluna inteira (reordenar), mesma lógica de posição
  /// fracionária usada em moveTask.
  Future<void> moveColumn(TaskColumn dragged, {TaskColumn? before, TaskColumn? after}) async {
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

    final optimisticColumns = previous.columns
        .map((c) => c.id == dragged.id
            ? TaskColumn(id: c.id, boardId: c.boardId, name: c.name, position: newPosition)
            : c)
        .toList()
      ..sort((a, b) => a.position.compareTo(b.position));

    state = AsyncData(BoardState(board: previous.board, columns: optimisticColumns, tasks: previous.tasks));

    try {
      await ref.read(columnRepositoryProvider).updateColumn(dragged.id, position: newPosition);
    } catch (_) {
      state = AsyncData(previous);
    }
  }

  Future<void> renameColumn(String columnId, String name) async {
    await ref.read(columnRepositoryProvider).updateColumn(columnId, name: name);
    await refresh();
  }

  Future<void> deleteColumn(String columnId) async {
    await ref.read(columnRepositoryProvider).deleteColumn(columnId);
    await refresh();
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
