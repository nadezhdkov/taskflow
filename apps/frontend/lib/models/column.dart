class TaskColumn {
  final String id;
  final String boardId;
  final String name;
  final double position;

  TaskColumn({required this.id, required this.boardId, required this.name, required this.position});

  factory TaskColumn.fromJson(Map<String, dynamic> json) => TaskColumn(
        id: json['id'] as String,
        boardId: json['board_id'] as String,
        name: json['name'] as String,
        position: (json['position'] as num).toDouble(),
      );
}
