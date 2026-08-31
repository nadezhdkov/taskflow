import '../models/board.dart';
import '../services/api_client.dart';

class BoardRepository {
  final ApiClient _api;

  BoardRepository(this._api);

  Future<List<Board>> getBoards({String? parentBoardId}) async {
    final data = await _api.get(
      '/boards',
      query: parentBoardId != null ? {'parent_board_id': parentBoardId} : null,
    ) as List;
    return data.map((e) => Board.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Board> getBoard(String id) async {
    final data = await _api.get('/boards/$id') as Map<String, dynamic>;
    return Board.fromJson(data);
  }

  Future<Board> createBoard({
    required String name,
    String? description,
    String? parentBoardId,
    String? color,
  }) async {
    final data = await _api.post('/boards', {
      'name': name,
      if (description != null) 'description': description,
      if (parentBoardId != null) 'parent_board_id': parentBoardId,
      if (color != null) 'color': color,
    }) as Map<String, dynamic>;
    return Board.fromJson(data);
  }

  Future<Board> updateBoard(String id, {String? name, String? description, String? color}) async {
    final data = await _api.patch('/boards/$id', {
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (color != null) 'color': color,
    }) as Map<String, dynamic>;
    return Board.fromJson(data);
  }

  Future<void> deleteBoard(String id) => _api.delete('/boards/$id');

  Future<Board> uploadImage(
    String id, {
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) async {
    final data = await _api.postMultipart(
      '/boards/$id/image',
      fieldName: 'file',
      bytes: bytes,
      filename: filename,
      contentType: contentType,
    ) as Map<String, dynamic>;
    return Board.fromJson(data);
  }

  Future<Board> removeImage(String id) async =>
      Board.fromJson(await _api.delete('/boards/$id/image') as Map<String, dynamic>);
}
