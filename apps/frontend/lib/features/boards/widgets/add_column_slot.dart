import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/taskflow_colors.dart';
import '../board_providers.dart';

/// Slot fantasma ao final da lista horizontal de colunas — substitui o botão
/// de topo "+ Adicionar coluna" por um espaço reservado com a mesma altura e
/// radius das colunas normais.
class AddColumnSlot extends ConsumerStatefulWidget {
  final String boardId;

  const AddColumnSlot({super.key, required this.boardId});

  @override
  ConsumerState<AddColumnSlot> createState() => _AddColumnSlotState();
}

class _AddColumnSlotState extends ConsumerState<AddColumnSlot> {
  bool _hovered = false;

  Future<void> _addColumn() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adicionar coluna'),
        content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Nome da coluna')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Adicionar')),
        ],
      ),
    );
    if (name == null || name.trim().isEmpty) return;
    await ref.read(boardProvider(widget.boardId).notifier).addColumn(name.trim());
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: _addColumn,
        child: Container(
          width: 253,
          constraints: const BoxConstraints(minHeight: 535),
          decoration: BoxDecoration(
            color: _hovered ? TaskFlowColors.surfaceHover : const Color(0xFFEFEFF0),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Center(
            child: Text(
              '+ Adicionar coluna',
              style: TextStyle(color: TaskFlowColors.textSecondary, fontSize: 15),
            ),
          ),
        ),
      ),
    );
  }
}
