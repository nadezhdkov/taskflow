import '../models/board_invite.dart';
import '../services/api_client.dart';

class InviteRepository {
  final ApiClient _api;

  InviteRepository(this._api);

  Future<BoardInvite> createInvite(String boardId, {required String email, required String role}) async {
    final data = await _api.post('/boards/$boardId/invites', {
      'email': email,
      'role': role,
    }) as Map<String, dynamic>;
    return BoardInvite.fromJson(data);
  }

  Future<List<BoardInvite>> getMyInvites() async {
    final data = await _api.get('/invites') as List;
    return data.map((e) => BoardInvite.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<BoardInvite> accept(String inviteId) async {
    final data = await _api.post('/invites/$inviteId/accept', {}) as Map<String, dynamic>;
    return BoardInvite.fromJson(data);
  }

  Future<BoardInvite> decline(String inviteId) async {
    final data = await _api.post('/invites/$inviteId/decline', {}) as Map<String, dynamic>;
    return BoardInvite.fromJson(data);
  }
}
