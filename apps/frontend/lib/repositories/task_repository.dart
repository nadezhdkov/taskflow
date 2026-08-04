import '../models/priority.dart';
import '../models/task.dart';
import '../services/api_client.dart';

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
  }) async {
    final data = await _api.post('/boards/$boardId/tasks', {
      'title': title,
      if (description != null) 'description': description,
      'priority': priority.toJson(),
      if (dueDate != null) 'due_date': dueDate,
      'column_id': columnId,
      if (position != null) 'position': position,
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
  }) async {
    final data = await _api.patch('/tasks/$id', {
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (priority != null) 'priority': priority.toJson(),
      if (dueDate != null) 'due_date': dueDate,
      if (columnId != null) 'column_id': columnId,
      if (position != null) 'position': position,
      if (completed != null) 'completed': completed,
    }) as Map<String, dynamic>;
    return Task.fromJson(data);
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
