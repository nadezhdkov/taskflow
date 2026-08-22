import '../models/board_member.dart';
import '../services/api_client.dart';

class BoardMemberRepository {
  final ApiClient _api;

  BoardMemberRepository(this._api);

  Future<List<BoardMember>> getMembers(String boardId) async {
    final data = await _api.get('/boards/$boardId/members') as List;
    return data.map((e) => BoardMember.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<BoardMember> updateRole(String boardId, String userId, {required String role}) async {
    final data = await _api.patch('/boards/$boardId/members/$userId', {'role': role}) as Map<String, dynamic>;
    return BoardMember.fromJson(data);
  }

  Future<void> removeMember(String boardId, String userId) =>
      _api.delete('/boards/$boardId/members/$userId');
}
