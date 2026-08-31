import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/l10n_extension.dart';
import '../../../core/config/providers.dart';
import '../../../core/theme/taskflow_colors.dart';
import '../../../core/utils/color_utils.dart';
import '../../../core/widgets/color_swatch_picker.dart';
import '../../../models/label.dart';
import '../task_detail_providers.dart';

class LabelColorEditor extends ConsumerStatefulWidget {
  final String boardId;
  final TaskLabel? existing;
  final VoidCallback onDone;

  const LabelColorEditor({super.key, required this.boardId, this.existing, required this.onDone});

  @override
  ConsumerState<LabelColorEditor> createState() => _LabelColorEditorState();
}

class _LabelColorEditorState extends ConsumerState<LabelColorEditor> {
  late final TextEditingController _titleController =
      TextEditingController(text: widget.existing?.name ?? '');
  late String _selectedColor = widget.existing?.color ?? presetLabelColors.first;

  Future<void> _save() async {
    final name = _titleController.text.trim();
    if (name.isEmpty) return;
    final repo = ref.read(labelRepositoryProvider);
    if (widget.existing != null) {
      await repo.updateLabel(widget.existing!.id, name: name, color: _selectedColor);
    } else {
      await repo.createLabel(widget.boardId, name: name, color: _selectedColor);
    }
    ref.invalidate(boardLabelsProvider(widget.boardId));
    widget.onDone();
  }

  Future<void> _delete() async {
    if (widget.existing == null) return;
    await ref.read(labelRepositoryProvider).deleteLabel(widget.existing!.id);
    ref.invalidate(boardLabelsProvider(widget.boardId));
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final colors = TaskFlowColors.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.titleFieldLabel, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 6),
          TextField(controller: _titleController, autofocus: true),
          const SizedBox(height: 16),
          Text(l10n.selectColor, style: TextStyle(fontSize: 12, color: colors.textSecondary)),
          const SizedBox(height: 8),
          ColorSwatchPicker(
            selectedColor: _selectedColor,
            onChanged: (hex) => setState(() => _selectedColor = hex),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (widget.existing != null)
                TextButton(onPressed: _delete, child: Text(l10n.delete))
              else
                const SizedBox.shrink(),
              FilledButton(
                onPressed: _save,
                child: Text(widget.existing != null ? l10n.save : l10n.create),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
