import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/l10n_extension.dart';
import '../../core/theme/taskflow_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/date_field.dart';
import '../../models/task.dart';
import 'task_detail_providers.dart';
import 'widgets/banner_header.dart';
import 'widgets/checklist_section.dart';
import 'widgets/comments_section.dart';
import 'widgets/completion_checkbox.dart';
import 'widgets/description_editor.dart';
import 'widgets/label_chip.dart';
import 'widgets/label_picker_popover.dart';

Future<void> showTaskDetailDialog(BuildContext context, {required String boardId, required String taskId}) {
  return showDialog(
    context: context,
    barrierDismissible: true,
    builder: (_) => TaskDetailDialog(boardId: boardId, taskId: taskId),
  );
}

class TaskDetailDialog extends ConsumerStatefulWidget {
  final String boardId;
  final String taskId;

  const TaskDetailDialog({super.key, required this.boardId, required this.taskId});

  @override
  ConsumerState<TaskDetailDialog> createState() => _TaskDetailDialogState();
}

class _TaskDetailDialogState extends ConsumerState<TaskDetailDialog> {
  final _titleController = TextEditingController();
  String? _loadedTaskId;

  void _syncTitle(Task task) {
    if (_loadedTaskId == task.id) return;
    _titleController.text = task.title;
    _loadedTaskId = task.id;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskAsync = ref.watch(taskDetailNotifierProvider(widget.taskId));
    final notifier = ref.read(taskDetailNotifierProvider(widget.taskId).notifier);
    final colors = TaskFlowColors.of(context);
    final l10n = context.l10n;

    return Dialog(
      backgroundColor: colors.surfaceBackground,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1040, maxHeight: 860),
        child: taskAsync.when(
          data: (task) {
            _syncTitle(task);
            return Column(
              children: [
                Stack(
                  children: [
                    BannerHeader(task: task),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: _CloseButton(onTap: () => Navigator.of(context).pop()),
                    ),
                  ],
                ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: CompletionCheckbox(
                                      completed: task.isCompleted,
                                      onTap: () => notifier.updateFields(completed: !task.isCompleted),
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextField(
                                      controller: _titleController,
                                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w500),
                                      decoration: const InputDecoration(border: InputBorder.none, isDense: true),
                                      onSubmitted: (v) => notifier.updateFields(title: v),
                                      onTapOutside: (_) => notifier.updateFields(title: _titleController.text),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: 220,
                                child: DateField(
                                  label: l10n.dueDateLabel,
                                  value: task.dueDate != null ? DateTime.parse(task.dueDate!) : null,
                                  onChanged: (d) => notifier.updateFields(
                                    dueDate: d != null ? TaskFlowDateFormat.toIso(d) : null,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(l10n.labelsSectionTitle, style: TextStyle(fontSize: 13, color: colors.textSecondary)),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  ...task.labels.map((l) => LabelPill(l)),
                                  OutlinedButton(
                                    onPressed: () => showLabelPicker(context, boardId: widget.boardId, task: task),
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(36, 32),
                                      padding: EdgeInsets.zero,
                                    ),
                                    child: const Icon(Icons.add, size: 18),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Text(l10n.descriptionSectionTitle, style: TextStyle(fontSize: 13, color: colors.textSecondary)),
                              const SizedBox(height: 6),
                              DescriptionEditor(
                                key: ValueKey('desc-${task.id}'),
                                initialDeltaJson: task.description,
                                onChanged: (delta) => notifier.updateFields(description: delta),
                              ),
                              const SizedBox(height: 24),
                              ChecklistsSection(taskId: task.id, checklists: task.checklists),
                            ],
                          ),
                        ),
                      ),
                      VerticalDivider(width: 1, thickness: 1, color: colors.borderSubtle),
                      SizedBox(
                        width: 300,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                          child: CommentsSection(taskId: task.id, comments: task.comments),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
          loading: () => const SizedBox(
            height: 300,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => SizedBox(
            height: 200,
            child: Center(child: Text('Erro: $e')),
          ),
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CloseButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
        child: const Icon(Icons.close, size: 16, color: Colors.white),
      ),
    );
  }
}
