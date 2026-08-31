import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/l10n_extension.dart';
import '../../../core/theme/taskflow_colors.dart';
import '../../../models/checklist.dart';
import '../task_detail_providers.dart';

class ChecklistsSection extends ConsumerWidget {
  final String taskId;
  final List<Checklist> checklists;

  const ChecklistsSection({super.key, required this.taskId, required this.checklists});

  Future<void> _addChecklist(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.addChecklistDialogTitle),
        content: TextField(controller: controller, decoration: InputDecoration(hintText: l10n.titleHint)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(l10n.create)),
        ],
      ),
    );
    if (title == null || title.trim().isEmpty) return;
    await ref.read(taskDetailNotifierProvider(taskId).notifier).addChecklist(title.trim());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.checklistsTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        ...checklists.map((c) => _ChecklistCard(taskId: taskId, checklist: c)),
        OutlinedButton(
          onPressed: () => _addChecklist(context, ref),
          child: Text(l10n.addChecklist),
        ),
      ],
    );
  }
}

class _ChecklistCard extends ConsumerWidget {
  final String taskId;
  final Checklist checklist;

  const _ChecklistCard({required this.taskId, required this.checklist});

  Future<void> _addItem(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.addItemDialogTitle),
        content: TextField(controller: controller, decoration: InputDecoration(hintText: l10n.itemHint)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(l10n.add)),
        ],
      ),
    );
    if (title == null || title.trim().isEmpty) return;
    await ref.read(taskDetailNotifierProvider(taskId).notifier).addChecklistItem(checklist.id, title.trim());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = TaskFlowColors.of(context);
    final l10n = context.l10n;
    final ratio = checklist.totalCount == 0 ? 0.0 : checklist.doneCount / checklist.totalCount;
    final percent = (ratio * 100).round();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        border: Border.all(color: colors.borderSubtle),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(checklist.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
              TextButton(
                onPressed: () => ref
                    .read(taskDetailNotifierProvider(taskId).notifier)
                    .deleteChecklist(checklist.id),
                child: Text(l10n.delete),
              ),
            ],
          ),
          if (checklist.totalCount > 0) ...[
            Row(
              children: [
                SizedBox(
                  width: 34,
                  child: Text('$percent%', style: TextStyle(fontSize: 12, color: colors.textSecondary)),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      backgroundColor: colors.borderSubtle,
                      valueColor: AlwaysStoppedAnimation(colors.textSecondary),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          ...checklist.items.map((item) => Row(
                children: [
                  Checkbox(
                    value: item.done,
                    onChanged: (v) => ref
                        .read(taskDetailNotifierProvider(taskId).notifier)
                        .toggleChecklistItem(item.id, v ?? false),
                  ),
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        decoration: item.done ? TextDecoration.lineThrough : null,
                        color: item.done ? colors.textSecondary : colors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: () => ref
                        .read(taskDetailNotifierProvider(taskId).notifier)
                        .deleteChecklistItem(item.id),
                  ),
                ],
              )),
          TextButton.icon(
            onPressed: () => _addItem(context, ref),
            icon: const Icon(Icons.add, size: 16),
            label: Text(l10n.addAnItem),
          ),
        ],
      ),
    );
  }
}
