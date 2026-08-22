import '../models/label.dart';
import '../services/api_client.dart';

class LabelRepository {
  final ApiClient _api;

  LabelRepository(this._api);

  Future<List<TaskLabel>> getLabels(String boardId) async {
    final data = await _api.get('/boards/$boardId/labels') as List;
    return data.map((e) => TaskLabel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<TaskLabel> createLabel(String boardId, {required String name, required String color}) async {
    final data = await _api.post('/boards/$boardId/labels', {
      'name': name,
      'color': color,
    }) as Map<String, dynamic>;
    return TaskLabel.fromJson(data);
  }

  Future<TaskLabel> updateLabel(String id, {String? name, String? color}) async {
    final data = await _api.patch('/labels/$id', {
      if (name != null) 'name': name,
      if (color != null) 'color': color,
    }) as Map<String, dynamic>;
    return TaskLabel.fromJson(data);
  }

  Future<void> deleteLabel(String id) => _api.delete('/labels/$id');
}
