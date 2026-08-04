import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:taskflow_frontend/models/priority.dart';
import 'package:taskflow_frontend/models/task.dart';
import 'package:taskflow_frontend/repositories/task_repository.dart';
import 'package:taskflow_frontend/services/api_client.dart';

Map<String, dynamic> _taskJson({double position = 1.0}) => {
      'id': 't1',
      'title': 'Setup Docker',
      'description': null,
      'priority': 'alta',
      'due_date': '2026-08-15',
      'board_id': 'b1',
      'column_id': 'c1',
      'position': position,
      'completed_at': null,
    };

Task _task(double position) => Task.fromJson(_taskJson(position: position));

void main() {
  test('getTasks maps the paginated envelope into a list of Task', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/boards/b1/tasks');
      return http.Response(
        jsonEncode({'items': [_taskJson()], 'total': 1, 'page': 1, 'page_size': 20}),
        200,
      );
    });
    final repo = TaskRepository(ApiClient(client: client));

    final tasks = await repo.getTasks('b1');

    expect(tasks, hasLength(1));
    expect(tasks.first.title, 'Setup Docker');
    expect(tasks.first.priority, Priority.alta);
  });

  test('moveTask computes the midpoint between two neighboring tasks', () async {
    late Map<String, dynamic> sentBody;
    final client = MockClient((request) async {
      sentBody = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(jsonEncode(_taskJson(position: 1.5)), 200);
    });
    final repo = TaskRepository(ApiClient(client: client));

    await repo.moveTask('t1', targetColumnId: 'c2', before: _task(1.0), after: _task(2.0));

    expect(sentBody['position'], 1.5);
    expect(sentBody['column_id'], 'c2');
  });

  test('moveTask appends to end of column when there is no "after" neighbor', () async {
    late Map<String, dynamic> sentBody;
    final client = MockClient((request) async {
      sentBody = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(jsonEncode(_taskJson(position: 3.0)), 200);
    });
    final repo = TaskRepository(ApiClient(client: client));

    await repo.moveTask('t1', targetColumnId: 'c2', before: _task(2.0));

    expect(sentBody['position'], 3.0);
  });
}
