import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/providers.dart';
import '../../core/theme/taskflow_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/date_field.dart';
import '../../models/priority.dart';
import '../boards/board_providers.dart';
import 'task_providers.dart';

class TaskDetailScreen extends ConsumerStatefulWidget {
  final String boardId;
  final String taskId;

  const TaskDetailScreen({super.key, required this.boardId, required this.taskId});

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  Priority _priority = Priority.normal;
  DateTime? _dueDate;
  String? _columnId;
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    final taskAsync = ref.watch(taskDetailProvider(widget.taskId));
    final columnsAsync = ref.watch(taskBoardColumnsProvider(widget.boardId));

    return Scaffold(
      backgroundColor: TaskFlowColors.surfaceBackground,
      body: taskAsync.when(
        data: (task) {
          if (!_initialized) {
            _titleController.text = task.title;
            _descriptionController.text = task.description ?? '';
            _priority = task.priority;
            _dueDate = task.dueDate != null ? DateTime.parse(task.dueDate!) : null;
            _columnId = task.columnId;
            _initialized = true;
          }

          return Column(
            children: [
              Container(
                height: 72,
                padding: const EdgeInsets.symmetric(horizontal: 28),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: TaskFlowColors.borderSubtle)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => context.go('/boards/${widget.boardId}'),
                      icon: const AppIcon('back_arrow', size: 18),
                      label: const Text('Voltar'),
                    ),
                    FilledButton(
                      onPressed: () async {
                        await ref.read(taskRepositoryProvider).updateTask(
                              widget.taskId,
                              title: _titleController.text,
                              description: _descriptionController.text,
                              priority: _priority,
                              dueDate: _dueDate != null ? TaskFlowDateFormat.toIso(_dueDate!) : null,
                              columnId: _columnId,
                            );
                        ref.invalidate(taskDetailProvider(widget.taskId));
                        ref.invalidate(boardProvider(widget.boardId));
                        if (context.mounted) context.go('/boards/${widget.boardId}');
                      },
                      child: const Text('Salvar'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(28, 48, 28, 28),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _titleController,
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w500),
                          decoration: const InputDecoration(border: InputBorder.none),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: TaskFlowColors.surfaceCard,
                            border: Border.all(color: TaskFlowColors.borderSubtle),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: TextField(
                            controller: _descriptionController,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              labelText: 'Descrição',
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        columnsAsync.when(
                          data: (columns) => GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 15,
                            mainAxisSpacing: 15,
                            childAspectRatio: 4,
                            children: [
                              // "Status" é dinâmico: lista as colunas reais do
                              // board (corrige divergência #5 — não é um enum
                              // fixo A Fazer/Em andamento/Concluído).
                              DropdownButtonFormField<String>(
                                initialValue: _columnId,
                                decoration: const InputDecoration(labelText: 'Status'),
                                items: columns
                                    .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                                    .toList(),
                                onChanged: (v) => setState(() => _columnId = v),
                              ),
                              DropdownButtonFormField<Priority>(
                                initialValue: _priority,
                                decoration: const InputDecoration(labelText: 'Prioridade'),
                                items: Priority.values
                                    .map((p) => DropdownMenuItem(value: p, child: Text(p.label)))
                                    .toList(),
                                onChanged: (v) => setState(() => _priority = v ?? Priority.normal),
                              ),
                              DateField(
                                label: 'Data de Vencimento',
                                value: _dueDate,
                                onChanged: (d) => setState(() => _dueDate = d),
                              ),
                            ],
                          ),
                          loading: () => const CircularProgressIndicator(),
                          error: (e, _) => Text('Erro: $e'),
                        ),
                        const SizedBox(height: 14),
                        Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton(
                            onPressed: () => context.go('/boards/${widget.boardId}'),
                            child: const Text('Cancelar'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
      ),
    );
  }
}
