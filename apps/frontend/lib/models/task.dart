import 'priority.dart';

class Task {
  final String id;
  final String title;
  final String? description;
  final Priority priority;
  final String? dueDate; // ISO yyyy-MM-dd
  final String boardId;
  final String columnId;
  final double position;
  final String? completedAt;

  Task({
    required this.id,
    required this.title,
    this.description,
    required this.priority,
    this.dueDate,
    required this.boardId,
    required this.columnId,
    required this.position,
    this.completedAt,
  });

  bool get isCompleted => completedAt != null;

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        priority: Priority.fromJson(json['priority'] as String),
        dueDate: json['due_date'] as String?,
        boardId: json['board_id'] as String,
        columnId: json['column_id'] as String,
        position: (json['position'] as num).toDouble(),
        completedAt: json['completed_at'] as String?,
      );
}
