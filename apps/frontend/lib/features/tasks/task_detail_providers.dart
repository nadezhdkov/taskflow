import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/providers.dart';
import '../../models/label.dart';
import '../../models/priority.dart';
import '../../models/task.dart';
import '../boards/board_providers.dart';

final boardLabelsProvider = FutureProvider.family<List<TaskLabel>, String>((ref, boardId) {
  return ref.watch(labelRepositoryProvider).getLabels(boardId);
});

/// Estado + mutações da tarefa aberta no modal — cada mutação salva
/// imediatamente na API (estilo Trello, sem botão "Salvar" explícito) e
/// invalida o board por trás para o Kanban refletir a mudança.
class TaskDetailNotifier extends FamilyAsyncNotifier<Task, String> {
  @override
  Future<Task> build(String taskId) {
    return ref.read(taskRepositoryProvider).getTask(taskId);
  }

  void _applyAndInvalidateBoard(Task task) {
    state = AsyncData(task);
    ref.invalidate(boardProvider(task.boardId));
  }

  Future<void> refresh() async {
    final task = await ref.read(taskRepositoryProvider).getTask(arg);
    _applyAndInvalidateBoard(task);
  }

  Future<void> updateFields({
    String? title,
    String? description,
    Priority? priority,
    String? dueDate,
    String? columnId,
    bool? completed,
  }) async {
    final task = await ref.read(taskRepositoryProvider).updateTask(
          arg,
          title: title,
          description: description,
          priority: priority,
          dueDate: dueDate,
          columnId: columnId,
          completed: completed,
        );
    _applyAndInvalidateBoard(task);
  }

  Future<void> setAssignee(String? userId) async {
    final task = await ref.read(taskRepositoryProvider).updateTask(arg, assigneeId: userId);
    _applyAndInvalidateBoard(task);
  }

  Future<void> setLabels(List<String> labelIds) async {
    final task = await ref.read(taskRepositoryProvider).updateTask(arg, labelIds: labelIds);
    _applyAndInvalidateBoard(task);
  }

  Future<void> addChecklist(String title) async {
    await ref.read(checklistRepositoryProvider).createChecklist(arg, title: title);
    await refresh();
  }

  Future<void> deleteChecklist(String checklistId) async {
    await ref.read(checklistRepositoryProvider).deleteChecklist(checklistId);
    await refresh();
  }

  Future<void> addChecklistItem(String checklistId, String title) async {
    await ref.read(checklistRepositoryProvider).createItem(checklistId, title: title);
    await refresh();
  }

  Future<void> toggleChecklistItem(String itemId, bool done) async {
    await ref.read(checklistRepositoryProvider).updateItem(itemId, done: done);
    await refresh();
  }

  Future<void> deleteChecklistItem(String itemId) async {
    await ref.read(checklistRepositoryProvider).deleteItem(itemId);
    await refresh();
  }

  Future<void> addComment(String body) async {
    await ref.read(commentRepositoryProvider).createComment(arg, body: body);
    await refresh();
  }

  Future<void> editComment(String commentId, String body) async {
    await ref.read(commentRepositoryProvider).updateComment(commentId, body: body);
    await refresh();
  }

  Future<void> deleteComment(String commentId) async {
    await ref.read(commentRepositoryProvider).deleteComment(commentId);
    await refresh();
  }

  Future<void> uploadBanner(Uint8List bytes, String filename, String contentType) async {
    final task = await ref.read(taskRepositoryProvider).uploadBanner(
          arg,
          bytes: bytes,
          filename: filename,
          contentType: contentType,
        );
    _applyAndInvalidateBoard(task);
  }

  Future<void> removeBanner() async {
    final task = await ref.read(taskRepositoryProvider).removeBanner(arg);
    _applyAndInvalidateBoard(task);
  }
}

final taskDetailNotifierProvider =
    AsyncNotifierProvider.family<TaskDetailNotifier, Task, String>(TaskDetailNotifier.new);
