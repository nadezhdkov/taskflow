class TaskComment {
  final String id;
  final String taskId;
  final String body;
  final String createdAt;
  final String updatedAt;

  TaskComment({
    required this.id,
    required this.taskId,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isEdited => updatedAt != createdAt;

  factory TaskComment.fromJson(Map<String, dynamic> json) => TaskComment(
        id: json['id'] as String,
        taskId: json['task_id'] as String,
        body: json['body'] as String,
        createdAt: json['created_at'] as String,
        updatedAt: json['updated_at'] as String,
      );
}
