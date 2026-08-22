import 'checklist.dart';
import 'comment.dart';
import 'label.dart';
import 'priority.dart';
import 'user_profile.dart';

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
  final String? bannerImageUrl;
  final UserProfile? assignee;
  final List<TaskLabel> labels;
  final List<Checklist> checklists;
  final List<TaskComment> comments;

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
    this.bannerImageUrl,
    this.assignee,
    this.labels = const [],
    this.checklists = const [],
    this.comments = const [],
  });

  bool get isCompleted => completedAt != null;

  Task copyWith({String? columnId, double? position}) => Task(
        id: id,
        title: title,
        description: description,
        priority: priority,
        dueDate: dueDate,
        boardId: boardId,
        columnId: columnId ?? this.columnId,
        position: position ?? this.position,
        completedAt: completedAt,
        bannerImageUrl: bannerImageUrl,
        assignee: assignee,
        labels: labels,
        checklists: checklists,
        comments: comments,
      );

  int get checklistDoneCount => checklists.fold(0, (sum, c) => sum + c.doneCount);
  int get checklistTotalCount => checklists.fold(0, (sum, c) => sum + c.totalCount);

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
        bannerImageUrl: json['banner_image_url'] as String?,
        assignee: json['assignee'] == null
            ? null
            : UserProfile.fromJson(json['assignee'] as Map<String, dynamic>),
        labels: json['labels'] == null
            ? const []
            : (json['labels'] as List).map((e) => TaskLabel.fromJson(e as Map<String, dynamic>)).toList(),
        checklists: json['checklists'] == null
            ? const []
            : (json['checklists'] as List)
                .map((e) => Checklist.fromJson(e as Map<String, dynamic>))
                .toList(),
        comments: json['comments'] == null
            ? const []
            : (json['comments'] as List)
                .map((e) => TaskComment.fromJson(e as Map<String, dynamic>))
                .toList(),
      );
}
