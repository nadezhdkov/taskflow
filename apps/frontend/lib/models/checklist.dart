class ChecklistItem {
  final String id;
  final String checklistId;
  final String title;
  final bool done;
  final double position;

  ChecklistItem({
    required this.id,
    required this.checklistId,
    required this.title,
    required this.done,
    required this.position,
  });

  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
        id: json['id'] as String,
        checklistId: json['checklist_id'] as String,
        title: json['title'] as String,
        done: json['done'] as bool,
        position: (json['position'] as num).toDouble(),
      );
}

class Checklist {
  final String id;
  final String taskId;
  final String title;
  final double position;
  final List<ChecklistItem> items;

  Checklist({
    required this.id,
    required this.taskId,
    required this.title,
    required this.position,
    required this.items,
  });

  int get doneCount => items.where((i) => i.done).length;
  int get totalCount => items.length;

  factory Checklist.fromJson(Map<String, dynamic> json) => Checklist(
        id: json['id'] as String,
        taskId: json['task_id'] as String,
        title: json['title'] as String,
        position: (json['position'] as num).toDouble(),
        items: (json['items'] as List)
            .map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
