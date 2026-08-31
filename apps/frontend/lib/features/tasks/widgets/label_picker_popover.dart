import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/l10n_extension.dart';
import '../../../core/theme/taskflow_colors.dart';
import '../../../core/utils/color_utils.dart';
import '../../../models/label.dart';
import '../../../models/task.dart';
import '../task_detail_providers.dart';
import 'label_color_editor.dart';

Future<void> showLabelPicker(BuildContext context, {required String boardId, required Task task}) {
  return showDialog(
    context: context,
    builder: (_) => Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: LabelPickerPopover(boardId: boardId, task: task),
      ),
    ),
  );
}

class LabelPickerPopover extends ConsumerStatefulWidget {
  final String boardId;
  final Task task;

  const LabelPickerPopover({super.key, required this.boardId, required this.task});

  @override
  ConsumerState<LabelPickerPopover> createState() => _LabelPickerPopoverState();
}

class _LabelPickerPopoverState extends ConsumerState<LabelPickerPopover> {
  String _search = '';
  TaskLabel? _editing;
  bool _creating = false;

  @override
  Widget build(BuildContext context) {
    if (_creating || _editing != null) {
      return LabelColorEditor(
        boardId: widget.boardId,
        existing: _editing,
        onDone: () => setState(() {
          _creating = false;
          _editing = null;
        }),
      );
    }

    final colors = TaskFlowColors.of(context);
    final l10n = context.l10n;
    final labelsAsync = ref.watch(boardLabelsProvider(widget.boardId));
    // Observa a tarefa "ao vivo" em vez de `widget.task` (que fica congelada
    // no momento em que este diálogo foi aberto) — senão o checkbox só
    // reflete o primeiro clique, já que os cliques seguintes recalculam
    // `checked` a partir de um estado desatualizado.
    final liveTask = ref.watch(taskDetailNotifierProvider(widget.task.id)).valueOrNull ?? widget.task;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.labelsSectionTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          TextField(
            decoration: InputDecoration(hintText: l10n.searchLabelsHint, isDense: true),
            onChanged: (v) => setState(() => _search = v.toLowerCase()),
          ),
          const SizedBox(height: 10),
          labelsAsync.when(
            data: (labels) {
              final filtered = labels.where((l) => l.name.toLowerCase().contains(_search)).toList();
              return ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: ListView(
                  shrinkWrap: true,
                  children: filtered.map((label) {
                    final checked = liveTask.labels.any((l) => l.id == label.id);
                    return InkWell(
                      onTap: () {
                        final ids = liveTask.labels.map((l) => l.id).toSet();
                        checked ? ids.remove(label.id) : ids.add(label.id);
                        ref
                            .read(taskDetailNotifierProvider(widget.task.id).notifier)
                            .setLabels(ids.toList());
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Checkbox(value: checked, onChanged: null),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: hexToColor(label.color),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(label.name, style: const TextStyle(color: Colors.white)),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, size: 18),
                              onPressed: () => setState(() => _editing = label),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Text(l10n.errorLabel(e.toString())),
          ),
          const Divider(),
          OutlinedButton(
            onPressed: () => setState(() => _creating = true),
            style: OutlinedButton.styleFrom(
              backgroundColor: colors.surfaceSubtle,
              minimumSize: const Size.fromHeight(40),
            ),
            child: Text(l10n.createNewLabel),
          ),
        ],
      ),
    );
  }
}
