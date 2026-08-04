import '../models/task.dart';
import '../services/api_client.dart';

class DailyTaskRepository {
  final ApiClient _api;

  DailyTaskRepository(this._api);

  Future<List<Task>> getToday() async {
    final data = await _api.get('/tasks/today') as List;
    return data.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Task>> getOverdue() async {
    final data = await _api.get('/tasks/overdue') as List;
    return data.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Task>> getUpcoming() async {
    final data = await _api.get('/tasks/upcoming') as List;
    return data.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }
}
