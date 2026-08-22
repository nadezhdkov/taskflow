import '../models/comment.dart';
import '../services/api_client.dart';

class CommentRepository {
  final ApiClient _api;

  CommentRepository(this._api);

  Future<List<TaskComment>> getComments(String taskId) async {
    final data = await _api.get('/tasks/$taskId/comments') as List;
    return data.map((e) => TaskComment.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<TaskComment> createComment(String taskId, {required String body}) async {
    final data = await _api.post('/tasks/$taskId/comments', {'body': body}) as Map<String, dynamic>;
    return TaskComment.fromJson(data);
  }

  Future<TaskComment> updateComment(String id, {required String body}) async {
    final data = await _api.patch('/comments/$id', {'body': body}) as Map<String, dynamic>;
    return TaskComment.fromJson(data);
  }

  Future<void> deleteComment(String id) => _api.delete('/comments/$id');
}
