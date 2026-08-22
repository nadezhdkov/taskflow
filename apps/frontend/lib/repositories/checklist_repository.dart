import '../models/checklist.dart';
import '../services/api_client.dart';

class ChecklistRepository {
  final ApiClient _api;

  ChecklistRepository(this._api);

  Future<List<Checklist>> getChecklists(String taskId) async {
    final data = await _api.get('/tasks/$taskId/checklists') as List;
    return data.map((e) => Checklist.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Checklist> createChecklist(String taskId, {required String title}) async {
    final data = await _api.post('/tasks/$taskId/checklists', {'title': title}) as Map<String, dynamic>;
    return Checklist.fromJson(data);
  }

  Future<Checklist> updateChecklist(String id, {String? title, double? position}) async {
    final data = await _api.patch('/checklists/$id', {
      if (title != null) 'title': title,
      if (position != null) 'position': position,
    }) as Map<String, dynamic>;
    return Checklist.fromJson(data);
  }

  Future<void> deleteChecklist(String id) => _api.delete('/checklists/$id');

  Future<ChecklistItem> createItem(String checklistId, {required String title}) async {
    final data =
        await _api.post('/checklists/$checklistId/items', {'title': title}) as Map<String, dynamic>;
    return ChecklistItem.fromJson(data);
  }

  Future<ChecklistItem> updateItem(String itemId, {String? title, bool? done, double? position}) async {
    final data = await _api.patch('/checklist-items/$itemId', {
      if (title != null) 'title': title,
      if (done != null) 'done': done,
      if (position != null) 'position': position,
    }) as Map<String, dynamic>;
    return ChecklistItem.fromJson(data);
  }

  Future<void> deleteItem(String itemId) => _api.delete('/checklist-items/$itemId');
}
