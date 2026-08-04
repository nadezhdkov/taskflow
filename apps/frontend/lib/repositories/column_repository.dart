import '../models/column.dart';
import '../services/api_client.dart';

class ColumnRepository {
  final ApiClient _api;

  ColumnRepository(this._api);

  Future<List<TaskColumn>> getColumns(String boardId) async {
    final data = await _api.get('/boards/$boardId/columns') as List;
    return data.map((e) => TaskColumn.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<TaskColumn> createColumn(String boardId, {required String name, double? position}) async {
    final data = await _api.post('/boards/$boardId/columns', {
      'name': name,
      if (position != null) 'position': position,
    }) as Map<String, dynamic>;
    return TaskColumn.fromJson(data);
  }

  Future<TaskColumn> updateColumn(String id, {String? name, double? position}) async {
    final data = await _api.patch('/columns/$id', {
      if (name != null) 'name': name,
      if (position != null) 'position': position,
    }) as Map<String, dynamic>;
    return TaskColumn.fromJson(data);
  }

  Future<void> deleteColumn(String id) => _api.delete('/columns/$id');
}
