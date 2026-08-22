class TaskLabel {
  final String id;
  final String boardId;
  final String name;
  final String color;

  TaskLabel({required this.id, required this.boardId, required this.name, required this.color});

  factory TaskLabel.fromJson(Map<String, dynamic> json) => TaskLabel(
        id: json['id'] as String,
        boardId: json['board_id'] as String,
        name: json['name'] as String,
        color: json['color'] as String,
      );
}
