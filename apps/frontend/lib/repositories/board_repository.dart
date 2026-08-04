import '../models/board.dart';
import '../services/api_client.dart';

class BoardRepository {
  final ApiClient _api;

  BoardRepository(this._api);

  Future<List<Board>> getBoards() async {
    final data = await _api.get('/boards') as List;
    return data.map((e) => Board.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Board> getBoard(String id) async {
    final data = await _api.get('/boards/$id') as Map<String, dynamic>;
    return Board.fromJson(data);
  }

  Future<Board> createBoard({required String name, String? description}) async {
    final data = await _api.post('/boards', {
      'name': name,
      if (description != null) 'description': description,
    }) as Map<String, dynamic>;
    return Board.fromJson(data);
  }

  Future<Board> updateBoard(String id, {String? name, String? description}) async {
    final data = await _api.patch('/boards/$id', {
      if (name != null) 'name': name,
      if (description != null) 'description': description,
    }) as Map<String, dynamic>;
    return Board.fromJson(data);
  }

  Future<void> deleteBoard(String id) => _api.delete('/boards/$id');
}
