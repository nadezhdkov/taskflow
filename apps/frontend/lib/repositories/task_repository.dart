import '../models/priority.dart';
import '../models/task.dart';
import '../services/api_client.dart';

/// Sentinela para distinguir "assigneeId não foi passado" de "assigneeId
/// passado como null" (desatribuir) num PATCH parcial.
const Object _unset = Object();

class TaskRepository {
  final ApiClient _api;

  TaskRepository(this._api);

  Future<List<Task>> getTasks(String boardId, {int page = 1, int pageSize = 100}) async {
    final data = await _api.get('/boards/$boardId/tasks', query: {
      'page': '$page',
      'page_size': '$pageSize',
    }) as Map<String, dynamic>;
    final items = data['items'] as List;
    return items.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Task> createTask(
    String boardId, {
    required String title,
    String? description,
    Priority priority = Priority.normal,
    String? dueDate,
    required String columnId,
    double? position,
    String? assigneeId,
  }) async {
    final data = await _api.post('/boards/$boardId/tasks', {
      'title': title,
      if (description != null) 'description': description,
      'priority': priority.toJson(),
      if (dueDate != null) 'due_date': dueDate,
      'column_id': columnId,
      if (position != null) 'position': position,
      if (assigneeId != null) 'assignee_id': assigneeId,
    }) as Map<String, dynamic>;
    return Task.fromJson(data);
  }

  Future<Task> getTask(String id) async {
    final data = await _api.get('/tasks/$id') as Map<String, dynamic>;
    return Task.fromJson(data);
  }

  Future<Task> updateTask(
    String id, {
    String? title,
    String? description,
    Priority? priority,
    String? dueDate,
    String? columnId,
    double? position,
    bool? completed,
    List<String>? labelIds,
    Object? assigneeId = _unset,
  }) async {
    final data = await _api.patch('/tasks/$id', {
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (priority != null) 'priority': priority.toJson(),
      if (dueDate != null) 'due_date': dueDate,
      if (columnId != null) 'column_id': columnId,
      if (position != null) 'position': position,
      if (completed != null) 'completed': completed,
      if (labelIds != null) 'label_ids': labelIds,
      if (!identical(assigneeId, _unset)) 'assignee_id': assigneeId,
    }) as Map<String, dynamic>;
    return Task.fromJson(data);
  }

  Future<Task> uploadBanner(
    String id, {
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) async {
    final data = await _api.postMultipart(
      '/tasks/$id/banner',
      fieldName: 'file',
      bytes: bytes,
      filename: filename,
      contentType: contentType,
    ) as Map<String, dynamic>;
    return Task.fromJson(data);
  }

  Future<Task> removeBanner(String id) async {
    final data = await _api.delete('/tasks/$id/banner');
    return Task.fromJson(data as Map<String, dynamic>);
  }

  /// Move uma tarefa entre colunas/posições, calculando a posição
  /// fracionária a partir dos vizinhos já carregados no estado do board
  /// (evita reindexação — ver CLAUDE.md § Convenções).
  Future<Task> moveTask(
    String id, {
    required String targetColumnId,
    Task? before,
    Task? after,
  }) {
    double? position;
    if (before != null && after != null) {
      position = (before.position + after.position) / 2;
    } else if (before != null) {
      position = before.position + 1.0;
    } else if (after != null) {
      position = after.position / 2;
    }
    return updateTask(id, columnId: targetColumnId, position: position);
  }

  Future<void> deleteTask(String id) => _api.delete('/tasks/$id');
}
